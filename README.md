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

### Hash Functions

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>5MB message</th>
    <th>1KB message</th>
    <th>10B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>290 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████████░░░░░░░░</code> <br> <small>915 Mbps &#128315;1.88x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>864 Mbps &#128315;1.89x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>169 Mbps &#128315;1.72x</small></td>
  </tr>
  <tr>
    <td rowspan="4">MD5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.35 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>236 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.36 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.29 Gbps &#128315;1.05x</small></td>
    <td><code>███████████████░</code> <br> <small>228 Mbps &#128315;1.04x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██████████░░░░░░</code> <br> <small>920 Mbps &#128315;1.58x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>929 Mbps &#128315;1.45x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>78.66 Mbps &#128315;3x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████████░░░░░░░</code> <br> <small>775 Mbps &#128315;1.88x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>729 Mbps &#128315;1.85x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>141 Mbps &#128315;1.68x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.1 Gbps</b> &#127775;</small></td>
    <td><code>████████████░░░░</code> <br> <small>44.14 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps &#128315;1.08x</small></td>
    <td><code>████████████████</code> <br> <small>1.1 Gbps &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small><b>58.31 Mbps</b> &#128314;1.32x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██████████░░░░░░</code> <br> <small>913 Mbps &#128315;1.59x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>681 Mbps &#128315;1.61x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>20.71 Mbps &#128315;2.13x</small></td>
  </tr>
  <tr>
    <td rowspan="4">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>155 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>1.12 Gbps &#128315;1.14x</small></td>
    <td><code>███████████████░</code> <br> <small>1.07 Gbps &#128315;1.08x</small></td>
    <td><code>████████████████</code> <br> <small><b>172 Mbps</b> &#128314;1.11x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>502 Mbps &#128315;2.53x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>472 Mbps &#128315;2.47x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>76.54 Mbps &#128315;2.03x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>544 Mbps &#128315;2.34x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>534 Mbps &#128315;2.18x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>56.57 Mbps &#128315;2.74x</small></td>
  </tr>
  <tr>
    <td rowspan="2">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>804 Mbps </small></td>
    <td><code>█████████████░░░</code> <br> <small>21.87 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>1.13 Gbps &#128315;1.13x</small></td>
    <td><code>████████████████</code> <br> <small><b>818 Mbps</b> &#128314;1.02x</small></td>
    <td><code>████████████████</code> <br> <small><b>26.98 Mbps</b> &#128314;1.23x</small></td>
  </tr>
  <tr>
    <td rowspan="4">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>934 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small>126 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>932 Mbps &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>878 Mbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>128 Mbps</b> &#128314;1.01x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>224 Mbps &#128315;4.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>231 Mbps &#128315;4.04x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>31.13 Mbps &#128315;4.05x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>233 Mbps &#128315;4.39x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>222 Mbps &#128315;4.2x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>37.18 Mbps &#128315;3.39x</small></td>
  </tr>
  <tr>
    <td rowspan="4">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>945 Mbps</b> &#127775;</small></td>
    <td><code>███████████████░</code> <br> <small>124 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>929 Mbps &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>891 Mbps &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small><b>129 Mbps</b> &#128314;1.04x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>239 Mbps &#128315;4.26x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>234 Mbps &#128315;4.04x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>30.82 Mbps &#128315;4.03x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>237 Mbps &#128315;4.31x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>220 Mbps &#128315;4.3x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>36.1 Mbps &#128315;3.44x</small></td>
  </tr>
  <tr>
    <td rowspan="2">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>652 Mbps</b> &#127775;</small></td>
    <td><code>██████████████░░</code> <br> <small>17.89 Mbps </small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>943 Mbps &#128315;1.09x</small></td>
    <td><code>████████████████</code> <br> <small>649 Mbps &#128315;1x</small></td>
    <td><code>████████████████</code> <br> <small><b>20.79 Mbps</b> &#128314;1.16x</small></td>
  </tr>
  <tr>
    <td rowspan="4">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>107 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>654 Mbps &#128315;3x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>565 Mbps &#128315;2.9x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>48.35 Mbps &#128315;2.22x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>175 Mbps &#128315;11.26x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>166 Mbps &#128315;9.85x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>14.86 Mbps &#128315;7.23x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.87 Mbps &#128315;37.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.78 Mbps &#128315;35.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.98 Mbps &#128315;26.98x</small></td>
  </tr>
  <tr>
    <td rowspan="4">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>108 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>638 Mbps &#128315;3.06x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>561 Mbps &#128315;2.93x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>47.21 Mbps &#128315;2.29x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>168 Mbps &#128315;11.62x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps &#128315;10.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15 Mbps &#128315;7.2x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.45 Mbps &#128315;37.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>46.35 Mbps &#128315;35.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.9 Mbps &#128315;27.68x</small></td>
  </tr>
  <tr>
    <td rowspan="2">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>948 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>33.09 Mbps &#128315;30.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.38 Mbps &#128315;32.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.25 Mbps &#128315;56.26x</small></td>
  </tr>
  <tr>
    <td rowspan="2">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>936 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.04 Mbps &#128315;33.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>29.19 Mbps &#128315;32.08x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.25 Mbps &#128315;55.97x</small></td>
  </tr>
  <tr>
    <td rowspan="2">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>109 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.66 Mbps &#128315;82.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.29 Mbps &#128315;69.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.25 Mbps &#128315;48.21x</small></td>
  </tr>
  <tr>
    <td rowspan="2">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.64 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>108 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>16.29 Mbps &#128315;119.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>15.27 Mbps &#128315;107.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.27 Mbps &#128315;47.74x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>203 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>478 Mbps &#128315;2.89x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>448 Mbps &#128315;2.87x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>80.7 Mbps &#128315;2.52x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>734 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>700 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>110 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>████████░░░░░░░░</code> <br> <small>366 Mbps &#128315;2.01x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>358 Mbps &#128315;1.96x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>45.18 Mbps &#128315;2.44x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>333 Mbps &#128315;2.2x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>316 Mbps &#128315;2.21x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>54.44 Mbps &#128315;2.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>217 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>471 Mbps &#128315;3.31x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>436 Mbps &#128315;3.3x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>76.01 Mbps &#128315;2.86x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>708 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>679 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>107 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████████░░░░░░░░</code> <br> <small>337 Mbps &#128315;2.1x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>318 Mbps &#128315;2.14x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>52.8 Mbps &#128315;2.02x</small></td>
  </tr>
  <tr>
    <td>BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.65 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>180 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>120 Mbps &#128315;17.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>119 Mbps &#128315;17.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>9.25 Mbps &#128315;19.5x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.61 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.48 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>680 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.29 Gbps &#128315;3.57x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.24 Gbps &#128315;3.62x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>349 Mbps &#128315;1.95x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.63 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>855 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.53 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.05 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>699 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.23 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>77.31 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.43 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>76.51 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>955 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>885 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>245 Mbps &#128315;3.89x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>228 Mbps &#128315;3.88x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>37.45 Mbps &#128315;3.8x</small></td>
  </tr>
</tbody>
</table>

### Key Derivators

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>little</th>
    <th>moderate</th>
    <th>good</th>
    <th>strong</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td>scrypt</td>
    <td>1.02 ms</td>
    <td>11.11 ms</td>
    <td>61.04 ms</td>
    <td>2007.44 ms</td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td>2.63 ms</td>
    <td>20.57 ms</td>
    <td>328.42 ms</td>
    <td>2606.94 ms</td>
  </tr>
  <tr>
    <td>pbkdf2</td>
    <td>0.43 ms</td>
    <td>13.96 ms</td>
    <td>232.34 ms</td>
    <td>2809.76 ms</td>
  </tr>
  <tr>
    <td>argon2i</td>
    <td>2.13 ms</td>
    <td>14.69 ms</td>
    <td>193.6 ms</td>
    <td>2070.51 ms</td>
  </tr>
  <tr>
    <td>argon2d</td>
    <td>2.03 ms</td>
    <td>14.54 ms</td>
    <td>191.72 ms</td>
    <td>2069.29 ms</td>
  </tr>
  <tr>
    <td>argon2id</td>
    <td>2.05 ms</td>
    <td>14.52 ms</td>
    <td>191.36 ms</td>
    <td>2063.43 ms</td>
  </tr>
</tbody>
</table>

> All benchmarks are done on 36GB _Apple M3 Pro_ using compiled _exe_
>
> Dart SDK version: 3.12.2 (stable) (Tue Jun 9 01:11:39 2026 -0700) on "macos_arm64"

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/hashlib](https://github.com/bitanon/hashlib).
