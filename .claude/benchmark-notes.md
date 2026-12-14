# Benchmark: notes for hashlib

Read with the shared `benchmark` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/benchmark/SKILL.md>,
or `../agent-skills/plugins/dart/skills/benchmark/SKILL.md`). These notes win
where the two disagree.

## Adding a benchmark

- **Models:** `benchmark/sha256.dart` (a hash with three competitors),
  `benchmark/hmac_sha256.dart` (a MAC), `benchmark/argon2.dart` (a KDF per
  security level).
- **Peers:** `crypto`, `pointycastle`, `hash`. BLAKE-2s and the xxHash rows
  have only the hashlib column.
- **Classes:** `HashlibBenchmark`, `CryptoBenchmark`, `HashBenchmark`,
  `PointyCastleBenchmark` (each file is imported with a prefix, so the names
  repeat across files). `super` names: `'hashlib'`, `'crypto'`, `'hash'`,
  `'PointyCastle'`.
- **Input:** `Uint8List.fromList(List.filled(size, 0x3f))`. Keys, passwords
  and salts are `Uint8List` too, shared by every class in the file. Only
  package:bcrypt's password and package:otp's base32 secret take a
  `String`.
- **`run()`:** a one-shot `hashlib.<algo>.convert(input).bytes`. For
  PointyCastle, construct the digest inside `run()`, as its users do. A
  checksum (CRC, Adler-32) returns its `int` with `codeBytes(input)`, as
  `archive` does, and XXH3 too, as package:xxh3 does; a `String` input made both rows read `codeUnits`, which
  hid each library's speed.
- **Sizes:** `messageSizes` (2 MiB, 1 KiB, 10 B).

### Not throughput

- **KDFs** (Argon2, scrypt, bcrypt, PBKDF2) take a `*Security` preset
  instead of a size and pass none to `super`. Their `main` calls
  `measureTable` with a column per preset (`(s) => s.name`) and
  `metric: Metric.runtime`, and wraps every other library in
  `unless(s == XSecurity.strong, '<name>', () => ...)`: one derivation at
  `strong` takes seconds and gigabytes.
- **One value per run** (HOTP, TOTP, UUID) pass no size and use
  `metric: Metric.rate` with a single `'Per second'` column. Skip
  `--verify` for them.

### Registration

- **Hash, MAC or checksum:** a suite in `hashFunctions`, next to its family
  (MD, SHA-1, SHA-2, SHA-3, RIPEMD, BLAKE2, Poly1305, xxHash, SM3).
- **KDF:** a suite in `keyDerivators`. Its columns are the `kdfLevels`
  records (`little`, `moderate`, `good`, `strong`); add the algorithm's
  preset as a field of the `KdfLevel` record type and of each level. Wrap
  competitors in `unless(l.name == 'strong', ...)`.
- **One value per run:** a suite in `generators`.

## Measuring a change

- **Files:** one `benchmark/<algo>.dart` per algorithm, measuring the
  standard sizes 2 MiB, 1 KiB and 10 B. Suite filter example:
  `--filter='Hash Functions / SHA-256 /'`.
- **Shared code:** a change to `BlockHashSink.$process` or another base
  class affects everything. Benchmark one 32-bit hash (sha256), one 64-bit
  hash with a twin (sha512 or blake2b) and one sensitive to small inputs
  (md5 at 10 B).
- **Web-only code:** `_32bit` files and `_isJS` branches never run on the
  VM. For a change there, measure on node (`--target=js`) as the shared
  skill describes.
- **Proof:** the algorithm's vector tests and its `test/compare/`
  differential test; for a `_32bit` change also its twin test
  (`test/platform/`) and `dart test -p node`. A baseline dump
  covers lengths 0, 1, blockLength−1, blockLength, blockLength+1, 1000 and
  random data.

## Regenerating BENCHMARK.md

`sh scripts/benchmark.sh` (`scripts\benchmark.bat` on Windows) writes it
from `benchmark/benchmark.dart` and saves the run to `build/benchmark.jsonl`;
then `dart run tool/sync_benchmark_readme.dart` re-embeds it in README
between `<!-- file: BENCHMARK.md -->` and `<!-- end BENCHMARK.md -->`.

Use a fresh saved run after upgrading from microbench 0.9. The payload labels
now use IEC units (`2 MiB message`, `1 KiB message`), and comparisons match
columns by label.
