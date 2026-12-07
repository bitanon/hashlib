---
name: preflight
description: Run every hashlib CI gate locally (format, analyze, vm/node/wasm, 32-bit twins, integration, coverage) and report one table. Use before committing, "check", "is this ready?", after any code change, or a release.
argument-hint: "[release]"
---

# Preflight: mirror CI locally

Run from the repo root. **Run every gate that applies, even after a failure**,
so the report shows everything at once; then fix and re-run until green. Each
`scripts/*.sh` has a `.bat` twin; on Windows use the `.bat` or Git Bash.

| # | Gate | Command | When |
|---|---|---|---|
| 0 | deps | `dart pub get` | `pubspec.yaml` changed, or first run |
| 1 | format | `dart format --output=none --set-exit-if-changed .` | always |
| 2 | analyze | `dart analyze --fatal-infos` | always |
| 3 | vm | `dart test -p vm` | always |
| 4 | node | `dart test -p node` | always (CI runs it on every push) |
| 5 | wasm | `dart test -P wasm` | always if Chrome is installed; else SKIPPED with reason |
| 6 | twins | 32-bit equivalence check (below) | a `_32bit`/`_64bit` file or dispatcher changed |
| 7 | integration | `cd test_integration && dart pub get && dart run main.dart`, then `dart run tool/check_integration_api.dart` | always |
| 8 | coverage | `sh scripts/coverage.sh`, then `dart run tool/check_coverage.dart` | `lib/` changed |
| 9 | publish | `dart pub publish --dry-run` | `release` argument |

- Iterating mid-task, `dart test -p vm test/<algo>_test.dart` is fine, but
  preflight always runs the full suites: `test/core/`, `test/compare/` and
  `test/random/` exercise shared code paths.
- Run gate 5 as its **own command**, never chained after others: chained, it
  has hung. Plain `dart test` runs vm, node and chrome (`dart_test.yaml`).
- **pana is not a local gate.** CI's release matrix runs
  `pana --exit-code-threshold 0`; don't install or run it here.
- First coverage run on a machine: `sh scripts/globals.sh` once.

## Twins gate

Many 64-bit vector tests are tagged `vm-only`, so a green node run can be
green-by-skip. When a `_32bit` file or a dispatcher changed:

- run its twin test on the VM, which compares `_32bit` against `_64bit`
  directly (`ls test/*_32bit_test.dart`), and `test/xxh_web_test.dart` for
  xxHash;
- if there is no twin test for that algorithm, write a throwaway script in the
  scratchpad that hashes inputs of lengths 0, 1, blockLength−1, blockLength,
  blockLength+1 and 1000 (plus random data), run it with `dart run` and with
  `dart compile js` + `node`, and diff the two outputs.

## On failure

- **format:** run `dart format .` and re-check; this is the one failure you fix
  automatically.
- **vm passes, node or wasm fails:** suspect JS int semantics (53-bit ints,
  32-bit bitwise ops) or typed-data views on wasm; see the `optimize` skill,
  section 5.
- **coverage:** `lib/` must stay at **100%** line coverage (CI doesn't enforce
  it). `tool/check_coverage.dart` lists every uncovered line; add tests until
  it exits 0.
- **A tool is missing** (Node.js, Chrome, a global package): report the gate as
  SKIPPED with the reason and how to install it; never report it as passed.
- Never "fix" a failure with `// ignore:`, a skipped test, a changed expected
  vector, or a raised SDK constraint. Report it.

## Report

One table: gate, PASS / FAIL / SKIPPED (with reason), and for failures the
trimmed output, the file:line it points at and a one-line hypothesis. A
`pubspec.yaml` version or `BENCHMARK.md` change the task didn't call for is
itself a failure: flag it. Preflight never commits, tags or pushes.
