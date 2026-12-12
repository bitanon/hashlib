# Testing: notes for hashlib

Read with the shared `testing` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/testing/SKILL.md>,
or `../agent-skills/plugins/dart/skills/testing/SKILL.md`). These notes add only
what it cannot know, and win where the two disagree.

## Layout

The skill's layout, with these folders:

```text
test/
  <algo>_test.dart     one per algorithm: a `final tests = {input: hex}`
                       map, then known answers, paths agree, rejection
  <feature>_test.dart  random, uuid, streaming, hotp, totp, bcrypt, ...
  core/                the bases in lib/src/core/
  compare/             each algorithm against crypto, pointycastle, hash
                       and the other dev dependencies, over lengths 0-99
  platform/            the `_32bit` twins against `_64bit` on the VM, and
                       xxh_web_test.dart, which runs on every platform
  fixtures/            long vector tables, <algo>_vectors.dart
  utils.dart           inputTypes, expectInputTypesAgree
```

- **Presets:** a file that covers several presets keeps the preset in the
  test name (`'blake2b512: with empty string'`).

## Specifics

- **References:** RFC, FIPS and NIST CAVP vectors; the dev dependencies
  `crypto`, `hash`, `pointycastle`, `cryptography`, `argon2`, `bcrypt`,
  `sha3`, `xxh3`, `otp`, `uuid` and `archive`.
- **Twins:** the `_32bit` twin is what dart2js and dart2wasm run. Its vector
  tests are `vm-only`, so the twin tests are its only proof on the web.
