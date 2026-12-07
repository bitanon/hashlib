# Testing: notes for hashlib

Read with the shared `testing` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/testing/SKILL.md>,
or `../agent-skills/skills/testing/SKILL.md`). These notes add only what it
cannot know, and win where the two disagree.

- **References:** RFC, FIPS and NIST CAVP vectors; the dev dependencies
  `crypto`, `hash`, `pointycastle`, `cryptography`, `argon2`, `bcrypt`,
  `sha3`, `xxh3`, `otp`, `uuid` and `archive`.
- **Where tests live:** vectors in `test/<algo>_test.dart` (a
  `final tests = {input: hex}` map), differential tests in `test/compare/`
  over lengths 0-99, the `_32bit` twins in `test/*_32bit_test.dart` and
  `test/xxh_web_test.dart`.
- **Twins:** the `_32bit` twin is what dart2js and dart2wasm run. Its vector
  tests are `vm-only`, so the twin tests are its only proof on the web.
