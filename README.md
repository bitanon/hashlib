<h1 align="center">hashlib</h1>

<p align="center">
  <b>Fast, pure-Dart hash functions, MACs, KDFs, and secure random.</b>
</p>

<p align="center">
  MD2/4/5 &middot; SHA-1 &middot; SHA-2 &middot; SHA-3 &middot; SHAKE &middot; Keccak &middot; BLAKE2 &middot; xxHash &middot; RIPEMD &middot; SM3 &middot; HMAC &middot; Poly1305 &middot; Argon2 &middot; scrypt &middot; bcrypt &middot; PBKDF2 &middot; HOTP / TOTP &middot; CRC &middot; Adler-32 &middot; Secure random &middot; UUID
</p>

<p align="center">
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/pub/v/hashlib?label=pub" alt="package version"></a>
  <a href="https://dart.dev/guides/whats-new"><img src="https://img.shields.io/badge/dart-%3E%3D%202.19.0-0175C2?logo=dart&amp;logoColor=white" alt="dart support"></a>
  <a href="https://pub.dev/packages/hashlib/score"><img src="https://img.shields.io/pub/likes/hashlib?logo=dart" alt="likes"></a>
  <a href="https://pub.dev/packages/hashlib/score"><img src="https://img.shields.io/pub/points/hashlib?logo=dart&amp;color=teal" alt="pub points"></a>
  <a href="https://codecov.io/gh/bitanon/hashlib"><img src="https://codecov.io/gh/bitanon/hashlib/branch/master/graph/badge.svg?token=PYVMZWSQNU" alt="codecov"></a>
  <a href="https://github.com/bitanon/hashlib/actions/workflows/test.yml"><img src="https://github.com/bitanon/hashlib/actions/workflows/test.yml/badge.svg?branch=master" alt="Test"></a>
  <a href="https://deepwiki.com/bitanon/hashlib"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>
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

|     | Feature                               | What you get                                                                                                                                                                                                                                    |
| :-: | ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🌍  | **Runs on every platform**            | Pure Dart with no native code or FFI, so the same library works everywhere Dart does — the VM, Flutter (Android, iOS, Windows, macOS, Linux), and the web (dart2js and dart2wasm).                                                              |
| 🔋  | **Batteries included**                | Eleven hash families (MD, SHA-1, SHA-2, SHA-3, SHAKE, Keccak, BLAKE2, BLAKE3, RIPEMD, SM3, xxHash), checksums (CRC, Adler-32), MACs (HMAC, Poly1305), password KDFs (Argon2, scrypt, bcrypt, PBKDF2), HKDF, TOTP/HOTP, and RNG/UUID generators. |
| 🌊  | **One-shot or streaming**             | Hash a `String` or byte buffer in a single call, or feed data incrementally through a reusable sink for large or chunked input.                                                                                                                 |
| 🔑  | **Password-grade KDFs**               | Argon2id, scrypt, bcrypt, and PBKDF2 with named `security` presets that make the cost/latency trade-off explicit.                                                                                                                               |
| ⚡  | **Fast**                              | Outruns `crypto`, `PointyCastle`, and `hash` in most benchmarks (`crypto` stays slightly ahead on some 10-byte inputs), see the [benchmarks](#-benchmarks) below.                                                                               |
| 🧩  | **Codecs and secure random built in** | Companion `codecs` and `random` libraries ship in the same package.                                                                                                                                                                             |

## 📦 Install

```yaml
dependencies:
  hashlib: ^2.4.4
```

or run `dart pub add hashlib`. A single import exposes every algorithm:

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
| Generate unguessable tokens, IDs, or salts               | **secure random**                    | `randomBytes`, `uuid`     |

Three rules of thumb if you are new to this:

- **Never store a password as a plain hash** — not even `sha256`. Use a KDF like
  `argon2id`; it is deliberately slow, which makes guessing passwords expensive.
- **Checksums are not security.** `crc32`, `adler32`, and the xxHash family are
  fast but trivial to forge. Use them against accidents, never against an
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
| RIPEMD      | `ripemd128`, `ripemd256`, `ripemd160`, `ripemd320`                 | [ISO/IEC 10118-3:2018] |
| SM3         | `sm3`, `sm3sum`                                                    |   [GB/T 32905-2016]    |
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

<!-- Sources referenced in the tables above -->

[RFC-1319]: https://datatracker.ietf.org/doc/html/rfc1319
[RFC-1320]: https://datatracker.ietf.org/doc/html/rfc1320
[RFC-1321]: https://datatracker.ietf.org/doc/html/rfc1321
[RFC-3174]: https://datatracker.ietf.org/doc/html/rfc3174
[RFC-6234]: https://datatracker.ietf.org/doc/html/rfc6234
[FIPS-202]: https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.202.pdf
[Team Keccak]: https://keccak.team/
[RFC-7693]: https://datatracker.ietf.org/doc/html/rfc7693
[Cyan4973]: https://github.com/Cyan4973/xxHash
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
- **Compare digests in constant time.** Use `HashDigest.isEqual` when verifying
  MACs and digests instead of `==` or a manual byte loop, to avoid leaking
  information through timing.
- **Legacy algorithms are for compatibility only.** MD2, MD4, MD5, and SHA-1
  are cryptographically broken; use them only for interop or non-security
  checksums, and prefer SHA-256, SHA-3, or BLAKE2 for new work.
- **Non-cryptographic hashes.** CRC, Adler-32, and the xxHash family are fast
  integrity and lookup hashes, not secure against adversaries — do not use them
  where collision or preimage resistance matters.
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
[example](https://github.com/bitanon/hashlib/tree/master/example) folder.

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
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart'; // for randomBytes

// Sign-up: hash and store.
final salt = randomBytes(16);
final stored = argon2id(password.codeUnits, salt).encoded();
// stored => "$argon2id$v=19$m=65536,t=3,p=4$..."  safe to save in your database

// Login: check the password against the stored hash.
final ok = argon2Verify(stored, password.codeUnits); // true / false
```

`bcrypt` works the same way and generates its own salt:

```dart
final stored = bcrypt(password.codeUnits);
final ok = bcryptVerify(stored, password.codeUnits);
```

Both accept a `security:` preset (`test`, `little`, `moderate`, `good`,
`strong`) that trades speed for resistance to guessing — pick the strongest
your latency budget allows, e.g.
`argon2id(password.codeUnits, salt, security: Argon2Security.moderate)`.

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
```

### One-time passwords (2FA)

```dart
final secret = 'my-shared-secret'.codeUnits;

TOTP(secret).value();                  // 6-digit code, rotates every 30 seconds
HOTP(secret, counter: counter).value(); // counter-based code (counter is bytes)

final totp = TOTP(secret, label: 'alice@example.com', issuer: 'Example');
totp.verify(int.parse(userInput));      // true within +/- 1 period of drift
totp.uri; // otpauth://totp/Example:alice@example.com?secret=... (for a QR code)
```

### Secure random values and UUIDs

```dart
import 'package:hashlib/codecs.dart'; // for toHex
import 'package:hashlib/random.dart';

randomBytes(16);          // 16 cryptographically-secure bytes (great for a salt)
toHex(randomBytes(16));   // the same, as a hex string
randomString(32);         // a random text token
uuid.v4();                // a random UUID (v1/v3/v5/v6/v7/v8 also available)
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
    <td><code>████████████████</code> <br> <small><b>3.74 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.39 Gbps</b> &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>326 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>3.46 Gbps &#128315;1.08x</small></td>
    <td><code>███████████████░</code> <br> <small>3.14 Gbps &#128315;1.08x</small></td>
    <td><code>████████████████</code> <br> <small><b>337 Mbps</b> &#128314;1.04x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>384 Mbps &#128315;9.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>500 Mbps &#128315;6.79x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>65.34 Mbps &#128315;4.99x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>697 Mbps &#128315;5.37x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>653 Mbps &#128315;5.2x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>102 Mbps &#128315;3.21x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.85 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.75 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>93.34 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>3.46 Gbps &#128315;1.11x</small></td>
    <td><code>███████████████░</code> <br> <small>2.52 Gbps &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>89.91 Mbps &#128315;1.04x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>385 Mbps &#128315;10.01x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>404 Mbps &#128315;6.81x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>15.53 Mbps &#128315;6.01x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>197 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.2 Gbps &#128315;1.39x</small></td>
    <td><code>█████████████░░░</code> <br> <small>155 Mbps &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>429 Mbps &#128315;4.22x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>392 Mbps &#128315;4.24x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>45.71 Mbps &#128315;4.31x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>261 Mbps &#128315;6.92x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>303 Mbps &#128315;5.49x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>41.05 Mbps &#128315;4.8x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.2 Gbps &#128315;1.39x</small></td>
    <td><code>█████████████░░░</code> <br> <small>155 Mbps &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.14 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>856 Mbps &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>24.59 Mbps &#128315;1.31x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>747 Mbps &#128315;1.56x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>17.25 Mbps &#128315;1.86x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.35 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.23 Gbps &#128315;1.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>142 Mbps &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>155 Mbps &#128315;9.28x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;8.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.77 Mbps &#128315;6.81x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>192 Mbps &#128315;7.5x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>179 Mbps &#128315;7.42x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.59 Mbps &#128315;6.33x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>741 Mbps &#128315;1.94x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>697 Mbps &#128315;1.9x</small></td>
    <td><code>████████████░░░░</code> <br> <small>119 Mbps &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.35 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.23 Gbps &#128315;1.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>143 Mbps &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>155 Mbps &#128315;9.27x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>163 Mbps &#128315;8.15x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.01 Mbps &#128315;6.73x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>192 Mbps &#128315;7.5x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>179 Mbps &#128315;7.41x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.66 Mbps &#128315;6.29x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>742 Mbps &#128315;1.94x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>698 Mbps &#128315;1.9x</small></td>
    <td><code>████████████░░░░</code> <br> <small>119 Mbps &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>931 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>25.78 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.35 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>869 Mbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>24.3 Mbps &#128315;1.06x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>699 Mbps &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>490 Mbps &#128315;1.9x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.14 Mbps &#128315;1.82x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.59 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>96.65 Mbps &#128315;1.23x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>127 Mbps &#128315;18.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>144 Mbps &#128315;13.48x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>11.72 Mbps &#128315;10.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.19 Mbps &#128315;53.23x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.14 Mbps &#128315;50.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.2 Mbps &#128315;37.11x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.89 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.59 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>94.42 Mbps &#128315;1.26x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.58 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>93.21 Mbps &#128315;1.26x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>128 Mbps &#128315;17.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>145 Mbps &#128315;13.37x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>11.81 Mbps &#128315;9.94x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.31 Mbps &#128315;53.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.06 Mbps &#128315;50.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.19 Mbps &#128315;36.8x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.58 Gbps &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>94.22 Mbps &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>29.82 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.89 Gbps &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.12 Gbps &#128315;1.17x</small></td>
    <td><code>███████████████░</code> <br> <small>27.34 Mbps &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.89 Gbps &#128315;1.22x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>722 Mbps &#128315;1.82x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>11.33 Mbps &#128315;2.63x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.89 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.58 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>97.73 Mbps &#128315;1.23x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.2 Mbps &#128315;53.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>34.36 Mbps &#128315;56.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.65 Mbps &#128315;72.91x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.94 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.59 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>99.1 Mbps &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.38 Mbps &#128315;52.92x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>34.39 Mbps &#128315;56.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.64 Mbps &#128315;72.75x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.84 Mbps &#128315;85.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.85 Mbps &#128315;84.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;77.05x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>182 Mbps &#128315;12.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;11.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.14 Mbps &#128315;7.09x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.09 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.35 Mbps &#128315;85.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.86 Mbps &#128315;84.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;76.83x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>176 Mbps &#128315;11.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;11.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.21 Mbps &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.72 Mbps &#128315;86.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.29 Mbps &#128315;85.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;76.87x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps &#128315;10.9x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>147 Mbps &#128315;10.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.15 Mbps &#128315;7.09x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>135 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.95 Mbps &#128315;87.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.24 Mbps &#128315;86.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;76.85x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>115 Mbps &#128315;9.88x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;9.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.16 Mbps &#128315;7.07x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>127 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.99 Mbps &#128315;85.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.1 Mbps &#128315;82.85x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;72.39x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>199 Mbps &#128315;12.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps &#128315;11.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.08 Mbps &#128315;6.68x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.09 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.45 Mbps &#128315;85.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.9 Mbps &#128315;82.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;66.47x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>176 Mbps &#128315;11.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;11.19x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>18.91 Mbps &#128315;6.2x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.91 Mbps &#128315;85.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.9 Mbps &#128315;84.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;76.77x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>182 Mbps &#128315;12.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.22 Mbps &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.09 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.93 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>135 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.41 Mbps &#128315;85.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.85 Mbps &#128315;84.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;76.54x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>176 Mbps &#128315;11.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;11.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.22 Mbps &#128315;7.03x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.62 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.71 Mbps &#128315;86.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.28 Mbps &#128315;85.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;76.86x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps &#128315;10.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>147 Mbps &#128315;10.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.14 Mbps &#128315;7.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.13 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.06 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>135 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.97 Mbps &#128315;87.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.26 Mbps &#128315;86.86x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;76.63x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>115 Mbps &#128315;9.88x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.16 Mbps &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.11 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>229 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>430 Mbps &#128315;5.42x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>394 Mbps &#128315;5.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>62.06 Mbps &#128315;3.7x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>706 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>655 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>87.76 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>213 Mbps &#128315;3.31x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>237 Mbps &#128315;2.76x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>34.65 Mbps &#128315;2.53x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>226 Mbps &#128315;3.13x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>212 Mbps &#128315;3.1x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>32.7 Mbps &#128315;2.68x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>231 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>423 Mbps &#128315;6.44x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>387 Mbps &#128315;6.29x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>59.99 Mbps &#128315;3.84x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>714 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>651 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>80.59 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>221 Mbps &#128315;3.23x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>207 Mbps &#128315;3.15x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>31.91 Mbps &#128315;2.53x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.89 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.86 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>202 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.08 Gbps &#128315;1.76x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.06 Gbps &#128315;1.76x</small></td>
    <td><code>█████████████░░░</code> <br> <small>168 Mbps &#128315;1.2x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.45 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>104 Mbps &#128315;45.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>102 Mbps &#128315;43.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.68 Mbps &#128315;25.26x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.41 Gbps &#128315;3.33x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.37 Gbps &#128315;3.24x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>103 Mbps &#128315;1.88x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.78 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>159 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.56 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.24 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>642 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.31 Gbps &#128315;4.24x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.28 Gbps &#128315;4.1x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>367 Mbps &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>546 Mbps &#128315;10.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>530 Mbps &#128315;9.89x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>130 Mbps &#128315;4.92x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>16.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.92 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>41.73 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>20.67 Gbps </small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>536 Mbps </small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>█████████░░░░░░░</code> <br> <small>24.03 Gbps &#128315;1.74x</small></td>
    <td><code>████████████████</code> <br> <small><b>21.04 Gbps</b> &#128314;1.02x</small></td>
    <td><code>████████████████</code> <br> <small><b>5.22 Gbps</b> &#128314;9.74x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>41.69 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>19.24 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>504 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>47.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.76 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.28 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>957 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>888 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>181 Mbps &#128315;5.3x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;5.24x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>26.75 Mbps &#128315;4.53x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>436 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>407 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.34 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.9 Mbps &#128315;6.71x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>60.29 Mbps &#128315;6.75x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.58 Mbps &#128315;6.91x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>82.56 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>79.96 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>25.87 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>638 Kbps &#128315;129.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>53.18 Mbps &#128315;1.5x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>18.14 Mbps &#128315;1.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.21 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>299 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>791 Mbps &#128315;4.55x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>745 Mbps &#128315;4.31x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>115 Mbps &#128315;2.6x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.79 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.76 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.45 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small>34.01 Gbps </small></td>
    <td><code>████████████████</code> <br> <small><b>26.34 Gbps</b> &#127775;</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.8 Gbps </small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small><b>35.08 Gbps</b> &#128314;1.03x</small></td>
    <td><code>█████████████░░░</code> <br> <small>21.68 Gbps &#128315;1.21x</small></td>
    <td><code>████████████████</code> <br> <small><b>5.19 Gbps</b> &#128314;1.85x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>4.98 Gbps </small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>4.91 Gbps </small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.04 Gbps </small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small><b>15.33 Gbps</b> &#128314;3.08x</small></td>
    <td><code>████████████████</code> <br> <small><b>15.18 Gbps</b> &#128314;3.09x</small></td>
    <td><code>████████████████</code> <br> <small><b>7.35 Gbps</b> &#128314;3.61x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>22.18 Gbps</b> &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>20.81 Gbps </small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.57 Gbps </small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>22.12 Gbps &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small><b>22.08 Gbps</b> &#128314;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>8.31 Gbps</b> &#128314;2.32x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>51.63 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>162 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>230 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>8.65 Mbps &#128315;5.97x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.79 Mbps &#128315;8.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>22.5 Mbps &#128315;10.22x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>591.18K/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>272.95K/s &#128315;2.17x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>592.15K/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>270.44K/s &#128315;2.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.59M/s &#128315;2.23x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.97M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.76M/s &#128315;1.68x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.11M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>134.35K/s &#128315;8.26x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>7.96M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.24M/s &#128315;3.56x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.92M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.27M/s &#128315;2.3x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.13 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.97 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>71.35 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2418.06 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.49 ms &#128315;2.2x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>25.52 ms &#128315;1.97x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>129.98 ms &#128315;1.82x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.74 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>202.93 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1638.88 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.17 ms &#128315;1.34x</small></td>
    <td><code>████████████░░░░</code> <br> <small>16.87 ms &#128315;1.32x</small></td>
    <td><code>████████████░░░░</code> <br> <small>268.52 ms &#128315;1.32x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>0.5 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.25 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>104.28 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1254.31 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.23 ms &#128315;4.42x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>66.76 ms &#128315;10.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1114.07 ms &#128315;10.68x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>0.71 ms &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>21.18 ms &#128315;3.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>351.46 ms &#128315;3.37x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.42 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.79 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>212.46 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2395.3 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.59 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>209.77 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2379.75 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.35 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.59 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>210.09 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2385.19 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>11.05 ms &#128315;4.7x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>47 ms &#128315;2.83x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>569.24 ms &#128315;2.71x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.66 ms &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>33.81 ms &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>426.86 ms &#128315;2.03x</small></td>
    <td>-</td>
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
