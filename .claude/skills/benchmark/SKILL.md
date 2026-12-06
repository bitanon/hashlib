---
name: benchmark
description: Measure a hashlib performance change before and after (compiled exe, interleaved runs, node for _32bit code) and prove identical output. Use when optimizing, "is this faster?", or any hot-path change.
argument-hint: "<algorithm> [baseline-git-ref]"
---

# Benchmark: trustworthy before/after numbers

Performance is a headline feature of this package (BENCHMARK.md is marketing).
But JIT warmup, machine load, and cross-machine variance produce lying
numbers. This skill produces numbers you can actually compare — and keeps
you from committing misleading ones.

## The measurement rules

- **Compile to exe** — the official script benchmarks AOT-compiled code, and
  JIT numbers differ wildly. Never compare a JIT run against an exe run.
- **Same machine, same session** for before vs after. Numbers from different
  machines (or laptop battery vs powered) are not comparable.
- **Let microbench compare.** The harness is
  [microbench](https://bitanon.dev/microbench/) (a dev dependency): it
  alternates the rows of a table in rounds, reports the low end of the batch
  times, and with `--baseline` tests every cell for a significant change.
  Still run each side at least twice and check the runs agree.
- **Correctness before speed**: `dart test -p vm test/<algo>_test.dart` must
  pass before any number counts. An optimization that changes output is a bug.

## Procedure

### 1. Baseline (pre-change)

Build the baseline in a separate worktree — default `HEAD`, or the ref given
in the arguments. Never `git stash`, `checkout` or `restore` the working tree
for it: the owner edits and stages files while you work.

`dart run microbench <file>` compiles the file to a native executable and
runs it; `--save` keeps every result as JSON lines. Write them to `build/`
(gitignored) or the session scratchpad.

```sh
mkdir -p build
git worktree add ../hashlib-baseline HEAD
(cd ../hashlib-baseline && dart pub get && dart run microbench benchmark/<algo>.dart --save=../hashlib/build/before.jsonl)
git worktree remove --force ../hashlib-baseline
```

### 2. Candidate (post-change), compared against the baseline

```sh
dart run microbench benchmark/<algo>.dart --baseline=build/before.jsonl --save=build/after.jsonl
```

This prints a Before/After/Change/Verdict table. A `regression` verdict is a
change past `--threshold` (default 5%) that is also significant. To compare
the saved runs again without measuring:
`dart run microbench diff build/before.jsonl build/after.jsonl`. For rows of
the full suite, run `benchmark/benchmark.dart` with a filter such as
`--filter='Hash Functions / SHA-256 /'` (a regex over
`title / algorithm / library`).

### 3. Which file

Each `benchmark/<algo>.dart` has a standalone `main()` that measures the three
standard sizes (2 MB, 1 KB, 10 B), with hashlib as the baseline row and
`[best]` and ratios for the other libraries. If no per-algorithm file
exists for the code you changed, check which algorithms flow through the
touched code path (e.g. `BlockHashSink.$process` affects everything) and
benchmark 2–3 representative ones: one 32-bit (sha256), one 64-bit twin
(sha512 or blake2b), one small-input-sensitive (md5 at 10B).

### 4. Report

A table per condition: `condition | before | after | delta%`, from the
hashlib rows of the Verdict table. State machine + `dart --version`. Verdict
rules:

- a change microbench does not call significant, or within ±3%: call it
  noise, not a win.
- regression > 3% on any condition: flag it prominently; an optimization
  that speeds up 2 MB but slows 10 B inputs is a trade-off the maintainer
  decides, not you.
- Also glance at the competitor lines: if hashlib lost a `[best]` marker it
  previously held, say so.

### 5. Prove the output is unchanged

Speed counts only if every digest is byte-identical. Run the algorithm's
vector tests and its `test/compare/` differential test; for a `_32bit` change
also its twin test (`test/*_32bit_test.dart`) and `dart test -p node`. If the
changed path has no known-answer coverage (a block boundary, a partial final
block, a long input), dump digests of varied inputs from the baseline build
(lengths 0, 1, blockLength-1, blockLength, blockLength+1, 1000, random data)
and diff them against the candidate. The expected values come from the
baseline or an external reference, never from the new code. The `optimize`
skill has the full proof checklist.

### 6. Web numbers (only when relevant)

If the change touched a `_32bit` file, the VM benchmark says nothing about
it — the `_32bit` code never runs on the VM. Compile to JS and run on node:

```sh
dart run microbench --target=js --format=text benchmark/<algo>.dart
```

(`--target=wasm` for dart2wasm. `--save` and `--baseline` need a native
runtime, so compare the two printed tables.)

Compare before/after the same way. (Competitor packages may not support
node; ignore their lines if they crash.)

## Hard rules

- **Never commit BENCHMARK.md from this skill.** The committed file is
  regenerated wholesale by `sh scripts/benchmark.sh` or
  `scripts\benchmark.bat` on one of the maintainer's reference machines
  (named in the footer those scripts write), and only when the maintainer
  asks. If your diff
  contains BENCHMARK.md changes, revert them.
- `build/` is gitignored — leave artifacts there, never commit them.
- Report a failed optimization honestly and recommend reverting it; "it
  should be faster in theory" does not survive contact with the median.
