# Preflight: notes for hashlib

Read with the shared `preflight` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/preflight/SKILL.md>,
or `../agent-skills/plugins/dart/skills/preflight/SKILL.md`). These notes win
where the two disagree.

## Commands

| Gate | Command | When |
|---|---|---|
| integration | `cd test_integration && dart pub get && dart run main.dart`, then `dart run tool/check_integration_api.dart` | always |
| twins | 32-bit equivalence check (below) | a `_32bit`/`_64bit` file or dispatcher changed |
| API docs | `dart doc --output build/doc`: 0 warnings, and the 8 category pages in `build/doc/topics/` | a doc comment, `{@category}` line, guide or `dartdoc_options.yaml` changed |

`test/core/`, `test/compare/` and `test/platform/` exercise shared code
paths; that is why the full suites run. Plain `dart test` runs vm, node and
chrome (`dart_test.yaml`).

## Twins gate

Many 64-bit vector tests are tagged `vm-only`, so a green node run can be
green-by-skip. When a `_32bit` file or a dispatcher changed:

- run its twin test on the VM, which compares `_32bit` against `_64bit`
  directly (`ls test/platform/`), and `test/platform/xxh_web_test.dart`
  for xxHash;
- if there is no twin test for that algorithm, write a throwaway script in the
  scratchpad that hashes inputs of lengths 0, 1, blockLength−1, blockLength,
  blockLength+1 and 1000 (plus random data), run it with `dart run` and with
  `dart compile js` + `node`, and diff the two outputs.
