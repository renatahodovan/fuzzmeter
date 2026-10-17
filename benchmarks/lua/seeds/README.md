Seed corpus of the `fuzz_lua` fuzz target
=========================================

Small Lua programs that load in text mode and run without an error in the
harness of `fuzz_lua.c` (Lua 5.5, io functions and print neutered), each at
most 4 KiB. They are top-level statement groups cut out of larger files, so a
file can rely on globals of its neighbours only if they came out in the same
piece. Duplicates (up to whitespace) are dropped. Files that need the file
system, other processes, C modules or the environment are left out.

`benchmarks/lua/build.sh` zips the `*.lua` files into
`fuzz_lua_seed_corpus.zip` in the output directory of the image.

Sources
-------

* `testes-*.lua`: the Lua test suite (`testes/`) of https://github.com/lua/lua
  at b35736b9d71182bae67492af2a387b3f6e89fd05, the revision the benchmark
  builds. MIT license, Copyright (C) Lua.org, PUC-Rio.
* `manual-*.lua`: the examples of the Lua reference manual (`manual/manual.of`)
  of the same revision, freely available under the terms of the Lua license.
* `rosetta-<task>-*.lua`: the Lua solutions of the Rosetta Code tasks in
  https://github.com/acmeism/RosettaCodeData at
  1d475861d7141ef2fafff293d9339f56e4b0f5db (`Task/<task>/Lua/`). The content of
  Rosetta Code is available under the GNU Free Documentation License 1.2.
