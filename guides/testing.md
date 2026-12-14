# Testing

A hash can be wrong and still look right: its output is random-looking
bytes of the right length, and it gives the same output every time. Only a
value from outside the code can show it is wrong. hashlib's tests take
every expected value from a spec, from a reference implementation or from
another Dart package, never from hashlib itself. This guide covers where
the tests live, what they check, and how to run them on every platform.

## Where the tests live

```text
test/
  <algo>_test.dart      one algorithm: a `final tests = {input: hex}` map,
                        then known answers, paths agree, rejection
  <feature>_test.dart   features: random, uuid, streaming, hotp, totp, ...
  core/                 the bases in lib/src/core/
  compare/              each algorithm against other Dart packages
  platform/             the 32-bit twins against the 64-bit sinks
  fixtures/             long vector tables, <algo>_vectors.dart
  utils.dart            inputTypes, expectInputTypesAgree
test_integration/       an app that calls every public API element
```

## What an algorithm test checks

- **Known answers.** The official vectors of the standard: the RFC, FIPS
  or NIST CAVP vectors, or the reference implementation's. Each cites its
  source in the file. Inputs cover the empty string, one byte, and the
  lengths around the block size (`block - 1`, `block`, `block + 1`), where
  padding and length bugs hide. The million-`a` vectors are there with
  `skip: true`, as they are slow.
- **Paths agree.** `convert`, `string`, a sink fed in pieces, `bind` and
  the other streams give the same digest, and every kind of input list in
  `inputTypes` does too (`expectInputTypesAgree`). `reset()`, a second
  `close()` and use after close behave as documented.
- **Rejection.** Bad key, salt, digest and parameter lengths throw the
  documented error.
- **Secrets.** `dispose()` zeroes the buffers and key copies it owns, and a
  disposed object throws.

## Other Dart packages

`test/compare/` checks each algorithm byte for byte against another
implementation over random inputs of every length from 0 to 99: `crypto`,
`pointycastle`, `hash`, `cryptography`, and `argon2`, `bcrypt`, `sha3`,
`xxh3`, `otp`, `uuid` and `archive` for their algorithms. A divergence in
padding, byte order or a block edge fails here even when it slipped past
the fixed vectors.

Pick references in this order: the spec linked in the algorithm's dartdoc,
its reference implementation, then the other packages. A reference that
disagrees with the spec loses. A mismatch is a finding, not a test to
adjust: shipped output does not change without the maintainer's decision.

## The 32-bit twins

The web runs the `_32bit` sink of every 64-bit algorithm, as
[Architecture](architecture.md#two-implementations-of-64-bit-algorithms)
explains. Many vector tests are tagged `vm-only`, so a green node run can
be green because they were skipped. `test/platform/<algo>_32bit_test.dart`
imports both sinks directly and compares their output on the VM, so the
32-bit code is proven where it is fast to test. `test/platform/xxh_web_test.dart` runs on every platform.

A change to a `_32bit` or `_64bit` file runs its twin test. An algorithm
with no twin test needs a script that hashes the same inputs on the VM and
in node (`dart compile js`), and a diff of the two outputs.

## Every platform

```sh
dart test -p vm            # quick, while you work
dart test                  # vm, node and chrome, as dart_test.yaml sets
dart test -P wasm -j 2     # dart2wasm in Chrome; run no other dart command meanwhile
```

Tags: `vm-only` for a test that needs `dart:io`, a fixture file or a long
fuzz, and `node-only` for one that only makes sense there. Put `@Tags` on a
`library;` directive. Every test has a 1-minute timeout, and two tests with
the same name fail the run.

## Coverage

`lib/` stays at 100% line coverage. CI collects it, but does not fail on a
drop, so check it after every change to `lib/`:

```sh
sh scripts/coverage.sh
dart run tool/check_coverage.dart
```

Coverage runs on the VM, which reaches the `_32bit` sinks through the twin
tests. Close an uncovered line with a test that reaches it for a reason,
not by deleting the line.

## The integration app

`test_integration/` is a package of its own that depends on hashlib and
uses every public feature the way an app does, one `src/` file per area of
the README. `dart run tool/check_integration_api.dart` fails if a public
element is never used there, so a new API needs a call in
`test_integration/src/`.

[All guides](README.md) · Next: [Benchmarking](benchmarking.md)
