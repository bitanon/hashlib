---
name: integration
description: Maintain hashlib's test_integration/ consumer app, which runs every public feature the way an application does. Use when adding or changing any public API (an algorithm, option, class, member or function), when the integration gate fails, or for "integration test".
---

# Integration test: hashlib as a real app uses it

`test_integration/` is a separate Dart package that depends on hashlib by
path, like a user's project. It answers one question: **does every public
feature resolve, compile and work in a real Dart application?**

It is not a correctness suite. Vectors, edge cases and fuzzing belong in
`test/`. Here a check passes when a call runs without throwing and its result
has the right shape (digest length, `verify` → true, code length), or when two
public paths that must agree do (`sha256sum(x)` == `sha256.string(x).hex()`,
chunked sink == one-shot, stream == bytes, `fileSync` == `file`).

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

## Adding to it

When the public API grows, in the same change:

1. Call the new symbol from the section of its README area. A new hash:
   `hashApi(algo, digestBytes, sum: <name>sum)` in its family file, and add an
   instance to `registry.dart` so the streams section covers it. A new MAC:
   add it to the `instances` map in `macs.dart`. A new KDF: `kdfApi(...)` in
   `kdfs.dart`, plus its security presets.
2. Exercise every option (seed, key, salt, output size, preset, encoding) at
   least once, and each constructor, factory and field.
3. If applications use it in a way the sections don't show, add or extend a
   flow in `scenarios.dart` (keep it realistic: what would a backend or app
   actually do with it?).
4. No published vectors. Assert shape and agreement only; print the rest with
   `run`.
5. Keep it cheap: the whole run takes a few seconds. Use the `test`/`little`
   security presets; only read the fields of the heavy ones.

## Verify

```sh
cd test_integration && dart pub get && dart run main.dart   # must end "All checks passed."
cd .. && dart run tool/check_integration_api.dart           # must name every API element
dart analyze --fatal-infos                                  # covers test_integration/ too
```

`tool/check_integration_api.dart` builds the dartdoc index and lists every
public element `test_integration/` never names. Fix a gap by calling the
symbol, not by adding it to the tool's `_allowed` set; that set is only for
members a consumer never writes (with a comment saying why).

CI runs `main.dart` on the stable SDK and on the 3.0 floor. Before calling
it done after using a newer language or SDK API in the app, check it on 3.0
too (download the SDK zip from `storage.googleapis.com/dart-archive` into the
scratchpad).

## Traps

- `List == List` is identity in Dart: compare `.join()` or use `isEqual`.
- A `Uint8List` stream is not a `Stream<List<int>>`: write
  `Stream<List<int>>.fromIterable(...)` before `.transform(algo)`.
- `argon2Verify` cannot check a hash made with a secret `key` (the key is not
  in the PHC string); an empty `randomString` set throws `StateError`.
- `TOTP.stream` starts a timer on listen; always end with `.first` (with a
  timeout) or cancel the subscription, or the app never exits.
- Files go in `Directory.systemTemp.createTempSync`, deleted in `finally`.
