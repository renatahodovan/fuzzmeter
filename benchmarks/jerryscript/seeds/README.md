Seed corpus of the `jerry` fuzz target
======================================

JavaScript programs that parse as a script and run to the end, their promise
jobs included, within the timeout of the fuzz target (1 s) and without an
uncaught exception in the harness of `jerry-main/main-libfuzzer.c`, each at
most 4 KiB.

The harness registers none of the functions that `jerry-main/main-desktop.c`
gives the tests, so every call of `assert`, `print` and `gc` is rewritten to
`void (<its arguments>)` (`void 0` without arguments), also in the code that a
test passes to `eval` or `Function` as a string literal. The arguments are
still evaluated; nothing is checked. The license header comment at the top of
each file is removed; the notice is below. Tests that need `createRealm`, use
`assert` or `print` as a value, hit a resource limit of the engine, or are
expected to end with an error (`tests/jerry/fail/`) are left out.

`benchmarks/jerryscript/build.sh` zips the `*.js` files into
`jerry_seed_corpus.zip` in the output directory of the image.

Sources
-------

* `test_*.js`: `tests/jerry/*.js` of
  https://github.com/jerryscript-project/jerryscript at
  b7069350c2e52e7dc721dfb75f067147bd79b39b, the revision the benchmark builds.
* `esnext_*.js`: `tests/jerry/es.next/*.js` of the same revision.
* `bench_*.js`: `tests/benchmarks/jerry/*.js` of the same revision.

Copyright JS Foundation and other contributors, http://js.foundation.
Licensed under the Apache License, Version 2.0
(http://www.apache.org/licenses/LICENSE-2.0).
