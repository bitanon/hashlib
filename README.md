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
| 🍃  | **No runtime memory footprint**  | Every lookup table is a compile-time constant, and nothing is cached or kept between calls: a call allocates only its own output and scratch space.                          |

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
    <td><code>████████████████</code> <br> <small><b>6.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>484 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.91 Gbps &#128315;1.75x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.56 Gbps &#128315;1.67x</small></td>
    <td><code>█████████████░░░</code> <br> <small>380 Mbps &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>413 Mbps &#128315;16.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>535 Mbps &#128315;11.12x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>67.38 Mbps &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>744 Mbps &#128315;9.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>697 Mbps &#128315;8.54x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;4.41x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>137 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.91 Gbps &#128315;1.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.85 Gbps &#128315;1.61x</small></td>
    <td><code>████████████░░░░</code> <br> <small>101 Mbps &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>412 Mbps &#128315;16.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>433 Mbps &#128315;10.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.44 Mbps &#128315;8.35x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.8 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>195 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±0.3% &#128315;1.37x</small></td>
    <td><code>██████████████░░</code> <br> <small>166 Mbps ±1.3% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>444 Mbps ±0.4% &#128315;4.52x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>409 Mbps ±0.6% &#128315;4.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>47.53 Mbps ±1.9% &#128315;4.1x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>284 Mbps ±1.2% &#128315;7.06x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>326 Mbps ±2% &#128315;5.53x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.24 Mbps ±1.9% &#128315;4.61x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±0.5% &#128315;1.37x</small></td>
    <td><code>██████████████░░</code> <br> <small>165 Mbps ±1.2% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>34.68 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.43 Gbps ±0.7% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>914 Mbps ±3% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>26.16 Mbps ±0.3% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.9% &#128315;1.41x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>802 Mbps ±1.9% &#128315;1.58x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>18.32 Mbps ±0.6% &#128315;1.89x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.6 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>160 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.08x</small></td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps ±1.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>150 Mbps ±1.2% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.4% &#128315;9.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>175 Mbps ±3.7% &#128315;8.33x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.11 Mbps ±1.4% &#128315;6.38x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>199 Mbps ±2.4% &#128315;8.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±2.2% &#128315;7.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.53 Mbps ±2.5% &#128315;6.04x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>805 Mbps ±0.2% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>761 Mbps ±0.1% &#128315;1.92x</small></td>
    <td><code>█████████████░░░</code> <br> <small>127 Mbps ±0.3% &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.59 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>159 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 Gbps ±1.3% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>152 Mbps ±1.2% &#128315;1.05x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.9% &#128315;9.37x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>174 Mbps ±4.4% &#128315;8.4x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.03 Mbps ±3.5% &#128315;6.35x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>203 Mbps ±1.9% &#128315;7.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>189 Mbps ±2.2% &#128315;7.74x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.51 Mbps ±4.8% &#128315;6x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>806 Mbps ±0.1% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>759 Mbps ±0.3% &#128315;1.92x</small></td>
    <td><code>█████████████░░░</code> <br> <small>127 Mbps ±0.4% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.59 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.55 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>928 Mbps ±2.7% &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>25.31 Mbps ±0.6% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>771 Mbps ±1.1% &#128315;2.07x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>531 Mbps ±0.4% &#128315;1.92x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>15.1 Mbps ±3.6% &#128315;1.82x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.55 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.9% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±1.2% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±0.5% &#128315;18.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>158 Mbps ±3.3% &#128315;12.99x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.66 Mbps ±0.6% &#128315;9.31x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.83 Mbps ±1.1% &#128315;56.98x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.53 Mbps ±1.3% &#128315;51.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.38 Mbps ±1.4% &#128315;34.87x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.5% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±1.5% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.4% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.1% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±0.4% &#128315;18.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps ±3.6% &#128315;12.89x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.72 Mbps ±0.3% &#128315;9.2x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.84 Mbps ±1% &#128315;57.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.5 Mbps ±1.1% &#128315;51.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.38 Mbps ±1.3% &#128315;34.68x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.5% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.4% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.55 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.51 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.8% &#128315;1.23x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.21 Gbps ±1.4% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>29.24 Mbps ±1% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.5% &#128315;1.23x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>941 Mbps ±0.8% &#128315;1.49x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>17.29 Mbps ±1% &#128315;1.88x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.1% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.7% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>107 Mbps ±1.6% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.96 Mbps ±1.2% &#128315;56.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.83 Mbps ±1.5% &#128315;57.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.73 Mbps ±1.2% &#128315;68.86x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.4% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.3% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>106 Mbps ±1.2% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.83 Mbps ±1.1% &#128315;57.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.77 Mbps ±1.2% &#128315;57.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.73 Mbps ±1.4% &#128315;68.83x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.4 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.88 Mbps ±0.8% &#128315;89.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24 Mbps ±1.2% &#128315;86.85x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±1.3% &#128315;76.29x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.2% &#128315;11.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.1% &#128315;11.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.56 Mbps ±3.3% &#128315;7.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.37 Mbps ±0.6% &#128315;89.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.88 Mbps ±0.8% &#128315;87.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.84 Mbps ±0.4% &#128315;77.17x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.1% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.1% &#128315;11.2x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.75 Mbps ±2.4% &#128315;7.21x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.34 Mbps ±0.4% &#128315;90.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.04 Mbps ±0.5% &#128315;88.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±0.8% &#128315;76.03x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.1% &#128315;10.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.2% &#128315;10.47x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.87 Mbps ±2.5% &#128315;7.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.4 Mbps ±0.7% &#128315;91.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.76 Mbps ±0.9% &#128315;89.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.8% &#128315;76.7x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>127 Mbps ±0.1% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.2% &#128315;9.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.97 Mbps ±2.2% &#128315;7.12x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.76 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>134 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.17 Mbps ±0.5% &#128315;88.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.09 Mbps ±0.3% &#128315;85.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±1% &#128315;72.33x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>219 Mbps ±0.4% &#128315;12.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.1% &#128315;11.54x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.55 Mbps ±3% &#128315;6.87x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>125 Mbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.41 Mbps ±0.8% &#128315;88.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.7% &#128315;85.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.9% &#128315;67.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.1% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.2% &#128315;10.97x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>19.62 Mbps ±2.1% &#128315;6.39x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.4 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.94 Mbps ±0.9% &#128315;88.92x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.8% &#128315;87.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±1% &#128315;76.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.2% &#128315;11.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.3% &#128315;11.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.68 Mbps ±2.9% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.26 Mbps ±0.5% &#128315;89.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.6% &#128315;87.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.84 Mbps ±0.5% &#128315;77.11x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.2% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.2% &#128315;11.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.68 Mbps ±3% &#128315;7.2x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.32 Mbps ±0.6% &#128315;90.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.2 Mbps ±0.9% &#128315;88.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.83 Mbps ±1% &#128315;77.38x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.2% &#128315;10.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.2% &#128315;10.49x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.81 Mbps ±2.7% &#128315;7.16x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.42 Mbps ±0.6% &#128315;91.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.76 Mbps ±0.7% &#128315;89.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.7% &#128315;76.28x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>127 Mbps ±0.2% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.2% &#128315;9.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.95 Mbps ±2.2% &#128315;7.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>244 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>436 Mbps ±0.4% &#128315;6.01x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>408 Mbps ±0.4% &#128315;5.82x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>64.66 Mbps ±1.3% &#128315;3.78x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>788 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>733 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>99.3 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>231 Mbps ±0.6% &#128315;3.41x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>252 Mbps ±2% &#128315;2.91x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>35.7 Mbps ±0.6% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>232 Mbps ±1.9% &#128315;3.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>217 Mbps ±2.2% &#128315;3.37x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>34.03 Mbps ±2.3% &#128315;2.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.04 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.69 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>252 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>434 Mbps ±0.8% &#128315;7.01x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>408 Mbps ±1.2% &#128315;6.59x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>63.47 Mbps ±1.5% &#128315;3.96x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>788 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>732 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.66 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>231 Mbps ±2.9% &#128315;3.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>216 Mbps ±2% &#128315;3.4x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>33.36 Mbps ±3.5% &#128315;2.87x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.18 Gbps ±0.3% &#128315;1.74x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.15 Gbps ±0.2% &#128315;1.74x</small></td>
    <td><code>█████████████░░░</code> <br> <small>175 Mbps ±0.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.22 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.82 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>107 Mbps ±1.7% &#128315;48.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>105 Mbps ±1.3% &#128315;45.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.88 Mbps ±0.4% &#128315;26.34x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.53 Gbps ±0.3% &#128315;3.42x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.48 Gbps ±0.3% &#128315;3.25x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>108 Mbps ±0.6% &#128315;1.91x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>171 Mbps</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.79 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.18 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>652 Mbps</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.4 Gbps ±1.8% &#128315;4.86x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.36 Gbps ±1.5% &#128315;4.54x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>369 Mbps ±2.2% &#128315;1.77x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>597 Mbps ±0.1% &#128315;11.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>579 Mbps ±0.1% &#128315;10.67x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>129 Mbps ±0.8% &#128315;5.06x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.68 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.11 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>18.78 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.92 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>55.17 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.48 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>26.25 Gbps ±0.2% &#128315;2.1x</small></td>
    <td><code>████████████░░░░</code> <br> <small>23.27 Gbps ±0.9% &#128315;1.29x</small></td>
    <td><code>████████████████</code> <br> <small>5.46 Gbps ±3.8% &#128315;1x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>55.03 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.02 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.17 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>62.26 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.31 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> ±6.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.04 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>957 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>188 Mbps ±2.4% &#128315;5.5x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±2.3% &#128315;5.42x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>28.07 Mbps ±1.8% &#128315;4.32x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>269 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>225 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.66 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>269 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>225 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.52 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>468 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>437 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.71 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>69.64 Mbps ±1.4% &#128315;6.72x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.08 Mbps ±1.8% &#128315;6.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>9.08 Mbps ±1.9% &#128315;6.91x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>92.71 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>89.96 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>29 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>522 Kbps ±6.5% &#128315;177.64x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>55.72 Mbps ±2.8% &#128315;1.61x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>19.73 Mbps ±0.1% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.14 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>333 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>851 Mbps ±1.2% &#128315;4.86x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>791 Mbps ±1.2% &#128315;4.56x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>120 Mbps ±0.7% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>11.25 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.14 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.9 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>39.27 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.28 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.81 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>38.23 Gbps ±1.5% &#128315;1.03x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>23.01 Gbps ±0.3% &#128315;1.4x</small></td>
    <td><code>█████████████░░░</code> <br> <small>5.73 Gbps ±0.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.38 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.84 Gbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.81 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>16.28 Gbps ±1.6% &#128315;1.44x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>16.22 Gbps ±1.6% &#128315;1.41x</small></td>
    <td><code>███████████████░</code> <br> <small>8.08 Gbps ±0.8% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.98 Gbps</b> ±6.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.26 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.04 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>23.66 Gbps ±5.9% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small>23.85 Gbps ±0.4% &#128315;1.02x</small></td>
    <td><code>██████████████░░</code> <br> <small>8.99 Gbps ±1.4% &#128315;1.12x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>54.09 Mbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>173 Mbps</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>248 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>9.11 Mbps ±2.1% &#128315;5.93x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.81 Mbps ±2.2% &#128315;8.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.71 Mbps ±2.3% &#128315;10.48x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>603.42K ops/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>289.87K ops/s ±0.5% &#128315;2.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>594.17K ops/s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>285.83K ops/s ±0.8% &#128315;2.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.13M ops/s</b> ±6.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.86M ops/s ±2.2% &#128315;2.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.13M ops/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.89M ops/s ±1.2% &#128315;1.66x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.15M ops/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>142.88K ops/s ±1.4% &#128315;8.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.15M ops/s</b> ±6.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>2.38M ops/s ±2% &#128315;3.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.06M ops/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.31M ops/s ±0.8% &#128315;2.34x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.04 ms</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.81 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>65.54 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.24 ms ±0.3% &#128315;2.15x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>22.94 ms ±0.3% &#128315;1.94x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>116.74 ms ±0.2% &#128315;1.78x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.45 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.37 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>181.54 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>1.96 ms ±0.2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.15 ms ±0.1% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>241.67 ms ±0.1% &#128315;1.33x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>460.05 us</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.7 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.07 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.15 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.09 ms ±0.4% &#128315;4.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.34 ms ±0.2% &#128315;10.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.04 s ±0.3% &#128315;10.91x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>650.12 us ±0.5% &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.37 ms ±0.5% &#128315;3.4x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>322 ms ±0.7% &#128315;3.39x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.31 ms</b> ±4.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.48 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194.61 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.21 s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.19 ms</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.06 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192.6 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.24 s</b> ±6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 ms</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.11 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192.79 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.21 s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.18 ms ±0.2% &#128315;4.58x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>42.47 ms ±0.3% &#128315;2.81x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>516.76 ms ±0.3% &#128315;2.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.36 ms ±1.2% &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>30.82 ms ±0.4% &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>389.3 ms ±0.7% &#128315;2.02x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> Measured on AMD Ryzen 7 5800X 8-Core Processor, 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/hashlib](https://github.com/bitanon/hashlib).
