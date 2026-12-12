# Integration: notes for hashlib

Read with the shared `integration` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/integration/SKILL.md>,
or `../agent-skills/plugins/dart/skills/integration/SKILL.md`). These notes win
where the two disagree.

Shape checks here: digest length, `verify` → true, code length. Agreement
checks: `sha256sum(x)` == `sha256.string(x).hex()`, chunked sink ==
one-shot, stream == bytes, `fileSync` == `file`.

## Layout

```
main.dart                 runs the sections in README order, throws on failure
src/harness.dart          inputs (text, key, salt, data) and helpers:
                          run / runAsync (record a throw), check, checkThrows
src/hashes/hash_api.dart  hashApi(algo, bytes, sum:): every HashBase entry point
src/hashes/registry.dart  allAlgorithms: one instance of every hash/MAC
src/hashes/<family>.dart  md_sha, sha3, blake, others, fast, checksums
src/<area>.dart           macs, kdfs, otp, digest, streams (+ files),
                          random (+ uuid), codecs (re-export smoke)
src/scenarios.dart        end-to-end flows: passwords, webhooks, uploads,
                          content addressing, 2FA, API keys, HKDF, IDs, isolates
src/extending.dart        a user-defined algorithm on the open base classes
```

A green run ends with "All checks passed."; a failed one throws, listing
the failed checks.

## Where new API goes

- **A new hash:** `hashApi(algo, digestBytes, sum: <name>sum)` in its family
  file, and an instance in `registry.dart` so the streams section covers
  it.
- **A new MAC:** the `instances` map in `macs.dart`.
- **A new KDF:** `kdfApi(...)` in `kdfs.dart`, plus its security presets.
  Run the `test`/`little` presets; only read the fields of the heavy ones.
- The whole run takes a few seconds.

## Traps

- Compare lists with `.join()` or `isEqual`.
- `argon2Verify` cannot check a hash made with a secret `key` (the key is
  not in the PHC string).
- An empty `randomString` set throws `StateError`.
- `TOTP.stream` starts a timer on listen; always end with `.first` (with a
  timeout) or cancel the subscription.
