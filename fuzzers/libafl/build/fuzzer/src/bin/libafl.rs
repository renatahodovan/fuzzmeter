//! LibAFL's havoc mutations on raw bytes: the engine baseline of the other LibAFL fuzzers.

use clap::Parser;
use fuzzmeter_libafl::{Options, fuzz, seeds};
use libafl::{
    feedbacks::ConstFeedback,
    fuzzer::NopInputFilter,
    inputs::{BytesInput, BytesInputConverter},
    mutators::{HavocScheduledMutator, havoc_mutations, tokens_mutations},
    stages::StdMutationalStage,
};
use libafl_bolts::tuples::{Merge, tuple_list};

fn main() -> Result<(), libafl::Error> {
    let options = Options::parse();
    let inputs = seeds(&options)?.into_iter().map(BytesInput::new).collect();
    fuzz(
        &options,
        BytesInputConverter::new(),
        ConstFeedback::False,
        NopInputFilter,
        inputs,
        |_, _| {
            tuple_list!(StdMutationalStage::new(HavocScheduledMutator::new(
                havoc_mutations().merge(tokens_mutations())
            )))
        },
    )
}
