# AGENTS.md

Operating manual for AI coding agents in this repository (applies repo-wide).

`hashlib`: pure-Dart hash functions, checksums, MACs, KDFs, OTPs and RNG/UUID,
published to pub.dev by Sudipto Chandra (`bitanon/hashlib`, branch `main`; the
`v1` branch holds Dart 2.14 backports: never touch it unless asked).
Priorities: **correctness against official test vectors**, then **raw
performance**; both beat elegance.

**The VM is the first priority for speed.** A change that makes the VM (AOT
and JIT) faster is wanted even when node (dart2js) or wasm get slower; web
builds must stay correct (node and wasm tests pass), but their speed comes
second. Only web-only code (a `_32bit` twin, an `_isJS` branch) is tuned for
the web.

Family: `convertlib → hashlib → cipherlib`, linked through pub.dev, never path
deps. Siblings are usually at `../convertlib` and `../cipherlib` (locate them,
don't assume); each has its own AGENTS.md. A convertlib change reaches hashlib
only after it is published and `convertlib: ^X.Y.Z` is bumped here. A path
`dependency_overrides:` is fine for a local experiment, never committed.
`HashDigest` extends convertlib's `ByteCollector`.

## Commands

```sh
dart pub get
dart format .                      # CI: --output=none --set-exit-if-changed .
dart analyze --fatal-infos         # CI fails on ANY info
dart test -p vm                    # iterate; add a file or -N "pattern"
dart test -p node                  # needed for _32bit/_64bit, conditional imports, random/
dart test -P wasm                  # dart2wasm on Chrome; run it on its own
cd test_integration && dart pub get && dart run main.dart   # consumer smoke test
dart run tool/check_integration_api.dart  # test_integration uses every API element
sh scripts/coverage.sh             # then: dart run tool/check_coverage.dart
dart run benchmark/<algo>.dart --quick  # one file on the JIT (microbench)
dart run microbench benchmark/<algo>.dart   # the same, compiled to native
dart run benchmark/benchmark.dart --quick --filter='SHA-256 /'  # suite rows
sh scripts/benchmark.sh            # regenerate BENCHMARK.md + README (see Traps)
```

Plain `dart test` runs vm, node and chrome. Every `scripts/*.sh` has a `.bat`
twin; change both. First coverage run: `sh scripts/globals.sh`. pana runs only
in CI, on pushes and pull requests to main, not in the release run.

**Skills** (`.claude/skills/<name>/SKILL.md`; other agents: read the file
before the task):

| Skill           | Use when                                                                              |
| --------------- | ------------------------------------------------------------------------------------- |
| `preflight` (shared: [`bitanon-dart:preflight`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/preflight/SKILL.md)) | before any commit or "is this ready?": every CI gate, the 32-bit twin check, coverage |
| `bug-fix` (shared: [`bitanon-dart:bug-fix`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/bug-fix/SKILL.md)) | any bug, wrong output or crash: repro, regression test that fails before, root cause, siblings |
| `testing` (shared: [`bitanon-dart:testing`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/testing/SKILL.md)) | writing or fixing tests, every platform, closing coverage; a new algorithm, a large refactor, an audit or "is this correct?" |
| `security-audit` (shared: [`bitanon-dart:security-audit`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/security-audit/SKILL.md)) | a security review or audit, "is this safe?", or new API that handles keys, nonces, secrets or untrusted input |
| `new-algorithm` | adding a hash, checksum, MAC or KDF: every touch point                                |
| `optimize` (shared: [`bitanon-dart:optimize`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/optimize/SKILL.md)) | before optimizing a hot path; record new measurements in it |
| `benchmark` (shared: [`bitanon-dart:benchmark`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/benchmark/SKILL.md)) | any speed-motivated change: before/after numbers + identical output; adding a benchmark |
| `release` (shared: [`bitanon-dart:release`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/release/SKILL.md)) | version, CHANGELOG, tag, publish, then the cipherlib bump                             |
| `commit-and-changelog` (shared: [`bitanon-dart:commit-and-changelog`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/commit-and-changelog/SKILL.md)) | a change is done: split it into commits, CHANGELOG entry under `# _next_`, propose the titles |
| `integration` (shared: [`bitanon-dart:integration`](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/integration/SKILL.md)) | any public API change: call it from `test_integration/`, check API coverage           |

Shared skills live in [bitanon/agent-skills](https://github.com/bitanon/agent-skills).
Claude Code loads them as the `bitanon-dart` plugin (enabled in
`.claude/settings.json`; once per clone run
`claude plugin install bitanon-dart@bitanon --scope project`). Other agents
read `plugins/dart/skills/<name>/SKILL.md` there, or in a sibling checkout at
`../agent-skills`. Each shared skill reads this repository's notes in
`.claude/<skill>-notes.md`, such as `.claude/optimize-notes.md`.

## Layout

- `lib/src/<algo>.dart`: public wrapper: private `const` class, `const`
  singleton, `<algo>sum()`; exported from `lib/src/hashlib.dart`.
- `lib/src/algorithms/<family>/`: the sink (`$update`/`$finalize`), with
  `_64bit`/`_32bit` twins plus a dispatcher where words are 64-bit.
- `lib/src/core/`: `HashBase`, `BlockHashBase`/`BlockHashSink`, `MACHash*`,
  `KeyDerivatorBase`, `HashDigest`, `Uint64`.
- `lib/src/random/`: RNG + UUID, split per platform. `lib/codecs.dart`
  re-exports convertlib.
- `test/`: `<algo>_test.dart` (vectors), `compare/` (vs crypto/pointycastle/
  hash, `vm-only`), `platform/` (the `_32bit` twins), `core/`, `fixtures/`
  (long vector tables); the layout is in `.claude/testing-notes.md`.
  `test_integration/` (a separate
  consumer app that runs every public feature and realistic scenarios, one
  `src/` file per README area; it checks that calls work and agree, not
  vectors, and throws at the end on any failure; a new public symbol gets a
  call there), `benchmark/`, `tool/`.
- Generated, never edit: `doc/`, `coverage/`, `build/`, `.dart_tool/`,
  `BENCHMARK.md` (tracked, but only regenerated by script).

## Docs and screenshots

- `guides/`: user and contributor guides, beginner to advanced, indexed
  by `guides/README.md`; bitanon.dev builds a page from each. `doc/` is
  only dartdoc output. Every guide ends with an "[All guides](README.md) ·
  Next: ..." line in the index's order. A guide's code is run before it is
  written down, and its outputs are the ones printed.
- `dartdoc_options.yaml` makes eight guides the pages of the API's
  categories (Hash functions, Password hashing, Message authentication,
  Key derivation, One-time passwords, Random and UUID, Checksums and fast
  hashes, Building blocks). Every public top-level element ends its doc
  comment with a `{@category ...}` line: give a new one the category of
  its file's neighbors, and update the guide when it changes what the
  guide says.
- `screenshots/`: the images pub.dev shows (`screenshots:` in
  `pubspec.yaml`), captured from real output with a transparent page, for
  light and dark themes: `showcase.png`, the output of
  `example/showcase_example.dart` that the README shows too, and
  `benchmark.png`, an excerpt of BENCHMARK.md's Hash Functions table.
  Capture them again when that output or BENCHMARK.md changes. pana checks
  them with the WebP tools, which its CI job installs.
- `brand/`: the logo, its small and light-page versions, and `social.png`,
  the preview picture of links to the repository (uploaded by hand in the
  repository settings). `brand/README.md` says which file is for what. The
  README shows `brand/icon.png` by its full URL, since pub.dev needs one,
  and it is the first of the pubspec's `screenshots:`, the thumbnail pub.dev
  shows.

## Hard rules

If a task requires breaking one, the task is wrong: stop and say so.

1. **SDK floor 3.0.** Dart 3.0 features (records, patterns, `switch`
   expressions, class modifiers) are allowed; nothing newer: no extension
   types (3.3), digit separators (3.6), wildcard `_` variables (3.7) or
   null-aware elements (3.8). Keep records and closures out of hot loops.
   Never raise the SDK constraint to make an error go away.
2. **The web is first-class.** JS has no 64-bit ints: 64-bit arithmetic ships
   a `_32bit` twin chosen by a dispatcher copied from
   `algorithms/blake2/blake2b.dart` (`if (dart.library.js_interop)`, true on
   dart2js and dart2wasm, so wasm runs the `_32bit` twin too). Change both twins
   together; the twins' vector tests are `vm-only`, so prove the `_32bit` side
   with `test/platform/` (preflight's twins gate). In `_32bit` code use the `Uint64` register class
   (`lib/src/core/uint64.dart`), allocated once. Never import `dart:io` in
   shared code: `export 'stub.dart' if (dart.library.io) 'io.dart';`.
3. **Zero runtime dependencies except `convertlib`.**
4. **Everything exported is frozen API**, including `$`-members (`$process`,
   `$update`, `$finalize`). Changes go through `@Deprecated` + replacement +
   breaking-change CHANGELOG entry + maintainer approval.
5. **Class modifiers.** A public class nothing subclasses is `final`
   (modifiers are per file, so a class extended from another file stays
   open); the bases in `lib/src/core/`, `HOTP` and `HashDigest` stay open. A
   class used with `with` is a `mixin class` (`MACHashBase`).
6. **Wrapper classes stay `const`-constructible**: final fields only, `name` is
   a `final String` field, configuration goes into constructor parameters.
7. **Never publish.** Never run `dart pub publish` (CI publishes). Pushing a
   `v*` tag releases irreversibly: only via the `release` skill, with the
   maintainer's go-ahead in the current message.
8. **Never `git commit` or `git push` unless the maintainer's current message
   asks for it.** Earlier approvals don't carry over; otherwise leave the work
   in the tree and propose a commit title.

## Conventions

- **Header** on every `lib/` and `test/` Dart file:
  `// Copyright (c) <year>, Sudipto Chandra` /
  `// All rights reserved. Check LICENSE file for details.`
  Keep existing years; new files use the current year.
- **Naming:** snake_case files; sinks `<Algo>Hash`/`<Algo>Sink`; presets
  `<algo><size>` (`blake2b256`, `shake128_256`, `sha512t224`); dots become `d`
  (`SHA3d256`).
- **API shape:** crypto hash → `const` instance + `<name>sum(String,
  [Charset encoding = Charset.utf8, bool uppercase = false])`, where
  `Charset` is convertlib's (`Codecs.utf8` and the other character
  encodings), never dart:convert's `Encoding` and never nullable. A body
  encodes with `encoding.encode(input)`, with no `toUtf8` shortcut: from
  convertlib 4.4.1 it costs what `toUtf8` costs on the VM and on node.
  Non-crypto → also `<name>code()` returning `int`, plus a
  not-cryptographically-secure WARNING (copy `md5.dart`); parameterized →
  const builder with `.of(...)` (`shake128.dart`); MAC → extension getter
  (`sha256.hmac.by(key)`); KDF → extensions (`pbkdf2.dart`).
- **Hot paths** (the `optimize` skill has the measured details): state in
  `Uint32List`/`Uint64List`; reuse `BlockHashSink`'s `sbuffer`/`bdata` views;
  hoist state into `int` locals in `$update` and write back once; allocate
  buffers once in the constructor and reuse them in `reset()`, never per block;
  `@pragma('vm:prefer-inline')` on small helpers. Endianness follows
  the spec, not the neighboring file.
- **Errors:** `ArgumentError` (bad lengths/values), `StateError` (use after
  close), `UnsupportedError` (platform gaps); never throw strings.
- **Lints:** no new `// ignore:`. Sanctioned only:
  `constant_identifier_names` (`hmac_sha256`), and `deprecated_member_use`
  in `lib/src/random/generator_js_legacy.dart` (Dart 3.0's Node RNG needs
  `dart:js`; drop that fallback when the floor reaches 3.1). Put `@Tags` on
  a `library;` directive. `public_member_api_docs` is on: every public
  member, sink fields and `$`-members included, needs dartdoc.
  `strict_top_level_inference` stays off until the floor is 3.7.
- **Tests:** one `test/<algo>_test.dart` with a `final tests = {input: hex}`
  map, then groups for vectors, streams and argument validation, written
  and run as the `testing` skill describes (references and where each test
  lives: `.claude/testing-notes.md`). Tags: `vm-only`
  (dart:io, fixtures, heavy fuzz), `node-only`; million-'a' vectors are
  `skip: true`. Duplicate test names fail; per-test timeout is 1m.
- **Commits and CHANGELOG.md:** through the `commit-and-changelog` skill,
  which sets the shape; repository specifics in
  `.claude/commit-and-changelog-notes.md`. Unreleased
  changes go under `# _next_`; never edit a released section. The top
  section becomes the release notes. **PRs:** no bot footer.
- **README:** new algorithms get a row in the `## 🧬 Supported algorithms`
  tables (`Algorithm | Available methods | Source`). `example/hashlib_example.dart`
  mirrors the README usage section; keep them in sync.

## Traps

- **Generated output:** never edit `doc/`, `coverage/`, `build/`.
  `BENCHMARK.md` is regenerated wholesale only on the maintainer's reference
  machines (its last line, `> Measured on ...`, names the one that made
  it), by `scripts/benchmark.sh`/`.bat`, which also re-embed it in README between `<!-- file: BENCHMARK.md -->` and
  `<!-- end BENCHMARK.md -->`. Never commit numbers from another machine.
- **No `print` or logging in `lib/`.** MAC/digest equality uses
  `verify()`/`isEqual`, never early-exit loops.
- **CI workflows** change only when the task is about CI, never bundled with
  code.

## Definition of done

- **Every change:** the `preflight` skill is all green; no new `// ignore:`,
  runtime dependency or SDK change; headers on new files; no unrequested change
  to `BENCHMARK.md`, `.github/workflows/` or the `pubspec.yaml` version.
- **Bug fix:** every step of the `bug-fix` skill (notes in
  `.claude/bug-fix-notes.md`).
- **New algorithm:** every step of the `new-algorithm` skill.
- **Performance:** before/after numbers from the same machine (`benchmark`
  skill), byte-identical output, BENCHMARK.md untouched; no measured gain →
  revert.
- **Docs:** samples run (`dart run example/<file>.dart`), README tables,
  examples and dartdoc agree.

## Escalation

**Proceed without asking:** internal refactors that keep every exported
signature, tests and vectors, doc fixes, measured perf work.

**Ask first:** any change to an exported name, signature or behavior; any
dependency or SDK constraint change; version bumps and release steps; edits to
`.github/workflows/`, `.pubignore`, `analysis_options.yaml`, `dart_test.yaml`;
committing a regenerated `BENCHMARK.md`; anything on `v1`; a vector that seems
wrong (show the source and the conflict).

**Never**, unless the maintainer explicitly and unambiguously asks:
`dart pub publish`, pushing a `v*` tag, force-push, deleting tests, weakening
lints, committing `dependency_overrides`.

**When something fails and you don't know why:** reproduce it minimally,
report the command and output with your best hypothesis; never retry until
green, skip-tag, or widen a tolerance.
