//! LibAFL's port of Nautilus: grammar-based generation and tree mutations.

use std::{fs, path::PathBuf};

use clap::Parser;
use fuzzmeter_libafl::{Options, fuzz};
use libafl::{
    BloomInputFilter, HasMetadata,
    feedbacks::{NautilusChunksMetadata, NautilusFeedback},
    generators::{NautilusContext, NautilusGenerator},
    inputs::{Input, NautilusBytesConverter, NautilusInput},
    mutators::{
        HavocScheduledMutator, NautilusRandomMutator, NautilusRecursionMutator,
        NautilusSpliceMutator,
    },
    stages::StdMutationalStage,
};
use libafl_bolts::{rands::StdRand, tuples::tuple_list};

/// The largest tree, in nodes, that Nautilus generates and mutates, unless a campaign sets it in
/// NAUTILUS_MAX_TREE_SIZE, as for Nautilus: the default `max_tree_size` of Nautilus 2.0. LibAFL's
/// examples use 15, which in the converted grammars, where every quantifier is a rule of its own,
/// leaves room for little more than the shortest derivation.
const TREE_DEPTH: usize = 1000;
/// The number of generated initial inputs, as in LibAFL's Nautilus examples.
const GENERATED_INPUTS: usize = 8;

#[derive(Debug, Parser)]
struct Opt {
    #[command(flatten)]
    options: Options,
    /// Nautilus grammar, JSON or Python.
    #[arg(short = 'g')]
    grammar: PathBuf,
    /// Directory of seed trees: Nautilus inputs serialized as LibAFL serializes its inputs.
    #[arg(long)]
    trees: Option<PathBuf>,
}

fn main() -> Result<(), libafl::Error> {
    let opt = Opt::parse();
    let tree_depth = std::env::var("NAUTILUS_MAX_TREE_SIZE")
        .ok()
        .and_then(|size| size.parse().ok())
        .unwrap_or(TREE_DEPTH);
    let mut context = NautilusContext::from_file(tree_depth, &opt.grammar)?;
    // A grammar whose shortest derivation is larger than the trees of the examples could not
    // generate anything, so the trees grow to that derivation where it needs more.
    let min_len = context.ctx.get_min_len_for_nt(context.ctx.nt_id("START"));
    if min_len > tree_depth {
        context.ctx.initialize(min_len);
    }
    // The seed trees are read as LibAFL's load_initial_inputs reads inputs.
    let mut inputs = vec![];
    if let Some(trees) = &opt.trees {
        for entry in fs::read_dir(trees)? {
            inputs.push(NautilusInput::from_file(entry?.path())?);
        }
    }
    println!("Loaded {} seed trees", inputs.len());
    if inputs.is_empty() {
        let generator = NautilusGenerator::new(&context);
        let start = generator.nonterminal("START");
        let mut rand = StdRand::new();
        inputs.extend((0..GENERATED_INPUTS).map(|_| {
            let mut input = NautilusInput::empty();
            let len = context.ctx.get_random_len_for_nt(&start);
            generator.generate_from_nonterminal(&mut rand, &mut input, start, len);
            input
        }));
    }
    fuzz(
        &opt.options,
        NautilusBytesConverter::new(&context),
        NautilusFeedback::new(&context),
        // As in LibAFL's forkserver Nautilus example, an input is executed only once.
        BloomInputFilter::default(),
        inputs,
        |_, state| {
            // The splice mutator draws subtrees from the chunk store of the feedback.
            state.add_metadata(NautilusChunksMetadata::new(
                opt.options.output.join("nautilus").to_string_lossy().into(),
            ));
            // The mutator mix of LibAFL's Nautilus examples.
            tuple_list!(StdMutationalStage::new(
                HavocScheduledMutator::with_max_stack_pow(
                    tuple_list!(
                        NautilusRandomMutator::new(&context),
                        NautilusRandomMutator::new(&context),
                        NautilusRandomMutator::new(&context),
                        NautilusRandomMutator::new(&context),
                        NautilusRandomMutator::new(&context),
                        NautilusRandomMutator::new(&context),
                        NautilusRecursionMutator::new(&context),
                        NautilusSpliceMutator::new(&context),
                        NautilusSpliceMutator::new(&context),
                        NautilusSpliceMutator::new(&context),
                    ),
                    2,
                )
            ))
        },
    )
}
