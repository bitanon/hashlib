<h1 align="center">hashlib</h1>

<p align="center">
  <b>Fast, pure-Dart hash functions, MACs, KDFs, and secure random.</b>
</p>

<p align="center">
  MD2/4/5 &middot; SHA-1 &middot; SHA-2 &middot; SHA-3 &middot; SHAKE &middot; Keccak &middot; BLAKE2 &middot; BLAKE3 &middot; xxHash &middot; Rapidhash &middot; Whirlpool &middot; RIPEMD &middot; SM3 &middot; Streebog &middot; HMAC &middot; Poly1305 &middot; Argon2 &middot; scrypt &middot; bcrypt &middot; PBKDF2 &middot; HKDF &middot; HOTP / TOTP &middot; CRC &middot; Adler-32 &middot; Secure random &middot; UUID
</p>

<p align="center">
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/pub/v/hashlib?label=pub" alt="package version"></a>
  <a href="https://dart.dev/guides/whats-new"><img src="https://img.shields.io/badge/dart-%3E%3D%203.0.0-0175C2?logo=dart&amp;logoColor=white" alt="dart support"></a>
  <a href="https://pub.dev/packages/hashlib/score"><img src="https://img.shields.io/pub/likes/hashlib?logo=dart" alt="likes"></a>
  <a href="https://pub.dev/packages/hashlib/score"><img src="https://img.shields.io/pub/points/hashlib?logo=dart&amp;color=teal" alt="pub points"></a>
  <a href="https://codecov.io/gh/bitanon/hashlib"><img src="https://codecov.io/gh/bitanon/hashlib/branch/main/graph/badge.svg?token=PYVMZWSQNU" alt="codecov"></a>
  <a href="https://github.com/bitanon/hashlib/actions/workflows/test.yml"><img src="https://github.com/bitanon/hashlib/actions/workflows/test.yml/badge.svg?branch=main" alt="Test"></a>
</p>

<p align="center">
  Docs, guides, benchmarks and API reference: <a href="https://bitanon.dev/hashlib/"><b>bitanon.dev/hashlib</b></a>
</p>

A pure-Dart library of hash functions and the tools built on them: checksums,
MACs, password hashing and key derivation, one-time passwords, and secure
random. Its only dependency is `convertlib`.

`hashlib` is the middle layer of a three-package family:

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/badge/convertlib-informational?style=for-the-badge&amp;logo=dart" alt="convertlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/badge/hashlib-success?style=for-the-badge&amp;logo=dart" alt="hashlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/cipherlib"><img src="https://img.shields.io/badge/cipherlib-blue?style=for-the-badge&amp;logo=dart" alt="cipherlib"></a>
</p>

`convertlib` handles encodings such as hex and Base64, and `cipherlib` handles
encryption. Everything in `hashlib` is a hash or is built on one. HMAC is a
keyed hash, Argon2, scrypt, bcrypt and PBKDF2 are password hashes, and HKDF,
HOTP and TOTP are built on HMAC.

## ✨ Highlights

|     | Feature                          | What you get                                                                                                                                                                 |
| :-: | -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🔋  | **Batteries included**           | Fourteen hash families, CRC and Adler-32 checksums, MACs, password hashing (Argon2, scrypt, bcrypt, PBKDF2), HKDF, HOTP/TOTP, secure random and UUIDs.                       |
| 🧪  | **Tested against the standards** | Checked against official test vectors, and most algorithms byte for byte against other Dart packages, on the VM, Node.js and WASM. See [testing](#-testing-and-reliability). |
| ⚡  | **Fast**                         | Faster than `crypto`, `PointyCastle` and `hash` in most benchmarks, though `crypto` stays slightly ahead on some 10-byte inputs. See [benchmarks](#-benchmarks).             |
| 🌍  | **Runs on every platform**       | Pure Dart with no native code or FFI, so the same code runs on the VM, Flutter mobile and desktop, and the web (dart2js and dart2wasm).                                      |
| 🧹  | **Secrets wiped after use**      | Password hashes, MACs, HKDF and OTPs zero their working memory and key copies before they return. `dispose()` clears the key an object still holds.                          |
| 🍃  | **Tiny memory footprint**        | Importing costs nothing: your app holds only the algorithms it calls, and each call frees its working memory when it returns. See [memory](#-memory-footprint).              |

## 📦 Install

```yaml
dart pub add hashlib
```

A single import allows access to every algorithm:

```dart
import 'package:hashlib/hashlib.dart';
```

Two companion libraries come with it: `codecs` for hex, Base64 and UTF-8
conversion (re-exported from `convertlib`), and `random` for secure random
bytes, numbers, and UUIDs.

```dart
import 'package:hashlib/codecs.dart'; // toHex, fromHex, toBase64, toUtf8
import 'package:hashlib/random.dart'; // randomBytes, uuid, HashlibRandom
```

Full API reference:
[hashlib library](https://pub.dev/documentation/hashlib/latest/).

## 🧭 Which tool do I need?

A hash turns any input (text, a file, bytes) into a short, fixed-size
"fingerprint". Different jobs need different tools. Here is the plain-English
map:

| Your goal                                                | Reach for                            | Examples                   |
| -------------------------------------------------------- | ------------------------------------ | -------------------------- |
| Fingerprint data, detect changes, build a cache key      | a **cryptographic hash**             | `sha256`, `blake2b256`     |
| Store a user password safely                             | a **password KDF** (slow on purpose) | `argon2id`, `bcrypt`       |
| Prove a message came from someone who knows a secret key | a **MAC**                            | `sha256.hmac`, `poly1305`  |
| Turn one shared secret into several keys                 | a **key derivation function**        | `hkdf`, `blake3.deriveKey` |
| Quickly catch accidental corruption (not attackers)      | a **checksum**                       | `crc32`, `adler32`         |
| Key a hash table or deduplicate data (not attackers)     | a **fast non-cryptographic hash**    | `xxh3`, `rapidhash`        |
| Generate 2FA / one-time login codes                      | an **OTP** generator                 | `TOTP`, `HOTP`             |
| Generate unguessable tokens, keys, or salts              | **secure random**                    | `randomBytes`              |
| Generate unique IDs (not secrets)                        | a **UUID**                           | `uuid.v4()`                |

Three rules of thumb if you are new to this:

- **Never store a password as a plain hash,** not even `sha256`. Use a KDF like
  `argon2id`; it is deliberately slow, which makes guessing passwords expensive.
- **Checksums are not security.** `crc32`, `adler32`, the xxHash family, and
  `rapidhash` are fast but trivial to forge. Use them against accidents, never against an
  attacker.
- **Unsure which cryptographic hash?** `sha256` is the safe universal default;
  `blake2b256` is faster. Avoid `md5` and `sha1` for anything security-related.

## ⚡ Quickstart

```dart
import 'package:hashlib/hashlib.dart';

void main() {
  // A hex fingerprint of some text
  print(sha256.string('Happy Hashing!').hex());
}
```

Every algorithm follows the same shape: call it on a `String`, a `List<int>`,
or a stream, then read the result as hex, Base64, raw bytes, or a `BigInt`. The
[Usage](#-usage) section below shows one short recipe per task.

## 🧬 Supported algorithms

### 🧱 Cryptographic hashes

| Algorithm | Available methods                                                  |         Source         |
| --------- | ------------------------------------------------------------------ | :--------------------: |
| MD2       | `md2`, `md2sum`                                                    |       [RFC-1319]       |
| MD4       | `md4`, `md4sum`                                                    |       [RFC-1320]       |
| MD5       | `md5`, `md5sum`                                                    |       [RFC-1321]       |
| SHA-1     | `sha1`, `sha1sum`                                                  |       [RFC-3174]       |
| SHA-2     | `sha224`, `sha256`, `sha384`, `sha512`, `sha512t224`, `sha512t256` |       [RFC-6234]       |
| SHA-3     | `sha3_224`, `sha3_256`, `sha3_384`, `sha3_512`                     |       [FIPS-202]       |
| SHAKE-128 | `Shake128`, `shake128`, `shake128_128`, `shake128_256`             |       [FIPS-202]       |
| SHAKE-256 | `Shake256`, `shake256`, `shake256_256`, `shake256_512`             |       [FIPS-202]       |
| Keccak    | `keccak224`, `keccak256`, `keccak384`, `keccak512`                 |     [Team Keccak]      |
| Blake2b   | `blake2b160`, `blake2b256`, `blake2b384`, `blake2b512`             |       [RFC-7693]       |
| Blake2s   | `blake2s128`, `blake2s160`, `blake2s224`, `blake2s256`             |       [RFC-7693]       |
| BLAKE3    | `Blake3`, `blake3`, `blake3sum`, `#.of`, `#.deriveKey`             |        [BLAKE3]        |
| RIPEMD    | `ripemd128`, `ripemd256`, `ripemd160`, `ripemd320`                 | [ISO/IEC 10118-3:2018] |
| SM3       | `sm3`, `sm3sum`                                                    |   [GB/T 32905-2016]    |
| Streebog  | `streebog256`, `streebog512`, `streebog256sum`, `streebog512sum`   |       [RFC-6986]       |
| Whirlpool | `whirlpool`, `whirlpoolsum`                                        | [ISO/IEC 10118-3:2018] |

### ⚡ Fast non-cryptographic hashes

Use these for hash tables, deduplication and caches. They are not secure
against an attacker and have no `.hmac`, `.pbkdf2` or `.hkdf`.

| Algorithm   | Available methods                                         |   Source   |
| ----------- | --------------------------------------------------------- | :--------: |
| xxHash-32   | `XXHash32`, `xxh32`, `xxh32code`                          | [Cyan4973] |
| xxHash-64   | `XXHash64`, `xxh64`, `xxh64code`                          | [Cyan4973] |
| xxHash3-64  | `XXH3`, `xxh3`, `xxh3code`, `#.codeBytes`                 | [Cyan4973] |
| xxHash3-128 | `XXH128`, `xxh128`, `xxh128sum`                           | [Cyan4973] |
| Rapidhash   | `Rapidhash`, `rapidhash`, `rapidhashCode`, `rapidhashSum` | [Nicoshev] |

> **Note**: On the web, `XXHash64`, `XXH3`, and `XXH128` run on 32-bit
> implementations with identical output. Seeds must fit in 53 bits there, and
> `xxh64code`, `xxh3code` and `xxh3.codeBytes` may round results above 2^53;
> use the `sum`/`hex` variants for exact values.

### 🔑 Password hashing and key derivation

| Algorithm | Available methods                                                | Source     |
| --------- | ---------------------------------------------------------------- | ---------- |
| Argon2    | `Argon2`, `argon2d`, `argon2i`, `argon2id`, `argon2Verify`       | [RFC-9106] |
| PBKDF2    | `PBKDF2`, `pbkdf2`, `#.pbkdf2`                                   | [RFC-8018] |
| HKDF      | `HKDF`, `hkdf`, `#.hkdf`                                         | [RFC-5869] |
| scrypt    | `Scrypt`, `scrypt`                                               | [RFC-7914] |
| bcrypt    | `Bcrypt`, `bcrypt`, `bcryptSalt`, `bcryptVerify`, `bcryptDigest` |            |

### 🏷️ Message authentication codes (MAC)

| Algorithm | Available methods                      | Source     |
| --------- | -------------------------------------- | ---------- |
| HMAC      | `HMAC`, `#.hmac`                       | [RFC-2104] |
| BLAKE2    | `Blake2bMAC`, `Blake2sMAC`, `#.mac`    | [RFC-7693] |
| BLAKE3    | `Blake3MAC`, `blake3.mac`              | [BLAKE3]   |
| Poly1305  | `Poly1305`, `poly1305`, `poly1305auth` | [RFC-8439] |

### 📱 One-time passwords (2FA)

| Algorithm | Available methods | Source     |
| --------- | ----------------- | ---------- |
| HOTP      | `HOTP`            | [RFC-4226] |
| TOTP      | `TOTP`            | [RFC-6238] |

### ✅ Checksums

| Algorithm | Available methods         | Source             |
| --------- | ------------------------- | ------------------ |
| CRC       | `crc16`, `crc32`, `crc64` | [Wikipedia][crc]   |
| Adler-32  | `adler32`                 | [Wikipedia][adler] |

### 🎲 Random and UUID

The `random` library provides random number generators through `HashlibRandom`
(`secure`, `system`, `keccak`, `sha256`, `md5`, `xxh64`, `sm3`), plus helpers
like `randomBytes`, `randomNumbers`, and `randomString`. UUID versions v1, v3,
v4, v5, v6, v7, and v8 are available through `uuid`.

Only `secure`, the default of every helper, is cryptographically secure. The
other generators are deterministic, for tests and simulations: never use them
for keys, salts, nonces, tokens or passwords. A UUID is an ID, not a secret.

<!-- Sources referenced in the tables above -->

[RFC-1319]: https://datatracker.ietf.org/doc/html/rfc1319
[RFC-1320]: https://datatracker.ietf.org/doc/html/rfc1320
[RFC-1321]: https://datatracker.ietf.org/doc/html/rfc1321
[RFC-3174]: https://datatracker.ietf.org/doc/html/rfc3174
[RFC-6234]: https://datatracker.ietf.org/doc/html/rfc6234
[RFC-6986]: https://datatracker.ietf.org/doc/html/rfc6986
[FIPS-202]: https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.202.pdf
[Team Keccak]: https://keccak.team/
[RFC-7693]: https://datatracker.ietf.org/doc/html/rfc7693
[Cyan4973]: https://github.com/Cyan4973/xxHash
[Nicoshev]: https://github.com/Nicoshev/rapidhash
[BLAKE3]: https://github.com/BLAKE3-team/BLAKE3-specs/blob/master/blake3.pdf
[ISO/IEC 10118-3:2018]: https://www.iso.org/standard/67116.html
[GB/T 32905-2016]: https://www.codeofchina.com/standard/GBT32905-2016.html
[RFC-9106]: https://datatracker.ietf.org/doc/html/rfc9106
[RFC-8018]: https://datatracker.ietf.org/doc/html/rfc8018
[RFC-7914]: https://datatracker.ietf.org/doc/html/rfc7914
[RFC-5869]: https://datatracker.ietf.org/doc/html/rfc5869
[RFC-2104]: https://datatracker.ietf.org/doc/html/rfc2104
[RFC-8439]: https://datatracker.ietf.org/doc/html/rfc8439
[RFC-4226]: https://datatracker.ietf.org/doc/html/rfc4226
[RFC-6238]: https://datatracker.ietf.org/doc/html/rfc6238
[crc]: https://en.wikipedia.org/wiki/Cyclic_redundancy_check
[adler]: https://en.wikipedia.org/wiki/Adler-32

## 🔐 Security notes

- **Hash passwords with a KDF, not a bare hash.** Store `argon2id` (or `scrypt`
  / `bcrypt`) output with an appropriate `security` preset, never a plain
  `sha256` of a password, and check it with `argon2Verify` / `bcryptVerify`.
- **Bound the work of a hash you did not make.** The parameters inside an
  encoded hash set the memory and time a verify spends. For a hash from
  outside your own store, pass `maxMemoryKB`, `maxIterations` and
  `maxParallelism` to `argon2Verify`, or `maxCost` to `bcryptVerify`.
- **Compare digests in constant time.** `HashDigest.isEqual` compares with
  another digest, raw bytes or a hex string in constant time; `==` matches
  only another `HashDigest`. Never compare hex strings or byte lists with `==`
  or a manual loop: the time it takes can leak where they differ.
- **A Poly1305 key signs one message.** Poly1305 is a one-time authenticator:
  two tags made with the same 32-byte key let anyone forge more. Derive a fresh
  key per message, as ChaCha20-Poly1305 does, or use `sha256.hmac` for a key
  you keep.
- **Legacy algorithms are for compatibility only.** MD2, MD4, MD5, and SHA-1
  are cryptographically broken; use them only for interop or non-security
  checksums, and prefer SHA-256, SHA-3, or BLAKE2 for new work.
- **Non-cryptographic hashes.** CRC, Adler-32, the xxHash family, and Rapidhash
  are fast integrity and lookup hashes, not secure against adversaries. Do not
  use them where collision or preimage resistance matters. They have no
  `.hmac`, `.pbkdf2`, or `.hkdf`, and `HMAC`, `HOTP` and `TOTP` do not take
  them: a key does not make them secure.
- **Secrets are zeroed after use.** Password hashes, MACs, HKDF
  and OTPs zero their working memory and their own copies of keys and
  passwords before they return. An object that keeps a key (a MAC from
  `by(key)`, `HOTP`, `TOTP`, `Argon2`) holds its own copy: call `dispose()`
  when you are done with it. Plain hashes do not wipe, so hash a secret
  through `createSink()` and `dispose()` the sink. A `String` and copies the
  garbage collector made cannot be zeroed.
- **Runtime timing.** Pure-Dart execution (JIT, AOT, dart2js) is not guaranteed
  to run in constant time; weigh the deployment environment before relying on it
  in side-channel-sensitive settings. Hashes that index tables with their data
  (MD2, Whirlpool, Streebog) are not hardened against cache timing, and
  Argon2d reads memory at addresses that depend on the password.

[SECURITY.md](SECURITY.md) describes the security model and how to report a
vulnerability privately.

## 🧪 Testing and reliability

Correctness is the first-order goal of this library, and the test suite is built
to enforce it. **Over 1,000 tests in nearly 100 files** run after every change
and before each release on **three platforms: the Dart VM, Node.js, and Chrome
(WASM)**.

Every algorithm is checked in several independent ways:

- **Official known-answer vectors.** Digests are pinned against the published
  test vectors of the relevant standard (RFCs, FIPS/NIST publications) and of
  each algorithm's reference implementation. Expected values are never invented;
  each vector cites its source in the test file.
- **Differential cross-validation.** For every algorithm that a mature,
  independent Dart package also implements, the output is compared byte-for-byte
  against [`crypto`][crypto], [`pointycastle`][pointycastle],
  [`cryptography`][cryptography] and single-algorithm packages (`argon2`,
  `bcrypt`, `sha3`, `xxh3`, `archive`, `otp`, `uuid`) over random inputs of
  many lengths. This covers MD2, MD4, MD5, SHA-1, the SHA-2 family, SHA-3 and
  SHAKE, Keccak, RIPEMD, BLAKE2b, BLAKE2s, SM3, Whirlpool, XXH3, CRC-32,
  CRC-64, Adler-32, HMAC, Poly1305, HKDF, PBKDF2, scrypt, Argon2, bcrypt,
  HOTP/TOTP and UUIDs. A subtle divergence in padding, endianness, or a block
  boundary would fail these tests even if it slipped past a fixed vector.
- **Boundary and edge coverage.** Inputs are exercised at the empty string,
  single bytes, and lengths straddling each algorithm's internal block/rate
  size (e.g. `block−1`, `block`, `block+1`, and multi-block messages) - the
  exact places where length-encoding and padding bugs hide.
- **Streaming equals one-shot.** Chunked/streamed input and the incremental
  `Sink` API (including `reset()`, double-`close()`, and use-after-close) are
  verified to produce identical digests to the one-shot path.
- **Secrets zeroed.** Tests check that `dispose()` zeroes the buffers, state
  and key copies it owns, and that a disposed object throws instead of
  working on with zeros.
- **Argument validation.** Invalid key, salt, digest, and parameter lengths are
  asserted to throw typed errors rather than silently producing weak output.

The algorithms compute exactly what their standards define,
verified against official vectors and multiple independent
implementations.
Please still read the [Security notes](#-security-notes) above:
choose the right primitive for your threat model (a KDF for passwords, a
cryptographic hash rather than a checksum where an adversary is involved),
and note that pure-Dart execution makes no hard constant-time guarantee.

You can reproduce all of this locally:

```sh
dart test              # vm, node, and chrome
dart test -p vm        # fast, VM-only iteration
```

[crypto]: https://pub.dev/packages/crypto
[pointycastle]: https://pub.dev/packages/pointycastle
[cryptography]: https://pub.dev/packages/cryptography

## 🍃 Memory footprint

hashlib costs only what your app calls. The figures below come from native
AOT builds (`dart compile exe`, 64-bit), measured before the first call. They
shift by a few KiB between runs, platforms and Dart versions.

**Importing costs nothing.** The compiler keeps only the code your app can
call and the constant tables that code reads. Importing hashlib without
calling it adds no bytes to the executable or to memory.

**Each algorithm you call adds its code and constant tables.** They load when
your app starts, before the first call:

| Your app calls                         | Executable size | Memory at startup |
| -------------------------------------- | --------------: | ----------------: |
| `md5`, `sha1`, `adler32`, `uuid.v4()`  |     +5 to 9 KiB |            +4 KiB |
| `sha256`, `sha512`, `sha3_256`, `xxh3` |         +24 KiB |     +24 to 36 KiB |
| `blake2b512`, `blake3`                 |   +65 to 68 KiB |    +56 to 128 KiB |
| `sha256.hmac`, `TOTP`                  |   +68 to 93 KiB |   +116 to 140 KiB |
| `scrypt`, `bcrypt`, `argon2id`         |  +71 to 127 KiB |   +128 to 168 KiB |
| `whirlpool`, `streebog512`             |   +40 to 42 KiB |           +36 KiB |
| `crc16`, `crc32`, `crc64`              |     +5 to 6 KiB |      +8 to 16 KiB |
| every algorithm in hashlib             |        +601 KiB |          +792 KiB |

**A call keeps nothing.** A hash, MAC or checksum allocates its result and a
few hundred bytes of buffers (about 1 KiB for XXH3 and XXH128, 2 KiB for
BLAKE3), all freed after the call. A CRC with a polynomial of your own builds
a table of 0.5 to 2 KiB for each instance. CRC-16, CRC-32, Whirlpool and Streebog build their lookup tables on first use and keep them (4, 8, 16 and 16 KiB). CRC-64 does so with the `xz` and `goEcma` presets only, taking 16 KiB on its first call and 16 KiB more on its first input of 64 bytes or more.

**Password hashes need working memory while they run.** They zero it before
they return:

| Algorithm | Working memory              | Built-in security presets                                 |
| --------- | --------------------------- | --------------------------------------------------------- |
| Argon2    | `memorySizeKB` KiB          | `owasp` 46 MiB <br/> `good` 64 MiB <br/> `strong` 2 GiB   |
| scrypt    | about 128 × `N` × `r` bytes | `good` 16 MiB <br/> `owasp` 128 MiB <br/>`strong` 256 MiB |
| bcrypt    | about 4 KiB at any cost     |                                                           |

## 🍳 Usage

Short snippets follow, one per task. Every algorithm listed in the
tables above plugs into the same calls, and full runnable programs live in the
[example](https://github.com/bitanon/hashlib/tree/main/example) folder.

### Hash text or bytes

Turn any input into a fingerprint and read it in whatever format you need:

```dart
final digest = sha256.string('Happy Hashing!');

print(digest);           // hex string (the default when printed)
print(digest.hex());     // "d8d0..."  same value, explicit
print(digest.base64());  // Base64 encoding
digest.bytes;            // raw bytes as a Uint8List

sha256.convert([1, 2, 3]);      // hash a List<int> of bytes instead
sha256sum('Happy Hashing!');    // shortcut straight to a hex String
```

Swap `sha256` for any other hash: `md5`, `sha3_256`, `blake2b512`, `sm3` and
the rest share this API.

### Hash a large file or stream

Feed data in chunks instead of loading everything into memory. The result is
identical to hashing it all at once:

```dart
final sink = sha256.createSink();
sink.add(firstChunk);   // each chunk is a List<int>
sink.add(nextChunk);
final digest = sink.digest();

// Or let hashlib read it (dart:io platforms: VM, Flutter mobile and desktop)
final fileDigest = await sha256.file(File('backup.tar'));
```

### Store and verify a password

Hash the password with a slow KDF and a fresh random salt, then store only the
encoded result. To check a login, verify against that string. Nothing is ever
decrypted:

```dart
import 'package:hashlib/codecs.dart'; // for toUtf8
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart'; // for randomBytes

// Sign-up: hash and store.
final salt = randomBytes(16);
final stored = argon2id(toUtf8(password), salt).encoded();
// stored => "$argon2id$v=19$m=65536,t=3,p=4$..."  safe to save in your database

// Login: check the password against the stored hash.
final ok = argon2Verify(stored, toUtf8(password)); // true / false
```

Pass the password as UTF-8 bytes, as other systems do. `password.codeUnits`
keeps only the low byte of each character, so `'ł'` and `'B'` would be the
same password.

`bcrypt` works the same way and generates its own salt. It reads only the
first 72 bytes of the password:

```dart
final stored = bcrypt(toUtf8(password));
final ok = bcryptVerify(stored, toUtf8(password));
```

`argon2id` takes a `security:` preset (`test`, `little`, `moderate`, `good`,
`strong`, or the OWASP ones) that trades speed for resistance to guessing.
Pick the strongest your latency budget allows, for example
`argon2id(toUtf8(password), salt, security: Argon2Security.good)`. For
`bcrypt`, pass a salt with a preset:
`bcrypt(toUtf8(password), bcryptSalt(security: BcryptSecurity.good))`.
The presets below the OWASP minimums say so in their docs: `little` and
`moderate`, and `good` for scrypt and PBKDF2.

The parameters inside an encoded hash set the memory and time that
`argon2Verify` and `bcryptVerify` spend. For a hash from outside your own
store, bound them:

```dart
final ok = argon2Verify(stored, toUtf8(password),
    maxMemoryKB: 65536, maxIterations: 3, maxParallelism: 4);
final okBcrypt = bcryptVerify(stored, toUtf8(password), maxCost: 12);
```

### Authenticate a message with a key (HMAC)

A MAC proves a message was not tampered with by anyone who does not know the
shared key. Attach `.hmac` to any hash:

```dart
final mac = sha256.hmac.byString('shared-secret-key');
final tag = mac.string('transfer 100 coins');

// The receiver recomputes the tag and compares it in constant time:
final valid = tag.isEqual(receivedTag);

mac.dispose(); // done with the key: zero the MAC's copy of it
```

> Compare tags with `isEqual()` (constant-time), never with `==` on the hex
> string: a plain comparison can leak the answer through timing.

### Fast checksum for accidental corruption

Cheap integrity checks against bit-rot and transfer errors, not attackers:

```dart
crc32code('Happy Hashing!');   // => 3003384410 (an int)
adler32code('Happy Hashing!'); // another fast, non-secure checksum
crc32.codeBytes(bytes);        // the int of a byte list, without a digest
```

### One-time passwords (2FA)

```dart
import 'package:hashlib/random.dart'; // for randomBytes

final secret = randomBytes(20); // a new 160-bit secret for each user

TOTP(secret).value();                  // 6-digit code, rotates every 30 seconds
HOTP(secret, counter: counter).value(); // counter-based code (counter is bytes)

final totp = TOTP(secret, label: 'alice@example.com', issuer: 'Example');
totp.verify(int.parse(userInput));      // true within +/- 1 period of drift
totp.uri; // otpauth://totp/Example:alice@example.com?secret=... (for a QR code)
totp.dispose(); // done: zero its copy of the secret and stop its stream
```

`verify` accepts the same code again while it is in the window. RFC 6238
(section 5.2) requires a second use of an accepted code to fail: store the
last code each user signed in with, and reject it if it comes again. Keep
codes at 6 digits or more, and secrets at 16 bytes or more (RFC 4226).

### Secure random values and UUIDs

```dart
import 'package:hashlib/codecs.dart'; // for toHex
import 'package:hashlib/random.dart';

randomBytes(16);          // 16 cryptographically-secure bytes (great for a salt)
toHex(randomBytes(16));   // the same, as a hex string
// a random text token of letters and digits
randomString(32, lower: true, upper: true, numeric: true);
uuid.v4();                // a random ID, not a secret (v1/v3/v5/v6/v7/v8 too)
```

<!-- file: BENCHMARK.md -->

## 🚀 Benchmarks

### Libraries

- **Hashlib** : https://pub.dev/packages/hashlib
- **Crypto** : https://pub.dev/packages/crypto
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Hash** : https://pub.dev/packages/hash
- **Cryptography** : https://pub.dev/packages/cryptography
- **SHA3** : https://pub.dev/packages/sha3
- **xxh3** : https://pub.dev/packages/xxh3
- **Archive** : https://pub.dev/packages/archive
- **Argon2** : https://pub.dev/packages/argon2
- **Bcrypt** : https://pub.dev/packages/bcrypt
- **OTP** : https://pub.dev/packages/otp
- **UUID** : https://pub.dev/packages/uuid

> The other libraries skip the `strong` key derivation level: one derivation takes seconds and up to 2 GB.

### Hash Functions

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>2MB message</th>
    <th>1KB message</th>
    <th>10B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="4">MD5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.74 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.65 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>454 Mbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.9 Gbps ±0.8% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.43 Gbps ±2.9% &#128315;1.65x</small></td>
    <td><code>█████████████░░░</code> <br> <small>362 Mbps ±1.7% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>404 Mbps ±0.9% &#128315;16.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>522 Mbps ±2.2% &#128315;10.81x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.33 Mbps ±3.9% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>742 Mbps ±2.6% &#128315;9.09x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>690 Mbps ±2.8% &#128315;8.19x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>104 Mbps ±2.6% &#128315;4.38x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.75 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.21 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>116 Mbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.89 Gbps ±0.7% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.74 Gbps ±2.1% &#128315;1.53x</small></td>
    <td><code>█████████████░░░</code> <br> <small>97.5 Mbps ±2.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>405 Mbps ±1.4% &#128315;16.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>420 Mbps ±1.8% &#128315;10.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.1 Mbps ±2.8% &#128315;7.2x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.98 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.78 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>199 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.2% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.32 Gbps ±1.3% &#128315;1.35x</small></td>
    <td><code>██████████████░░</code> <br> <small>168 Mbps ±2.9% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>445 Mbps ±2.1% &#128315;4.45x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>405 Mbps ±2.3% &#128315;4.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>45.84 Mbps ±2.4% &#128315;4.34x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>282 Mbps ±1.2% &#128315;7.02x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>322 Mbps ±2.3% &#128315;5.54x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.23 Mbps ±3.9% &#128315;4.71x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.44 Gbps ±0.4% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±1.4% &#128315;1.36x</small></td>
    <td><code>█████████████░░░</code> <br> <small>167 Mbps ±2.7% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.98 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.2 Gbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.38 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.5% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>911 Mbps ±3.3% &#128315;1.32x</small></td>
    <td><code>█████████████░░░</code> <br> <small>26.72 Mbps ±2.5% &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.5% &#128315;1.38x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>807 Mbps ±2% &#128315;1.49x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>18.73 Mbps ±2.1% &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>166 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±0.4% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps ±1.9% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>153 Mbps ±2.3% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.8% &#128315;9.41x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>172 Mbps ±3.1% &#128315;8.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25 Mbps ±2.4% &#128315;6.65x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>205 Mbps ±1.8% &#128315;7.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±1.9% &#128315;7.56x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.62 Mbps ±2.2% &#128315;6.24x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>798 Mbps ±0.5% &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>750 Mbps ±0.4% &#128315;1.92x</small></td>
    <td><code>████████████░░░░</code> <br> <small>127 Mbps ±2% &#128315;1.31x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±0.5% &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 Gbps ±1.5% &#128315;1.08x</small></td>
    <td><code>███████████████░</code> <br> <small>156 Mbps ±3% &#128315;1.06x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.6% &#128315;9.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>172 Mbps ±2.6% &#128315;8.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.14 Mbps ±2.7% &#128315;6.56x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>206 Mbps ±2% &#128315;7.62x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±1.9% &#128315;7.57x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.6 Mbps ±2.4% &#128315;6.2x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>798 Mbps ±0.3% &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>754 Mbps ±0.3% &#128315;1.91x</small></td>
    <td><code>████████████░░░░</code> <br> <small>125 Mbps ±2.6% &#128315;1.32x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>971 Mbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.33 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±1.2% &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>918 Mbps ±3.4% &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small>25.93 Mbps ±2.4% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>756 Mbps ±1.8% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>514 Mbps ±0.8% &#128315;1.89x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.85 Mbps ±3.1% &#128315;1.77x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.8% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±2.1% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±0.5% &#128315;18.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps ±2.7% &#128315;13.61x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.26 Mbps ±2.4% &#128315;9.71x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45 Mbps ±3% &#128315;56.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.29 Mbps ±3% &#128315;51.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.31 Mbps ±3.2% &#128315;35.97x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.3% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±2.2% &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.4% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±2% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±0.3% &#128315;18.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±3.1% &#128315;13.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.22 Mbps ±2.8% &#128315;9.62x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.08 Mbps ±3.1% &#128315;55.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.18 Mbps ±3.2% &#128315;51.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.32 Mbps ±3% &#128315;35.46x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.6% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.8% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.9% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.17 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.21 Gbps ±1.7% &#128315;1.13x</small></td>
    <td><code>████████████████</code> <br> <small>29.68 Mbps ±2.1% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.2% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>846 Mbps ±11.8% &#128315;1.62x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>14.38 Mbps ±19% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.53 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.6% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>108 Mbps ±1.8% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.08 Mbps ±2.6% &#128315;56.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.54 Mbps ±2.9% &#128315;57.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 Mbps ±2.5% &#128315;70.87x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.9% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>108 Mbps ±2% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.03 Mbps ±3.2% &#128315;56.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.51 Mbps ±2.9% &#128315;56.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 Mbps ±2.8% &#128315;70.79x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.23 Mbps ±2.7% &#128315;86.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.26 Mbps ±2.2% &#128315;85.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.5% &#128315;75.82x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.3% &#128315;11.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.2% &#128315;11.18x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.51 Mbps ±4.2% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.24 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>144 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.76 Mbps ±2.7% &#128315;87.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.3 Mbps ±2.1% &#128315;85.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.6% &#128315;76.36x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.3% &#128315;11.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.5% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.66 Mbps ±3.4% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.74 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.67 Mbps ±2.7% &#128315;88.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.42 Mbps ±2.4% &#128315;86.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.2% &#128315;76.09x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.2% &#128315;10.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;10.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.83 Mbps ±3% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.6 Mbps ±2.8% &#128315;89.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.97 Mbps ±2.5% &#128315;87.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.1% &#128315;76.06x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>126 Mbps ±0.3% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.3% &#128315;9.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.96 Mbps ±2.9% &#128315;7.15x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.73 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.73 Mbps ±2.7% &#128315;86.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.53 Mbps ±2.7% &#128315;83.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.8% &#128315;72.64x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>218 Mbps ±0.7% &#128315;12.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.6% &#128315;11.5x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.63 Mbps ±3.3% &#128315;6.93x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.63 Mbps ±3.7% &#128315;86.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.17 Mbps ±2.9% &#128315;82.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.8% &#128315;67.08x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>192 Mbps ±2.5% &#128315;11.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±2.4% &#128315;10.91x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.58 Mbps ±3.2% &#128315;6.43x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.35 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.1 Mbps ±4% &#128315;86.78x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.19 Mbps ±3% &#128315;84.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±3.2% &#128315;76.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.5% &#128315;11.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>184 Mbps ±1% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.47 Mbps ±4.4% &#128315;7.29x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.23 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.54 Mbps ±3.4% &#128315;87.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.15 Mbps ±2.8% &#128315;85.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.8% &#128315;75.76x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>193 Mbps ±0.6% &#128315;11.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.7% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.53 Mbps ±4.7% &#128315;7.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.61 Mbps ±3.8% &#128315;88.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.38 Mbps ±2.7% &#128315;86.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.4% &#128315;76.3x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>163 Mbps ±1.2% &#128315;10.62x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;10.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.58 Mbps ±3.3% &#128315;7.32x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.52 Mbps ±3% &#128315;90.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.91 Mbps ±3.3% &#128315;88.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.2% &#128315;76.29x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>126 Mbps ±0.5% &#128315;9.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.6% &#128315;9.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.86 Mbps ±2.8% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>251 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>434 Mbps ±2.5% &#128315;6.04x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>406 Mbps ±2.5% &#128315;5.83x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>63.88 Mbps ±2.6% &#128315;3.93x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>782 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>729 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>98.62 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>226 Mbps ±0.9% &#128315;3.46x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>246 Mbps ±2.1% &#128315;2.97x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>35.22 Mbps ±2.7% &#128315;2.8x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>239 Mbps ±2.7% &#128315;3.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>223 Mbps ±3% &#128315;3.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>33.83 Mbps ±4% &#128315;2.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.03 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.65 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>256 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>433 Mbps ±2.2% &#128315;7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>404 Mbps ±2.5% &#128315;6.56x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>62.19 Mbps ±2.6% &#128315;4.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>780 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>721 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>94.26 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>236 Mbps ±1.9% &#128315;3.31x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>220 Mbps ±2.6% &#128315;3.28x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>33.31 Mbps ±2.3% &#128315;2.83x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.17 Gbps ±0.2% &#128315;1.74x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.15 Gbps ±0.3% &#128315;1.71x</small></td>
    <td><code>██████████████░░</code> <br> <small>178 Mbps ±2.4% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.13 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>105 Mbps ±1.9% &#128315;48.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>104 Mbps ±1.7% &#128315;44.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.84 Mbps ±1.6% &#128315;24.74x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.52 Gbps ±0.3% &#128315;3.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.48 Gbps ±0.9% &#128315;3.18x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>111 Mbps ±1.9% &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.91 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.85 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.7 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.94 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>486 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.4 Gbps ±2.4% &#128315;4.78x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.37 Gbps ±2% &#128315;4.35x</small></td>
    <td><code>█████████████░░░</code> <br> <small>401 Mbps ±2.2% &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>588 Mbps ±0.4% &#128315;11.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>573 Mbps ±0.2% &#128315;10.37x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>135 Mbps ±2% &#128315;3.6x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.68 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.82 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.83 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.81 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>54.65 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.14 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.29 Gbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>26.33 Gbps ±0.2% &#128315;2.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>22.69 Gbps ±1.8% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>5.48 Gbps ±1.7% &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>54.61 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.65 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.27 Gbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>61.84 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.6 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>950 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±2.2% &#128315;5.45x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±2.4% &#128315;5.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>28.05 Mbps ±2.2% &#128315;4.26x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>439 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>370 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.5 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>441 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>371 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.31 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>936 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>125 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.46 Mbps ±4.3% &#128315;14.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>65.29 Mbps ±0.6% &#128315;14.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>9.3 Mbps ±1% &#128315;13.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>91.84 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>89.08 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.69 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>569 Kbps ±9.5% &#128315;161.37x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>59.17 Mbps ±3.2% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>19.43 Mbps ±0.9% &#128315;1.48x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.05 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.52 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>330 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>845 Mbps ±2.6% &#128315;4.8x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>784 Mbps ±2.8% &#128315;4.48x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>119 Mbps ±3% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>15.15 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.95 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.18 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>40.53 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>33.74 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.26 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████████░</code> <br> <small>37.02 Gbps ±0.5% &#128315;1.09x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>23.24 Gbps ±0.7% &#128315;1.45x</small></td>
    <td><code>█████████████░░░</code> <br> <small>5.71 Gbps ±0.6% &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.85 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>23.28 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.81 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>16.67 Gbps ±0.4% &#128315;1.43x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>16.52 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>███████████████░</code> <br> <small>8.02 Gbps ±3.6% &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>24.63 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.41 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.34 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>24.15 Gbps ±0.2% &#128315;1.02x</small></td>
    <td><code>████████████████</code> <br> <small>24.02 Gbps ±0.2% &#128315;1.02x</small></td>
    <td><code>██████████████░░</code> <br> <small>9.26 Gbps ±0.3% &#128315;1.12x</small></td>
  </tr>
</tbody>
</table>

### Key Expansion

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>32B key</th>
    <th>256B key</th>
    <th>7.97KB key</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HKDF-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>50.62 Mbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>168 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>243 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>9.27 Mbps ±0.5% &#128315;5.46x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20.21 Mbps ±0.2% &#128315;8.29x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.14 Mbps ±0.3% &#128315;10.08x</small></td>
  </tr>
</tbody>
</table>

### One-Time Passwords and UUIDs

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>Per second</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>558.18K ops/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>289.51K ops/s ±2.1% &#128315;1.93x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>559.95K ops/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>287.43K ops/s ±2% &#128315;1.95x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.88M ops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>8.9M ops/s ±0.9% &#128315;2.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.32M ops/s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████████████</code> <br> <small>3.22M ops/s ±0.3% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.52M ops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>415.37K ops/s ±0.4% &#128315;3.67x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>18.92M ops/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.61M ops/s ±0.7% &#128315;5.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.83M ops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.95M ops/s ±0.7% &#128315;1.97x</small></td>
  </tr>
</tbody>
</table>

### Key Derivators

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>little</th>
    <th>moderate</th>
    <th>good</th>
    <th>strong</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">scrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.09 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.4 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>69.52 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.27 s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.22 ms ±0.4% &#128315;2.04x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>22.65 ms ±0.3% &#128315;1.83x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>115.03 ms ±0.4% &#128315;1.65x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.46 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.45 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>182.58 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>1.99 ms ±0.4% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.44 ms ±0.2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>245.88 ms ±0.2% &#128315;1.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>466.9 us</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.85 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>97.51 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.09 ms ±0.3% &#128315;4.48x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>62.38 ms ±0.2% &#128315;10.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.04 s ±0.4% &#128315;10.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>657.43 us ±0.8% &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.55 ms ±0.4% &#128315;3.34x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>327.01 ms ±0.2% &#128315;3.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.42 ms</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.84 ms</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>200.54 ms</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.41 s</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 ms</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.77 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>199.84 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.34 ms</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.79 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>198.86 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.35 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>10.28 ms ±0.4% &#128315;4.4x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>42.96 ms ±0.2% &#128315;2.72x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>525.82 ms ±3% &#128315;2.64x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.42 ms ±0.5% &#128315;1.89x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>31.33 ms ±0.5% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>394.02 ms ±0.6% &#128315;1.98x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/hashlib](https://github.com/bitanon/hashlib).
