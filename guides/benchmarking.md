# Benchmarking

Speed is one of hashlib's promises, so a change made for speed comes with
numbers, and a change made for anything else must not lose any. This guide
covers the benchmark suite, how to measure a change, how to add a
benchmark, and how `BENCHMARK.md` is made.

## The suite

```text
benchmark/
  benchmark.dart   the full suite: hash functions, key expansion,
                   one-time passwords and UUIDs, key derivators
  <algo>.dart      one algorithm's benchmarks, runnable on its own
  _common.dart     messageSizes, measureSizes, unless
```

The benchmarks use [microbench](https://pub.dev/packages/microbench). Each
library gets one benchmark class per algorithm, such as
`HashlibBenchmark` and `CryptoBenchmark` in `benchmark/sha256.dart`, and
each row is named by its library: `'hashlib'`, `'crypto'`, `'hash'`,
`'PointyCastle'`. Hashes run on messages of 2 MiB, 1 KiB and 10 bytes.
Password hashes run once per security preset and report the time of one
call, and HOTP, TOTP and UUIDs report how many they make per second.

## Measure a change

Measure one algorithm, before and after, with the same command:

```sh
dart run microbench benchmark/sha256.dart
dart run benchmark/benchmark.dart --quick --filter='SHA-256 /'
```

The first runs one file compiled to a native executable. The second runs
the matching rows of the full suite. `--quick` is for a first look; for
numbers to report, use the default length or `--full`, on an idle machine,
one benchmark at a time.

A speed change also proves its output is unchanged:

```sh
dart test test/sha256_test.dart test/compare/sha256_test.dart
```

What to measure:

- **The VM first.** Speed on the VM, native and JIT, comes first. A
  `_32bit` sink runs only on the web, so a change there is measured in
  node.
- **Everything that shares the code.** A change to `BlockHashSink` or
  another base touches every hash: measure one 32-bit hash (SHA-256), one
  64-bit hash (SHA-512 or BLAKE2b) and one where 10-byte messages matter
  (MD5).
- **Rows you did not touch.** If an untouched row moves, the cause may be
  code placement rather than your change: confirm before you claim a gain.

## Add a benchmark

1. Copy the shape of `benchmark/sha256.dart` (a hash against other
   libraries), `benchmark/hmac_sha256.dart` (a MAC) or
   `benchmark/argon2.dart` (a password hash with a column per preset).
2. Use the same input for every library: a `Uint8List` of the message
   size, and keys, salts and passwords shared by every class in the file.
3. In `run()`, call the library the way its users do: hashlib's
   `convert(input).bytes`, or a checksum's `codeBytes(input)`.
4. Register it in `benchmark/benchmark.dart`, next to its family: a hash,
   MAC or checksum in `hashFunctions`, a password hash in `keyDerivators`,
   and anything that makes one value per run in `generators`.

Other libraries skip the `strong` presets, where one derivation takes
seconds and up to 2 GB: wrap them in `unless(...)`.

## BENCHMARK.md

`BENCHMARK.md` and the tables in the README come from the maintainer's
reference machines, and the last line of the file names the one that made
it. Numbers from any other machine never go into it, and runs are never
mixed or picked: a file is one run of the whole suite.

```sh
sh scripts/benchmark.sh      # or scripts\benchmark.bat on Windows
```

It runs the VM tests, compiles `benchmark/benchmark.dart`, runs it with
`--full`, writes `BENCHMARK.md`, saves the run to `build/benchmark.jsonl`,
and copies the tables into the README between
`<!-- file: BENCHMARK.md -->` and `<!-- end BENCHMARK.md -->`. Leave it to
the maintainer.

[All guides](README.md) · Next: [Vocabulary](vocabulary.md)
