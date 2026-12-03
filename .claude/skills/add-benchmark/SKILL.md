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
  short prefix (`as crypto`, `as hash`, `as pc`), then `'_base.dart'`.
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
- `main()` prints a `--------- <Name> ----------` heading and loops over the
  three standard sizes `[5 << 20, 1 << 10, 10]`, printing
  `---- message: ${formatSize(size)} ----` and calling
  `HashlibBenchmark(size).measureDiff([...others])`.

**KDFs are not throughput benchmarks.** Argon2, scrypt, bcrypt and PBKDF2 take
a `*Security` preset instead of a size, pass `0` as the size to `super`, and
are reported as runtime per level (`metric: runtime`), not speed. Generators
that make one value per run (HOTP, TOTP, UUID) also pass `0` and use
`metric: perSecond`.

## 2. Register it in `benchmark/benchmark.dart`

- `import '<algo>.dart' as <algo>;` next to the others.
- **Hash, MAC or checksum:** add a `"<Display Name>": [...]` group to
  `buildHashFunctions`, next to its family (MD, SHA-1, SHA-2, SHA-3, RIPEMD,
  BLAKE2, Poly1305, xxHash, SM3), using the README's algorithm name.
  **hashlib is listed first**: it is the baseline for every ratio.
- **KDF:** add a group to the map inside `measureKeyDerivation`, one preset
  per column (`little`, `moderate`, `good`, `strong`). Wrap competitors in
  `peer(...)`, which puts a `NotMeasured` placeholder in the `strong` column
  (one derivation there takes seconds and gigabytes).
- **One value per run** (OTP, UUID, random): add a group to
  `measureGenerators`.
- A new package needs a `- **Name** : https://pub.dev/packages/...` line in
  `dumpHeaders()` and an entry under `dev_dependencies` only (never
  `dependencies`), with a version range like the others.

## 3. Check

```sh
dart analyze --fatal-infos                  # benchmark/ is analyzed too
dart run benchmark/<algo>.dart              # quick look, JIT
dart compile exe benchmark/<algo>.dart -o build/<algo> && ./build/<algo>
```

Read the output: every library should produce a speed, and the ratios should
be plausible against the neighbouring algorithms in BENCHMARK.md. A competitor
ten times faster usually means the inputs differ in type or content, or its
setup ran outside `run()`; make the inputs and the work identical. Before
measuring, check that every library's `run()` returns the same output.

**Never commit a regenerated BENCHMARK.md** unless you are on one of the
maintainer's reference machines (the ones `sh scripts/benchmark.sh` and
`scripts\benchmark.bat` name in their footer) and were asked to.
Leave BENCHMARK.md for the maintainer.
