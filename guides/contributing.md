# Contributing

How to set up hashlib, the checks every change passes, and the places a
new algorithm touches. [Architecture](architecture.md) explains the code,
and [AGENTS.md](../AGENTS.md) holds every rule in full, for people and
coding agents alike.

## Set up

```sh
git clone https://github.com/bitanon/hashlib.git
cd hashlib
dart pub get
```

Each script in `scripts/` has a `.sh` and a `.bat` twin, so every command
below also runs on Windows. Run `sh scripts/globals.sh` once to install the
coverage tools.

## While you work

Run the VM tests, which are the quickest, on the files you change:

```sh
dart test -p vm
dart test -p vm test/sha256_test.dart
```

Keep `lib/` at 100% line coverage, and give every public element a dartdoc
comment: `dart analyze` fails on a missing one. The SDK floor is Dart 3.0,
so no language feature newer than 3.0, and no runtime dependency but
convertlib.

## Before a change is ready

| Check         | Command                                                              | Passes when                     |
| ------------- | -------------------------------------------------------------------- | ------------------------------- |
| Format        | `dart format --output=none --set-exit-if-changed .`                  | It exits with 0.                |
| Analyze       | `dart analyze --fatal-infos`                                         | It finds no issues at all.      |
| VM and node   | `dart test -p vm,node`                                               | Every test passes.              |
| Wasm          | `dart test -P wasm -j 2`, with no other `dart` command running       | Every test passes.              |
| Integration   | `cd test_integration && dart pub get && dart run main.dart`          | It runs without an error.       |
| API coverage  | `dart run tool/check_integration_api.dart`                           | The app uses every API element. |
| Line coverage | `sh scripts/coverage.sh`, then `dart run tool/check_coverage.dart`   | `lib/` is at 100%.              |

CI runs format, analyze, the tests and coverage, with the tests on the
stable SDK and on Dart 3.0.
A change to a `_32bit` or `_64bit` file also needs its twin test in
`test/platform/`, as [Testing](testing.md#the-32-bit-twins) explains.

## Changing what an algorithm outputs

Stored hashes, signatures and passwords depend on the exact output of every
algorithm, so a change to the output of an existing one is a breaking
change. That includes a fix for a spec violation. Write a test that shows
the change, citing the spec, and open an issue to decide it before
changing the code.

## Fixing a bug

1. Write a test that fails because of the bug, with the expected value
   from an outside source: a spec vector or another implementation.
2. Fix the cause, not the symptom, and check the algorithms that share the
   code, and the `_32bit` twin, for the same bug.
3. The test passes, and every check above stays green.

## Adding an algorithm

A new hash, checksum, MAC or KDF touches these places, in order:

1. **Spec and vectors.** Find the spec, its official test vectors, and a
   reference implementation to compare against.
2. **Sink.** `lib/src/algorithms/<family>/`, on `BlockHashSink` or
   `HashDigestSink`. A 64-bit algorithm gets a `_32bit` twin and a
   dispatcher.
3. **Wrapper.** `lib/src/<algo>.dart`: a private `const` class, a `const`
   instance, and `<algo>sum()`. A fast non-cryptographic hash also gets
   `<algo>code()` and the warning that it is not secure.
4. **Export.** Add the file to `lib/src/hashlib.dart`, and give every
   public element a `{@category ...}` line, the same as its neighbors.
5. **Tests.** `test/<algo>_test.dart` with the cited vectors, a
   comparison in `test/compare/` if another Dart package has it, and a
   twin test in `test/platform/` for a `_32bit` sink.
6. **Integration.** Calls in `test_integration/src/` for every new public
   element.
7. **Benchmark.** `benchmark/<algo>.dart`, and its rows in
   `benchmark/benchmark.dart`, as [Benchmarking](benchmarking.md#add-a-benchmark)
   describes.
8. **README.** A row in the "Supported algorithms" tables.
9. **CHANGELOG.** A bullet under `# _next_`.

## Speed

A change made for speed comes with numbers from before and after, from the
same machine, and the same output. Speed on the VM comes first; the web
must stay correct, and its speed comes second.
[Benchmarking](benchmarking.md) covers measuring a change.
`BENCHMARK.md` and the README tables are regenerated on the maintainer's
reference machines only.

## CHANGELOG

Every change that users can see gets a bullet under `# _next_` at the top
of `CHANGELOG.md`: new or changed API, changed output or behavior, a speed
gain with its numbers, or user-facing docs. Tests, tooling, CI and
benchmark results get none. A released `# X.Y.Z` section is never edited.

## Docs

- `example/hashlib_example.dart` mirrors the README's usage section; keep
  the two in sync, and run every example you change.
- Check every value a doc shows by running the code.
- The guides live in `guides/`, listed in [guides/README.md](README.md),
  and bitanon.dev builds a page from each. Eight of them are also the
  pages of the API reference's categories, set in `dartdoc_options.yaml`.
- `screenshots/` holds the images pub.dev shows (`screenshots:` in
  `pubspec.yaml`), the first of which the README shows too. They are
  captured from real runs with a transparent page, for light and dark
  themes. Capture them again when the output they show changes.

[All guides](README.md) · Next: [Testing](testing.md)
