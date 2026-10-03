//! The plumbing shared by the FuzzMeter LibAFL fuzzers.
//!
//! Every fuzzer drives an AFL++ instrumented target through LibAFL's forkserver
//! executor, keeps its corpus in memory, dumps every corpus entry and crash as
//! raw target bytes, and logs its statistics to a JSON lines file. The fuzzers
//! only differ in their input type, an extra feedback, their initial inputs and
//! their stages.

use std::{
    fs,
    path::{Path, PathBuf},
    process::Command,
    time::Duration,
};

use clap::Parser;
use libafl::{
    Error, HasMetadata, StdFuzzer, StdFuzzerBuilder,
    corpus::{Corpus, CorpusId, InMemoryCorpus},
    events::SimpleEventManager,
    executors::{ForkserverExecutor, StdChildArgs},
    feedback_and_fast, feedback_or,
    feedbacks::{
        CrashFeedback, EagerOrFeedback, FastAndFeedback, Feedback, MaxMapFeedback,
        StateInitializer, TimeFeedback,
    },
    fuzzer::{Evaluator, Fuzzer, InputFilter},
    inputs::{Input, ToBytesInputConverter, ToTargetBytesConverter},
    monitors::{OnDiskJsonMonitor, SimpleMonitor, stats::ClientStatsManager},
    mutators::Tokens,
    observers::{CanTrack, ExplicitTracking, HitcountsMapObserver, StdMapObserver, TimeObserver},
    schedulers::{IndexesLenTimeMinimizerScheduler, QueueScheduler},
    stages::{Restartable, Stage, StagesTuple},
    state::{HasCorpus, HasSolutions, StdState},
};
use libafl_bolts::{
    HasLen, StdTargetArgs,
    rands::StdRand,
    shmem::{ShMem, ShMemProvider, UnixShMem, UnixShMemProvider},
    tuples::{HasConstLen, tuple_list},
};
use nix::sys::signal::Signal;

/// The interval of the records of the statistics file.
const STATS_INTERVAL: Duration = Duration::from_secs(10);

/// The command line shared by the fuzzers.
#[derive(Debug, Parser)]
pub struct Options {
    /// Directory of seed inputs.
    #[arg(short = 'i')]
    pub input: Option<PathBuf>,
    /// Output directory: corpus/, crashes/ and stats.jsonl are written there.
    #[arg(short = 'o')]
    pub output: PathBuf,
    /// Timeout of an execution in milliseconds.
    #[arg(short = 't', default_value_t = 1000)]
    pub timeout: u64,
    /// AFL dictionaries whose tokens the mutators may insert (repeatable).
    #[arg(short = 'x')]
    pub dictionaries: Vec<PathBuf>,
    /// The target and its arguments; @@ stands for an input file, otherwise the
    /// input is passed in shared memory.
    #[arg(required = true, trailing_var_arg = true, allow_hyphen_values = true)]
    pub target: Vec<String>,
}

/// The coverage map observer.
pub type Edges = ExplicitTracking<HitcountsMap, true, true>;
type HitcountsMap = HitcountsMapObserver<StdMapObserver<'static, u8, false>>;
/// The state of a fuzzer of inputs of type `I`.
pub type State<I> = StdState<InMemoryCorpus<I>, I, StdRand, InMemoryCorpus<I>>;
/// The observers of an execution.
pub type Observers = (Edges, (TimeObserver, ()));
/// The executor of a fuzzer of inputs of type `I`.
pub type Executor<I> = ForkserverExecutor<I, Observers, State<I>, UnixShMem>;
/// The event manager of a fuzzer of inputs of type `I`.
pub type Manager<I> = SimpleEventManager<
    I,
    (
        SimpleMonitor<fn(&str)>,
        OnDiskJsonMonitor<Box<dyn FnMut(&mut ClientStatsManager) -> bool>>,
    ),
    State<I>,
>;
/// The fuzzer of inputs of type `I` with the additional feedback `F`, converter `TC` and input
/// filter `IF`.
pub type StdFuzzerOf<I, F, TC, IF> = StdFuzzer<
    IndexesLenTimeMinimizerScheduler<QueueScheduler, I, Edges>,
    EagerOrFeedback<MaxMapFeedback<Edges, HitcountsMap>, EagerOrFeedback<TimeFeedback, F>>,
    ToBytesInputConverter<I, TC>,
    IF,
    FastAndFeedback<CrashFeedback, MaxMapFeedback<Edges, HitcountsMap>>,
>;

/// Read the seed inputs from the input directory and its subdirectories, skipping hidden entries.
pub fn seeds(options: &Options) -> Result<Vec<Vec<u8>>, Error> {
    let mut seeds = vec![];
    let mut dirs: Vec<PathBuf> = options.input.iter().cloned().collect();
    while let Some(dir) = dirs.pop() {
        for entry in fs::read_dir(dir)? {
            let path = entry?.path();
            if path
                .file_name()
                .is_some_and(|name| name.to_string_lossy().starts_with('.'))
            {
                continue;
            }
            if path.is_dir() {
                dirs.push(path);
            } else {
                seeds.push(fs::read(path)?);
            }
        }
    }
    Ok(seeds)
}

/// Fuzz the target with the inputs, the feedback and the stages of a fuzzer.
///
/// The initial inputs are added to the corpus whether they are interesting or
/// not. `stages` may add metadata to the state, and it gets the coverage map
/// observer before the executor takes it.
pub fn fuzz<I, TC, F, IF, ST>(
    options: &Options,
    converter: TC,
    feedback: F,
    input_filter: IF,
    initial_inputs: Vec<I>,
    stages: impl FnOnce(&Edges, &mut State<I>) -> ST,
) -> Result<(), Error>
where
    I: Input + HasLen,
    TC: ToTargetBytesConverter<I, State<I>>,
    F: Feedback<Manager<I>, I, Observers, State<I>> + StateInitializer<State<I>>,
    IF: InputFilter<Manager<I>, I, State<I>>,
    ST: StagesTuple<Executor<I>, Manager<I>, State<I>, StdFuzzerOf<I, F, TC, IF>> + HasConstLen,
{
    let program = &options.target[0];
    // AFL++ assumes a map of at least 64 KiB, larger if the target needs more.
    let dumped = Command::new(program)
        .env("AFL_DUMP_MAP_SIZE", "1")
        .output()?;
    let map_size = String::from_utf8_lossy(&dumped.stdout)
        .trim()
        .parse::<usize>()
        .map_err(|e| Error::illegal_state(format!("{program} reported no map size: {e}")))?
        .max(1 << 16)
        .next_multiple_of(64);

    let mut shmem_provider = UnixShMemProvider::new()?;
    let mut shmem = shmem_provider.new_shmem(map_size)?;
    // SAFETY: the fuzzer is single threaded, and the map outlives the observer.
    unsafe { shmem.write_to_env("__AFL_SHM_ID")? };
    let edges = unsafe {
        HitcountsMapObserver::new(StdMapObserver::from_mut_ptr(
            "edges",
            shmem.as_mut_ptr(),
            map_size,
        ))
    }
    .track_indices()
    .track_novelties();
    let time = TimeObserver::new("time");

    let mut feedback = feedback_or!(
        MaxMapFeedback::new(&edges),
        TimeFeedback::new(&time),
        feedback
    );
    // Crashes are deduplicated by their coverage, as AFL++ does.
    let mut objective = feedback_and_fast!(
        CrashFeedback::new(),
        MaxMapFeedback::with_name("crashes", &edges)
    );
    let mut state = StdState::new(
        StdRand::new(),
        InMemoryCorpus::new(),
        InMemoryCorpus::new(),
        &mut feedback,
        &mut objective,
    )?;
    if !options.dictionaries.is_empty() {
        state.add_metadata(Tokens::new().add_from_files(&options.dictionaries)?);
    }

    let mut last_record = Duration::ZERO;
    let stats_monitor = OnDiskJsonMonitor::new(
        options.output.join("stats.jsonl"),
        Box::new(move |manager: &mut ClientStatsManager| {
            let run_time = manager.global_stats().run_time;
            let record = run_time >= last_record + STATS_INTERVAL;
            if record {
                last_record = run_time;
            }
            record
        }) as Box<dyn FnMut(&mut ClientStatsManager) -> bool>,
    );
    let print: fn(&str) = |line| println!("{line}");
    let mut manager = SimpleEventManager::new((SimpleMonitor::new(print), stats_monitor));

    let corpus_dir = options.output.join("corpus");
    let crashes_dir = options.output.join("crashes");
    fs::create_dir_all(&corpus_dir)?;
    fs::create_dir_all(&crashes_dir)?;
    let mut stages = (
        DumpStage {
            corpus_dir,
            crashes_dir,
            last_entry: None,
            last_crash: None,
        },
        stages(&edges, &mut state),
    );
    let mut fuzzer = StdFuzzerBuilder::new()
        .target_bytes_converter(converter)
        .scheduler(IndexesLenTimeMinimizerScheduler::new(
            &edges,
            QueueScheduler::new(),
        ))
        .feedback(feedback)
        .objective(objective)
        .input_filter(input_filter)
        .build();

    // libAFLDriver targets run persistently and initialize before the forkserver starts. A
    // timed-out child is killed with SIGKILL, as afl-fuzz does: a child that stopped itself at the
    // end of a run just as the run timed out keeps LibAFL's default SIGTERM pending, and the
    // forkserver then waits for it to exit forever.
    let mut executor = ForkserverExecutor::builder()
        .program(program)
        .parse_afl_cmdline(&options.target[1..])
        .coverage_map_size(map_size)
        .timeout(Duration::from_millis(options.timeout))
        .kill_signal(Signal::SIGKILL)
        .is_persistent(true)
        .is_deferred_frksrv(true)
        .shmem_provider(&mut shmem_provider)
        .build_dynamic_map(edges, tuple_list!(time))?;

    for input in initial_inputs {
        fuzzer.add_input(&mut state, &mut executor, &mut manager, input)?;
    }
    fuzzer.fuzz_loop(&mut stages, &mut executor, &mut state, &mut manager)
}

/// Writes the target bytes of the new corpus entries and crashes to disk.
///
/// LibAFL's own dump stages write the whole corpus again whenever it has not
/// grown since their last run.
struct DumpStage {
    corpus_dir: PathBuf,
    crashes_dir: PathBuf,
    last_entry: Option<CorpusId>,
    last_crash: Option<CorpusId>,
}

impl<E, EM, I, Z> Stage<E, EM, State<I>, Z> for DumpStage
where
    I: Input,
    Z: ToTargetBytesConverter<I, State<I>>,
{
    fn perform(
        &mut self,
        fuzzer: &mut Z,
        _executor: &mut E,
        state: &mut State<I>,
        _manager: &mut EM,
    ) -> Result<(), Error> {
        dump(fuzzer, state, false, &mut self.last_entry, &self.corpus_dir)?;
        dump(fuzzer, state, true, &mut self.last_crash, &self.crashes_dir)
    }
}

impl<I> Restartable<State<I>> for DumpStage {
    fn should_restart(&mut self, _state: &mut State<I>) -> Result<bool, Error> {
        Ok(true)
    }

    fn clear_progress(&mut self, _state: &mut State<I>) -> Result<(), Error> {
        Ok(())
    }
}

/// Write the entries of the corpus or the crashes after `last`, named by their id.
fn dump<I, Z>(
    fuzzer: &mut Z,
    state: &mut State<I>,
    crashes: bool,
    last: &mut Option<CorpusId>,
    dir: &Path,
) -> Result<(), Error>
where
    I: Input,
    Z: ToTargetBytesConverter<I, State<I>>,
{
    loop {
        let entries = if crashes {
            state.solutions()
        } else {
            state.corpus()
        };
        let Some(id) = last.map_or_else(|| entries.first(), |id| entries.next(id)) else {
            return Ok(());
        };
        let input = entries.cloned_input_for_id(id)?;
        fs::write(
            dir.join(format!("{:06}", id.0)),
            &*fuzzer.convert_to_target_bytes(state, &input),
        )?;
        *last = Some(id);
    }
}
