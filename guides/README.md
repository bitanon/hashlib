# hashlib guides

New to hashing? Read the first three guides in order. After that, pick the
how-to for the task in front of you, and the advanced guides when you keep
secrets in memory, tune for speed or build on hashlib. The contributor guides
are for working on hashlib itself, and the vocabulary explains the words
every guide uses.

| Section     | Guide                                                     | What you will learn                                                                 |
| ----------- | --------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Get started | [Getting started](getting-started.md)                     | Install, hash text and bytes, read a digest, and compare digests safely.            |
| Get started | [Choosing an algorithm](choosing-an-algorithm.md)         | Which tool fits a fingerprint, a password, a signed message, a key or a checksum.   |
| Get started | [Hashing data](hashing.md)                                | Text encodings, sinks, streams and files, digest formats and variable lengths.      |
| How-to      | [Storing passwords](passwords.md)                         | Argon2, scrypt, bcrypt and PBKDF2, encoded strings, presets and untrusted hashes.   |
| How-to      | [Message authentication](macs.md)                         | HMAC, BLAKE2 and BLAKE3 keyed hashes and Poly1305: sign, verify and dispose.        |
| How-to      | [Deriving keys](key-derivation.md)                        | HKDF, BLAKE3 key derivation and extendable output, and when to use PBKDF2.          |
| How-to      | [One-time passwords](one-time-passwords.md)               | HOTP and TOTP codes, verify windows, replay, and `otpauth://` URIs.                 |
| How-to      | [Random values and UUIDs](random-and-uuid.md)             | Secure random bytes and strings, seeded generators, and every UUID version.         |
| How-to      | [Checksums and fast hashes](checksums-and-fast-hashes.md) | CRC presets, Adler-32, xxHash and rapidhash, and what they cannot protect.          |
| Advanced    | [Secrets in memory](secrets-and-memory.md)                | What hashlib wipes, `dispose()`, and what no Dart code can wipe.                    |
| Advanced    | [Performance and platforms](performance-and-platforms.md) | What a call costs, the web's 32-bit code, and how to measure your own case.         |
| Advanced    | [Building on hashlib](building-on-hashlib.md)             | Code that takes any hash, MAC or KDF, and a hash of your own on `HashBase`.         |
| Contributor | [Architecture](architecture.md)                           | The bases, sinks and 32-bit twins, and how a call reaches an algorithm.             |
| Contributor | [Contributing](contributing.md)                           | Set up, the checks every change passes, and adding an algorithm end to end.         |
| Contributor | [Testing](testing.md)                                     | Where tests live, outside references, the twin tests, and every platform.           |
| Contributor | [Benchmarking](benchmarking.md)                           | Measure a change, add a benchmark, and how `BENCHMARK.md` is made.                  |
| Reference   | [Vocabulary](vocabulary.md)                               | The words the guides and the API use, from block to XOF.                            |

The [README](../README.md) lists every algorithm, and the
[API reference](https://pub.dev/documentation/hashlib/latest/) documents
every symbol, grouped in the same topics as these guides.
