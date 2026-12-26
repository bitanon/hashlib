# Optimize: notes for hashlib

Read with the shared `optimize` skill, whose sections these notes refer to
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/optimize/SKILL.md>,
or `../agent-skills/plugins/dart/skills/optimize/SKILL.md`). These notes win
where the two disagree.

- **Measure** with the `benchmark` skill: `benchmark/<algo>.dart` at 2 MB,
  1 KB and 10 B; one suite group quickly with
  `dart run benchmark/benchmark.dart --quick --filter=SHA-256`.
- **Twins:** a `_64bit` file runs on the VM only; its `_32bit` twin runs on
  dart2js **and** dart2wasm (the dispatchers pick it on
  `dart.library.js_interop`). Shared files run everywhere. A twin test runs
  `_32bit` against `_64bit` on the VM (`test/platform/`): `sha512_32bit_test.dart`,
  `keccak_32bit_test.dart`, `xxh_32bit_test.dart`,
  `poly1305_32bit_test.dart`, `crc64_32bit_test.dart`. Run vectors on every
  platform as `test/platform/xxh_web_test.dart` does.
- **Sinks:** `BlockHashSink` keeps reusable `sbuffer` and `qbuffer` views,
  aligned for word reads; never read `bdata` in `$update`. Shared files guard
  the `setRange` input copy with `!_isJS &&` (it loses on dart2js).
- **Bounds proofs:** `BlockHashSink.pos` and `messageLength` are public
  fields, and every sink's `$update` and `$process` are public, so a
  function under `vm:unsafe:no-bounds-checks` checks what it takes from them
  once per call: the `offset` of the SHA, Whirlpool and Streebog `$update`,
  XXH3's stripe count, the `$process` range of CRC and Adler-32. The
  `_32bit` twin gets the same check, so every platform throws the same
  error, and its `test/platform/` file tests that.
- **Node:** `benchmark/xxh3.dart` compares with `package:xxh3`, which does
  not compile to JS; XXH3-128 runs the same 32-bit code without it.
- **Web multiply:** copy `_mul32`/`_mulLow32` from `lib/src/core/uint64.dart`
  (`_mul32` leaves the high half in a top-level `_mulHigh` instead of
  allocating a pair), and use the `Uint64` register class for 64-bit state.
- **KDFs are bound by their hash:** PBKDF2-HMAC-SHA256 does 2 compressions
  per iteration, so its floor is set by SHA-256. Restoring the saved HMAC
  states (`ChainingStateSink`) instead of rehashing the padded keys took
  100k iterations from 286 to 157 ms. Benchmark KDFs at the `*Security`
  presets.
- **Count the hash blocks of a short derivation:** HKDF-SHA256 took 10 for
  a 32-byte key where 8 are needed. A reset of an HMAC sink that took no
  input now saves the state it has and hashes only the outer key, and
  `HKDF()` reads the hash length from an unkeyed sink (convert 4.8 to
  4.0 µs, expand 2.85 to 2.05).
- **SHA-1 and SHA-2 input on the VM bypasses `$update`:** `block[j]` there
  turns into a call once a program hashes a view with that hash or makes
  a `HashlibRandom` (SHA-1 and SHA-256 1.3-1.6x slower, SHA-512 up to 2x).
  The suite's plain SHA rows do not show it; its HMAC, HKDF and PBKDF2
  rows do (PBKDF2 1.2x). `_read` takes whole blocks in place through
  `asByteData`, as little-endian `getUint64` with a mask-and-shift swap
  (big-endian `getUint32`/`getUint64` lost 3-6%), and the rest through the
  sink's own `buffer`. MD4, MD5, SM3 and RIPEMD copy into `buffer` and
  read `sbuffer`, so a view costs them nothing (measured).
- **Proof:** each algorithm's vector tests, its `test/compare/` differential
  test, and the twin test for a `_32bit` change; coverage with
  `sh scripts/coverage.sh` then `dart run tool/check_coverage.dart`.
