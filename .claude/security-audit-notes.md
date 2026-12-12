# Security audit: notes for hashlib

Read with the shared `security-audit` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/security-audit/SKILL.md>,
or `../agent-skills/plugins/dart/skills/security-audit/SKILL.md`). These notes
add only what it cannot know, and win where the two disagree.

## Attacker model

Callers hash secrets: passwords, keys, OTP secrets. The attacker may
supply an encoded password hash to verify when the caller's store is not
its own, sees comparison timing and error text, and gains when a caller
takes a fast generator or a weak preset for a secure one. It may also
read the process memory after a call returns (a crash dump, swap, a
memory-disclosure bug): code that handles a secret zeroes its working
memory and its copies of the secret before it returns, with `wipe` from
`lib/src/core/wipe.dart`. Plain hashes do not wipe. Scope: SECURITY.md.

## Surfaces

- Password hashes and KDFs (Argon2, bcrypt, scrypt, PBKDF2): their
  presets, encoded-hash parsing and verify.
- HMAC, HKDF, HOTP and TOTP; Poly1305 and its key.
- `HashDigest` comparison and `isEqual`.
- Random: `randomBytes`, `randomString` and every `RNG` value.
- The `_32bit` twins that run on the web.

## Accepted risks

- Non-cryptographic hashes and fast generators exist; their docs say they
  are not secure.
- Work-factor caps on verify (`maxMemoryKB`, `maxIterations`,
  `maxParallelism`) are optional, `null` by default; the docs say to pass
  them for a hash you did not make.
- Wiping is best effort: a secret passed as a `String`, copies the
  garbage collector makes while a call runs, and pages swapped out during
  a call stay readable. A wipe costs Argon2 one pass over its memory.
- The scrypt and PBKDF2 defaults stay through 4.x, since their output
  carries no parameters. Changes wait for the 5.0.0 batch.

## Traps

- Review an algorithm and its `_32bit` twin together
  (`.claude/testing-notes.md`).
- A codec flaw belongs to convertlib; review it there.
