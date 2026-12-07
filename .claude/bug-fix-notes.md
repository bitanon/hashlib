# Bug fix: notes for hashlib

Read with the shared `bug-fix` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/bug-fix/SKILL.md>,
or `../agent-skills/skills/bug-fix/SKILL.md`). These notes add only what it
cannot know, and win where the two disagree.

- **Regression tests** go in `test/<algo>_test.dart`; a wrong hash gets a
  cited vector (RFC, FIPS, NIST CAVP or the reference repository), or one
  from an independent implementation with its exact command in a comment.
- **The siblings include the `_32bit` twin,** which dart2js and dart2wasm
  run. Its vector tests are `vm-only`: prove it with
  `test/*_32bit_test.dart` or `test/xxh_web_test.dart`.
- **Upstream:** a bug in a codec belongs to convertlib.
