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

A pure-Dart library of secure hash functions, checksums, MACs, key-derivation
functions, OTP generators, and secure random — a broad, fast, dependency-light
toolbox that runs everywhere Dart does.

`hashlib` is the middle layer of a three-package family:

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/badge/convertlib-informational?style=for-the-badge&amp;logo=dart" alt="convertlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/badge/hashlib-success?style=for-the-badge&amp;logo=dart" alt="hashlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/cipherlib"><img src="https://img.shields.io/badge/cipherlib-blue?style=for-the-badge&amp;logo=dart" alt="cipherlib"></a>
</p>

## ✨ Highlights

|     | Feature                               | What you get                                                                                                                                                                                                                                                                      |
| :-: | ------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🌍  | **Runs on every platform**            | Pure Dart with no native code or FFI, so the same library works everywhere Dart does — the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).                                                                                                |
| 🔋  | **Batteries included**                | Fourteen hash families (MD, SHA-1, SHA-2, SHA-3, SHAKE, Keccak, BLAKE2, BLAKE3, RIPEMD, SM3, Streebog, Whirlpool, xxHash, Rapidhash), checksums (CRC, Adler-32), MACs (HMAC, Poly1305), password KDFs (Argon2, scrypt, bcrypt, PBKDF2), HKDF, TOTP/HOTP, and RNG/UUID generators. |
| 🌊  | **One-shot or streaming**             | Hash a `String` or byte buffer in a single call, or feed data incrementally through a reusable sink for large or chunked input.                                                                                                                                                   |
| 🔑  | **Password-grade KDFs**               | Argon2id, scrypt, bcrypt, and PBKDF2 with named `security` presets that make the cost/latency trade-off explicit.                                                                                                                                                                 |
| ⚡  | **Fast**                              | Outruns `crypto`, `PointyCastle`, and `hash` in most benchmarks (`crypto` stays slightly ahead on some 10-byte inputs), see the [benchmarks](#-benchmarks) below.                                                                                                                 |
| 🧩  | **Codecs and secure random built in** | Companion `codecs` and `random` libraries ship in the same package.                                                                                                                                                                                                               |

## 📦 Install

```yaml
dart pub add hashlib
```

A single import allows access to every algorithm:

```dart
import 'package:hashlib/hashlib.dart';
```

Two companion libraries pair well with it — `codecs` for hex/Base/UTF-8
conversion (re-exported from `convertlib`) and `random` for secure random bytes,
numbers, and UUIDs:

```dart
import 'package:hashlib/codecs.dart'; // toHex, fromHex, toBase64, toUtf8
import 'package:hashlib/random.dart'; // randomBytes, uuid, HashlibRandom
```

Full API reference:
[hashlib library](https://pub.dev/documentation/hashlib/latest/).

## 🧭 Which tool do I need?

A hash turns any input — text, a file, bytes — into a short, fixed-size
"fingerprint". Different jobs need different tools. Here is the plain-English
map:

| Your goal                                                | Reach for                            | Examples                  |
| -------------------------------------------------------- | ------------------------------------ | ------------------------- |
| Fingerprint data, detect changes, build a cache key      | a **cryptographic hash**             | `sha256`, `blake2b256`    |
| Store a user password safely                             | a **password KDF** (slow on purpose) | `argon2id`, `bcrypt`      |
| Prove a message came from someone who knows a secret key | a **MAC**                            | `sha256.hmac`, `poly1305` |
| Quickly catch accidental corruption (not attackers)      | a **checksum**                       | `crc32`, `adler32`        |
| Generate 2FA / one-time login codes                      | an **OTP** generator                 | `TOTP`, `HOTP`            |
| Generate unguessable tokens, keys, or salts              | **secure random**                    | `randomBytes`             |
| Generate unique IDs (not secrets)                        | a **UUID**                           | `uuid.v4()`               |

Three rules of thumb if you are new to this:

- **Never store a password as a plain hash** — not even `sha256`. Use a KDF like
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
  // A hex fingerprint of some text — that's the whole idea.
  print(sha256.string('Happy Hashing!').hex());
}
```

Every algorithm follows the same shape: call it on a `String`, a `List<int>`,
or a stream, then read the result as hex, Base64, raw bytes, or a `BigInt`. The
[Usage](#-usage) section below shows one short recipe per task.

## 🧬 Supported algorithms

### 🧱 Block hash algorithms

| Algorithm   | Available methods                                                  |         Source         |
| ----------- | ------------------------------------------------------------------ | :--------------------: |
| MD2         | `md2`, `md2sum`                                                    |       [RFC-1319]       |
| MD4         | `md4`, `md4sum`                                                    |       [RFC-1320]       |
| MD5         | `md5`, `md5sum`                                                    |       [RFC-1321]       |
| SHA-1       | `sha1`, `sha1sum`                                                  |       [RFC-3174]       |
| SHA-2       | `sha224`, `sha256`, `sha384`, `sha512`, `sha512t224`, `sha512t256` |       [RFC-6234]       |
| SHA-3       | `sha3_224`, `sha3_256`, `sha3_384`, `sha3_512`                     |       [FIPS-202]       |
| SHAKE-128   | `Shake128`, `shake128`, `shake128_128`, `shake128_256`             |       [FIPS-202]       |
| SHAKE-256   | `Shake256`, `shake256`, `shake256_256`, `shake256_512`             |       [FIPS-202]       |
| Keccak      | `keccak224`, `keccak256`, `keccak384`, `keccak512`                 |     [Team Keccak]      |
| Blake2b     | `blake2b160`, `blake2b256`, `blake2b384`, `blake2b512`             |       [RFC-7693]       |
| Blake2s     | `blake2s128`, `blake2s160`, `blake2s224`, `blake2s256`             |       [RFC-7693]       |
| BLAKE3      | `Blake3`, `blake3`, `blake3sum`, `#.of`, `#.deriveKey`             |        [BLAKE3]        |
| xxHash-32   | `XXHash32`, `xxh32`, `xxh32code`                                   |       [Cyan4973]       |
| xxHash-64   | `XXHash64`, `xxh64`, `xxh64code`                                   |       [Cyan4973]       |
| xxHash3-64  | `XXH3`, `xxh3`, `xxh3code`                                         |       [Cyan4973]       |
| xxHash3-128 | `XXH128`, `xxh128`, `xxh128sum`                                    |       [Cyan4973]       |
| Rapidhash   | `Rapidhash`, `rapidhash`, `rapidhashCode`, `rapidhashSum`          |       [Nicoshev]       |
| RIPEMD      | `ripemd128`, `ripemd256`, `ripemd160`, `ripemd320`                 | [ISO/IEC 10118-3:2018] |
| SM3         | `sm3`, `sm3sum`                                                    |   [GB/T 32905-2016]    |
| Streebog    | `streebog256`, `streebog512`, `streebog256sum`, `streebog512sum`   |       [RFC-6986]       |
| Whirlpool   | `whirlpool`, `whirlpoolsum`                                        | [ISO/IEC 10118-3:2018] |

> **Note**: On the web, `XXHash64`, `XXH3`, and `XXH128` run on 32-bit
> implementations with identical output. Seeds must fit in 53 bits there, and
> `xxh64code`/`xxh3code` may round results above 2^53; use the `sum`/`hex`
> variants for exact values.

### 🔑 Password / key derivation algorithms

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
| Poly1305  | `Poly1305`, `poly1305`, `poly1305auth` | [RFC-8439] |
| BLAKE3    | `blake3.mac`                           | [BLAKE3]   |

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
  / `bcrypt`) output with an appropriate `security` preset — never a plain
  `sha256` of a password — and check it with `argon2Verify` / `bcryptVerify`.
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
  are fast integrity and lookup hashes, not secure against adversaries — do not
  use them where collision or preimage resistance matters. They have no
  `.hmac`, `.pbkdf2`, or `.hkdf`, and `HMAC`, `HOTP` and `TOTP` do not take
  them: a key does not make them secure.
- **Runtime timing.** Pure-Dart execution (JIT, AOT, dart2js) is not guaranteed
  to run in constant time; weigh the deployment environment before relying on it
  in side-channel-sensitive settings.

## 🧪 Testing and reliability

Correctness is the first-order goal of this library, and the test suite is built
to enforce it. There are **700 test cases across 60+ files** that runs after
every change and before each release across **three platforms: the Dart VM,
Node.js, and Chrome (WASM)**.

Every algorithm is checked in several independent ways:

- **Official known-answer vectors.** Digests are pinned against the published
  test vectors from the relevant standard — RFCs, FIPS/NIST publications, and
  each algorithm's reference implementation. Expected values are never invented;
  each vector cites its source in the test file.
- **Differential cross-validation.** For every algorithm that a mature,
  independent Dart package also implements, the output is compared byte-for-byte
  against [`crypto`][crypto] and [`pointycastle`][pointycastle] over hundreds
  of random inputs. This currently covers MD2, MD4, MD5, SHA-1,
  SHA-224/256/384/512, SHA-512/224, SHA-512/256, SHA3 (224–512), Keccak
  (224–512), RIPEMD-128/160/256/320, BLAKE2b, SM3, and HMAC. A subtle
  divergence in padding, endianness, or a block boundary would fail these tests
  even if it slipped past a fixed vector.
- **Boundary and edge coverage.** Inputs are exercised at the empty string,
  single bytes, and lengths straddling each algorithm's internal block/rate
  size (e.g. `block−1`, `block`, `block+1`, and multi-block messages) - the
  exact places where length-encoding and padding bugs hide.
- **Streaming equals one-shot.** Chunked/streamed input and the incremental
  `Sink` API (including `reset()`, double-`close()`, and use-after-close) are
  verified to produce identical digests to the one-shot path.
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

## 🍳 Usage

Short, focused snippets follow — one per task. Every algorithm listed in the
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

Swap `sha256` for any hash — `md5`, `sha3_256`, `blake2b512`, `sm3`, and the
rest all share this exact API.

### Hash a large file or stream

Feed data in chunks instead of loading everything into memory. The result is
identical to hashing it all at once:

```dart
final sink = sha256.createSink();
sink.add(firstChunk);   // each chunk is a List<int>
sink.add(nextChunk);
final digest = sink.digest();
```

### Store and verify a password

Hash the password with a slow KDF and a fresh random salt, then store only the
encoded result. To check a login, verify against that string — nothing is ever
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
`strong`, or the OWASP ones) that trades speed for resistance to guessing —
pick the strongest your latency budget allows, e.g.
`argon2id(toUtf8(password), salt, security: Argon2Security.good)`. For
`bcrypt`, pass a salt with a preset:
`bcrypt(toUtf8(password), bcryptSalt(security: BcryptSecurity.good))`.
The presets below the OWASP minimums say so in their docs: `little` and
`moderate`, and `good` for scrypt and PBKDF2.

Verify only hashes from your own store: the parameters inside an encoded
hash set the memory and time that `argon2Verify` and `bcryptVerify` spend.

### Authenticate a message with a key (HMAC)

A MAC proves a message was not tampered with by anyone who does not know the
shared key. Attach `.hmac` to any hash:

```dart
final tag = sha256.hmac.byString('shared-secret-key').string('transfer 100 coins');

// The receiver recomputes the tag and compares it in constant time:
final valid = tag.isEqual(receivedTag);
```

> Compare tags with `isEqual()` (constant-time), never with `==` on the hex
> string — a plain comparison can leak the answer through timing.

### Fast checksum for accidental corruption

Cheap integrity checks against bit-rot and transfer errors — not attackers:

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
    <td><code>████████████████</code> <br> <small><b>3.84 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>345 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>3.52 Gbps ±0.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>3.19 Gbps ±0.3% &#128315;1.09x</small></td>
    <td><code>████████████████</code> <br> <small>342 Mbps ±0.2% &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>383 Mbps ±0.2% &#128315;10.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>484 Mbps ±0.3% &#128315;7.19x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>61.65 Mbps ±0.6% &#128315;5.54x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>680 Mbps ±0.8% &#128315;5.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>634 Mbps ±0.5% &#128315;5.49x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>100 Mbps ±0.3% &#128315;3.41x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.84 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.8 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>99.01 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>3.52 Gbps ±0% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>2.56 Gbps ±0.3% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>92.11 Mbps ±0.8% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>383 Mbps ±0.2% &#128315;10.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>390 Mbps ±0.3% &#128315;7.17x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.11 Mbps ±0.3% &#128315;6.55x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.82 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>181 Mbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.1% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.23 Gbps ±0.3% &#128315;1.35x</small></td>
    <td><code>██████████████░░</code> <br> <small>160 Mbps ±0.8% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>425 Mbps ±0.5% &#128315;4.27x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>389 Mbps ±0.6% &#128315;4.26x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>45.25 Mbps ±0.6% &#128315;4x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>266 Mbps ±1.3% &#128315;6.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>300 Mbps ±0.4% &#128315;5.52x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>40.17 Mbps ±0.1% &#128315;4.5x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.1% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.23 Gbps ±0.1% &#128315;1.35x</small></td>
    <td><code>██████████████░░</code> <br> <small>158 Mbps ±0.8% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.16 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.89 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.2% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>877 Mbps ±0.2% &#128315;1.32x</small></td>
    <td><code>█████████████░░░</code> <br> <small>25.33 Mbps ±0.5% &#128315;1.26x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.34 Gbps ±0.1% &#128315;1.36x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>771 Mbps ±0.2% &#128315;1.51x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>17.96 Mbps ±0.2% &#128315;1.78x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>154 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps ±0.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>1.21 Gbps ±0.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>142 Mbps ±0.4% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>157 Mbps ±1.5% &#128315;9.12x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>165 Mbps ±1.1% &#128315;7.97x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.59 Mbps ±1% &#128315;6.54x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>178 Mbps ±0.2% &#128315;8.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>166 Mbps ±0.2% &#128315;7.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.85 Mbps ±1.5% &#128315;6.47x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>716 Mbps ±0.1% &#128315;2x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>676 Mbps ±0.3% &#128315;1.95x</small></td>
    <td><code>████████████░░░░</code> <br> <small>119 Mbps ±0.6% &#128315;1.29x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>154 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps ±0.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>1.21 Gbps ±0.2% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>144 Mbps ±1.3% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>157 Mbps ±1.5% &#128315;9.13x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±1.1% &#128315;8.05x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.85 Mbps ±1% &#128315;6.47x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±0.1% &#128315;8.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>165 Mbps ±0.2% &#128315;7.97x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.82 Mbps ±1.6% &#128315;6.48x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>716 Mbps ±0.1% &#128315;2x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>676 Mbps ±0.1% &#128315;1.95x</small></td>
    <td><code>████████████░░░░</code> <br> <small>119 Mbps ±0.7% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>928 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>25.84 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps ±0.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>853 Mbps ±0.2% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>23.87 Mbps ±0.4% &#128315;1.08x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>690 Mbps ±1.1% &#128315;2.08x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>477 Mbps ±0.6% &#128315;1.95x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.12 Mbps ±0.2% &#128315;1.83x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>112 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps ±0.3% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>97.08 Mbps ±1.4% &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>129 Mbps ±0.6% &#128315;18.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>148 Mbps ±0.3% &#128315;13.06x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>11.93 Mbps ±0.6% &#128315;9.43x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>42.51 Mbps ±1.6% &#128315;54.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>37.58 Mbps ±1.5% &#128315;51.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.18 Mbps ±1.1% &#128315;35.37x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.4% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps ±0.2% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>96.82 Mbps ±1% &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>112 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.59 Gbps ±0.2% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>95.82 Mbps ±1.1% &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps ±0.6% &#128315;18.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±0.3% &#128315;12.86x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>11.98 Mbps ±0.5% &#128315;9.31x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>42.56 Mbps ±1.1% &#128315;54.46x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>37.69 Mbps ±1.3% &#128315;51.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.18 Mbps ±1.1% &#128315;35.07x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.59 Gbps ±0.3% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>95.5 Mbps ±1.2% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.41 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.13 Gbps ±0.1% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>27.49 Mbps ±0.4% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps ±0.4% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>796 Mbps ±7% &#128315;1.67x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>13.59 Mbps ±14.3% &#128315;2.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>113 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps ±0.2% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>99.15 Mbps ±1% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>42.57 Mbps ±1.5% &#128315;54.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33.86 Mbps ±1.3% &#128315;57.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.63 Mbps ±1.1% &#128315;69.62x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>114 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps ±0.5% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps ±0.9% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>99.63 Mbps ±1.5% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>42.59 Mbps ±1.2% &#128315;54.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33.86 Mbps ±2.5% &#128315;56.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.63 Mbps ±1.6% &#128315;69.98x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.2 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>135 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.93 Mbps ±0.2% &#128315;84.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.99 Mbps ±0.7% &#128315;83.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.4% &#128315;75.8x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±0.3% &#128315;12.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps ±1.8% &#128315;11.34x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.31 Mbps ±0.1% &#128315;7.01x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.37 Mbps ±1.5% &#128315;85.22x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.99 Mbps ±0.3% &#128315;83.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.78 Mbps ±0.2% &#128315;76.42x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>176 Mbps ±1.1% &#128315;11.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.3% &#128315;11.32x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.28 Mbps ±1.1% &#128315;7.08x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.71 Mbps ±0.3% &#128315;85.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.42 Mbps ±0.3% &#128315;84.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.78 Mbps ±0.5% &#128315;76.11x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±0.3% &#128315;10.72x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps ±0.3% &#128315;10.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.4 Mbps ±0.2% &#128315;6.99x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.94 Mbps ±0.6% &#128315;87.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.31 Mbps ±0.3% &#128315;85.86x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.78 Mbps ±0.4% &#128315;76.28x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>117 Mbps ±0.3% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>113 Mbps ±0.2% &#128315;9.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.46 Mbps ±0.8% &#128315;7x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.54 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.16 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>129 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>30.23 Mbps ±0.4% &#128315;83.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.29 Mbps ±0.4% &#128315;82.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.4% &#128315;71.94x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>199 Mbps ±0.3% &#128315;12.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±0.3% &#128315;11.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.21 Mbps ±0.4% &#128315;6.69x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.88 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.48 Mbps ±0.5% &#128315;84.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23 Mbps ±0.3% &#128315;81.92x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.3% &#128315;66.61x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±0.3% &#128315;11.76x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.1% &#128315;11.11x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>19.15 Mbps ±0.1% &#128315;6.22x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.2 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.88 Mbps ±0.3% &#128315;84.83x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.03 Mbps ±0.4% &#128315;83.46x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.78 Mbps ±0.2% &#128315;76.24x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±0.3% &#128315;12.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps ±0.3% &#128315;11.34x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.34 Mbps ±0.2% &#128315;7.03x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>135 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.48 Mbps ±0.2% &#128315;84.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.99 Mbps ±0.3% &#128315;83.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.3% &#128315;75.86x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±0.3% &#128315;11.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.4% &#128315;11.31x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.27 Mbps ±1% &#128315;7.03x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.61 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.73 Mbps ±0.4% &#128315;85.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.42 Mbps ±0.3% &#128315;84.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.4% &#128315;76.12x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±0.2% &#128315;10.72x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>148 Mbps ±0.3% &#128315;10.52x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.41 Mbps ±0.2% &#128315;7x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.99 Mbps ±0.4% &#128315;86.76x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.3 Mbps ±0.3% &#128315;85.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.79 Mbps ±0.2% &#128315;76.24x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>117 Mbps ±0.2% &#128315;9.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>112 Mbps ±0.3% &#128315;9.41x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.41 Mbps ±0.8% &#128315;7.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>233 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>398 Mbps ±0.5% &#128315;5.93x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>373 Mbps ±0.4% &#128315;5.72x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>60.37 Mbps ±0.3% &#128315;3.86x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>727 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>676 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>93.64 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>213 Mbps ±1.3% &#128315;3.41x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>233 Mbps ±0.9% &#128315;2.91x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>33.54 Mbps ±0.3% &#128315;2.79x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>233 Mbps ±0.9% &#128315;3.12x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>218 Mbps ±0.6% &#128315;3.1x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>34.01 Mbps ±1.3% &#128315;2.75x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.43 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>237 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>400 Mbps ±0.2% &#128315;6.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>375 Mbps ±0.2% &#128315;6.48x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>59.04 Mbps ±0.7% &#128315;4.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>731 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>677 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>91.23 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>227 Mbps ±0.7% &#128315;3.21x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>213 Mbps ±0.7% &#128315;3.18x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>32.72 Mbps ±0.3% &#128315;2.79x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.9 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>204 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.07 Gbps ±0.1% &#128315;1.77x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.05 Gbps ±0.1% &#128315;1.77x</small></td>
    <td><code>█████████████░░░</code> <br> <small>168 Mbps ±0.6% &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.46 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>101 Mbps ±0.7% &#128315;46.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>99.75 Mbps ±0.7% &#128315;44.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.56 Mbps ±0.2% &#128315;25.65x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.36 Gbps ±0.1% &#128315;3.45x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.33 Gbps ±0.2% &#128315;3.36x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>107 Mbps ±0.7% &#128315;1.81x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.79 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.83 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>154 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.13 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.71 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>611 Mbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.29 Gbps ±1.2% &#128315;4.74x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.26 Gbps ±1.3% &#128315;4.52x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>351 Mbps ±1.5% &#128315;1.74x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>551 Mbps ±0.2% &#128315;11.11x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>536 Mbps ±0.1% &#128315;10.64x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>129 Mbps ±0.4% &#128315;4.73x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.82 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.36 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>15.78 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.44 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>50.38 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.69 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>640 Mbps ±6.6%</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>24.31 Gbps ±0.1% &#128315;2.07x</small></td>
    <td><code>███████████████░</code> <br> <small>21.17 Gbps ±0.2% &#128315;1.07x</small></td>
    <td><code>████████████████</code> <br> <small><b>5.14 Gbps</b> ±2.5% &#128314;8.03x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>50.37 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21.41 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>569 Mbps</b> ±6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>56.49 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.33 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>943 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>870 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>112 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>178 Mbps ±0.3% &#128315;5.31x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>166 Mbps ±0.2% &#128315;5.23x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>26.55 Mbps ±0.3% &#128315;4.23x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>248 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.51 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>248 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.52 Mbps</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>448 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>420 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.22 Mbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.56 Mbps ±0.3% &#128315;6.94x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>59.95 Mbps ±0.1% &#128315;7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.58 Mbps ±0.5% &#128315;7.13x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>82.65 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>80.11 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>25.92 Mbps</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>486 Kbps ±6.6% &#128315;170.23x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>53.19 Mbps ±0.4% &#128315;1.51x</small></td>
    <td><code>████████████░░░░</code> <br> <small>19.5 Mbps ±0.5% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.73 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.33 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>311 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>780 Mbps ±0.9% &#128315;4.78x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>723 Mbps ±0.4% &#128315;4.61x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>115 Mbps ±0.6% &#128315;2.71x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.4 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.27 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.75 Gbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.51 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.41 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.39 Gbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.78 Gbps ±0% &#128315;2.25x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.79 Gbps ±0% &#128315;2.22x</small></td>
    <td><code>████████████████</code> <br> <small>4.35 Gbps ±0.7% &#128315;1.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.97 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.63 Gbps</b> ±0% &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small><b>4.34 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>██████████░░░░░░</code> <br> <small>4.26 Gbps ±0% &#128315;1.64x</small></td>
    <td><code>████████████░░░░</code> <br> <small>4.27 Gbps ±0% &#128315;1.32x</small></td>
    <td><code>████████████████</code> <br> <small>3.35 Gbps ±0.9% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>13.6 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.41 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.44 Gbps</b> ±0% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>██████████░░░░░░</code> <br> <small>8.51 Gbps ±0.1% &#128315;1.6x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>8.42 Gbps ±0% &#128315;1.59x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>4.56 Gbps ±0.6% &#128315;1.41x</small></td>
  </tr>
</tbody>
</table>

> **Warning:** "HMAC(SHA-512) / cryptography" varied by ±13% between batches in "10B message": the machine was busy. Close other programs and run again.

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
    <td><code>████████████████</code> <br> <small><b>51.75 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 Mbps</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>230 Mbps</b> ±0% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.03 Mbps ±0.7% &#128315;6.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>17.36 Mbps ±0.6% &#128315;9.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>20.75 Mbps ±0.5% &#128315;11.1x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>586.35K ops/s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>277.62K ops/s ±0.4% &#128315;2.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>579.8K ops/s</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>274.98K ops/s ±0.5% &#128315;2.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.14M ops/s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.62M ops/s ±0.4% &#128315;2.25x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.05M ops/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.77M ops/s ±0.1% &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.07M ops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>140.47K ops/s ±0.4% &#128315;7.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.12M ops/s</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.22M ops/s ±0.4% &#128315;3.65x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.01M ops/s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.24M ops/s ±0.6% &#128315;2.42x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.13 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.93 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>71.72 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.35 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.48 ms ±0.1% &#128315;2.2x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>25.17 ms ±0.2% &#128315;1.95x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>128.14 ms ±0.4% &#128315;1.79x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 ms</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.73 ms</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>203.08 ms</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.63 s</b> ±0.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.17 ms ±0.1% &#128315;1.34x</small></td>
    <td><code>████████████░░░░</code> <br> <small>16.84 ms ±0.1% &#128315;1.32x</small></td>
    <td><code>████████████░░░░</code> <br> <small>268.35 ms ±0% &#128315;1.32x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>502.97 us</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.21 ms</b> ±0% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>103.52 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.25 s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.42 ms ±0.3% &#128315;4.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>72.44 ms ±0.2% &#128315;11.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.21 s ±0.3% &#128315;11.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>715.81 us ±0.9% &#128315;1.42x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>21.49 ms ±0.3% &#128315;3.46x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>357.47 ms ±0.5% &#128315;3.45x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.49 ms</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.14 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>215.14 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.42 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.88 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>213.21 ms</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.44 s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.42 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.99 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>213.09 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.4 s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>11.1 ms ±0.1% &#128315;4.6x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>46.99 ms ±0.1% &#128315;2.77x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>570.68 ms ±0.3% &#128315;2.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.72 ms ±0.3% &#128315;1.95x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>34.15 ms ±0.8% &#128315;2.01x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>425.85 ms ±0.7% &#128315;2x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/hashlib](https://github.com/bitanon/hashlib).
