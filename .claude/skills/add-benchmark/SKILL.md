---
name: add-benchmark
description: Add a hashlib benchmark: benchmark/<algo>.dart and its group in benchmark/benchmark.dart. Use for a new algorithm, a competing package, or "add benchmarks". For before/after numbers use benchmark.
argument-hint: "<algorithm> [competing package]"
---

# Add a benchmark: one file, one registration

A benchmark is done when it runs on its own **and** appears in the suite that
generates BENCHMARK.md. Copy the shape of `benchmark/sha256.dart` (a hash
with three competitors), `benchmark/hmac_sha256.dart` (a MAC), or
`benchmark/argon2.dart` (a KDF measured per security level).

## 1. `benchmark/<algo>.dart`

**A comparison is not mandatory.** Compare against `crypto`, `pointycastle`
or `hash` when they implement the algorithm. When nothing comparable exists, a
hashlib-only benchmark is fine (BLAKE-2s and the xxHash rows have only the
hashlib column). Never add a dependency just to have a peer; a new dev
dependency needs the maintainer's approval first (AGENTS.md).

- Header: the `// Copyright (c) <year>, Sudipto Chandra` lines.
- Imports: `package:hashlib/hashlib.dart` and each compared package with a
  short prefix (`as crypto`, `as hash`, `as pc`), then
  `package:microbench/microbench.dart` (the harness: `SyncBenchmark`,
  `AsyncBenchmark`, `runMain`, `Metric`; see
  [microbench](https://bitanon.dev/microbench/)) and `'_common.dart'` (the
  message sizes and the table helpers `measureSizes`, `measureTable` and
  `unless`).
- One `SyncBenchmark` subclass per library, named `HashlibBenchmark`,
  `CryptoBenchmark`, `HashBenchmark`, `PointyCastleBenchmark` (the file is
  imported with a prefix, so the names repeat across files). The name passed
  to `super` is the library as the table shows it: `'hashlib'`, `'crypto'`,
  `'hash'`, `'PointyCastle'`.
- **Every library gets the same input type: a `Uint8List`**, built in the
  constructor as `Uint8List.fromList(List.filled(size, 0x3f))`. Keys,
  passwords and salts are `Uint8List` too, shared by all classes in the file.
  PointyCastle and others accept nothing else, and a plain `List<int>` makes
  every byte read an interface call, so mixing types skews a row. Only a
  library whose API takes a `String` (package:bcrypt's password, package:otp's
  base32 secret) gets one; then hashlib does the same conversion inside
  `run()`. Keep
  everything out of `run()` except the work being measured, and return the
  result from `run()` so it is not optimized away. A one-shot
  `hashlib.<algo>.convert(input).bytes` is the call to measure; for
  PointyCastle, constructing the digest inside `run()` matches how its users
  call it.
- `run()` returns `Object?`; `setup()` and `teardown()` run outside the
  timing.
- `main` measures one table with `measureSizes` over the standard
  `messageSizes` (2 MB, 1 KB, 10 B), in a group named as in the README,
  **hashlib first**, the baseline of the ratios:
  ```dart
  void main(List<String> args) => runMain(args, () async {
        await measureSizes('SHA-256', {
          'SHA-256': (size) => [
                HashlibBenchmark(size),
                CryptoBenchmark(size),
                PointyCastleBenchmark(size),
              ],
        });
      });
  ```
  Use the same rows, in the same order, as the group in `benchmark.dart`.

**KDFs are not throughput benchmarks.** Argon2, scrypt, bcrypt and PBKDF2 take
a `*Security` preset instead of a size and pass none to `super`. Their `main`
calls `measureTable` with a column per preset (`(s) => s.name`) and
`metric: Metric.runtime`, and wraps every other library in
`unless(s == XSecurity.strong, '<name>', () => ...)`, which leaves the
`strong` cell empty (one derivation there takes seconds and gigabytes).
Generators that make one value per run (HOTP, TOTP, UUID) also pass no size
and use `metric: Metric.rate` with a single `'Per second'` column.

## 2. Register it in `benchmark/benchmark.dart`

- `import '<algo>.dart' as <algo>;` next to the others.
- **Hash, MAC or checksum:** add a `"<Display Name>": (size) => [...]` group
  to `hashFunctions`, next to its family (MD, SHA-1, SHA-2, SHA-3, RIPEMD,
  BLAKE2, Poly1305, xxHash, SM3), using the README's algorithm name.
  **hashlib is listed first**: it is the baseline for every ratio.
- **KDF:** add a group to `keyDerivators`. Its columns are the `kdfLevels`
  records (`little`, `moderate`, `good`, `strong`); add the algorithm's
  preset as a field of the `KdfLevel` record type and of each level. Wrap
  competitors in `unless(l.name == 'strong', ...)`.
- **One value per run** (OTP, UUID): add a group to `generators`.
- A new package needs a `- **Name** : https://pub.dev/packages/...` line in
  `writeHeaders()` and an entry under `dev_dependencies` only (never
  `dependencies`), with a version range like the others.

## 3. Check

```sh
dart analyze --fatal-infos                  # benchmark/ is analyzed too
dart run benchmark/<algo>.dart --quick      # the new file on its own, JIT
dart run microbench benchmark/<algo>.dart   # the same, compiled to native
dart run benchmark/benchmark.dart --quick --filter='<Display Name> /'
                                            # its rows in the suite's tables
```

Read the output: every library should produce a speed, and the ratios should
be plausible against the neighbouring algorithms in BENCHMARK.md. A competitor
ten times faster usually means the inputs differ in type or content, or its
setup ran outside `run()`; make the inputs and the work identical. Add
`--verify` to check that every row of a group returns the same output
(skip it where outputs legitimately differ: OTPs over time, UUIDs).

**Never commit a regenerated BENCHMARK.md** unless you are on one of the
maintainer's reference machines (the ones `sh scripts/benchmark.sh` and
`scripts\benchmark.bat` name in their footer) and were asked to.
Leave BENCHMARK.md for the maintainer.
