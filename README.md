<h1 align="center">
  <img src="https://raw.githubusercontent.com/bitanon/hashlib/main/brand/icon.png" width="128" alt="The hashlib logo: a green hash sign, woven over and under around an amber dot"><br>
  hashlib
</h1>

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
  <b>
    <a href="https://bitanon.dev/hashlib/">Website</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/hashlib/guides/">Guides</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/hashlib/benchmarks/">Benchmarks</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/hashlib/api/">API</a> &nbsp;|&nbsp;
    <a href="https://bitanon.dev/hashlib/changelog/">Changelog</a>
  </b>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/bitanon/hashlib/main/screenshots/showcase.png" alt="The output of example/showcase_example.dart in a terminal: SHA-256, SHA3-256, BLAKE3, XXH3 and CRC-32 of the same text; an HMAC tag and its check; an Argon2id password hash checked with the right and a wrong password; an HKDF key, an RFC 4226 HOTP code and a name-based UUID" width="900">
  <br>
  <sub>The output of <a href="https://github.com/bitanon/hashlib/blob/main/example/showcase_example.dart"><code>example/showcase_example.dart</code></a>, as printed.</sub>
</p>

A pure-Dart library of hash functions and the tools built on them: checksums,
MACs, password hashing and key derivation, one-time passwords, and secure
random. Its only dependency is `convertlib`.

`hashlib` is the middle layer of a three-package family:

<p align="center">
  <a href="https://pub.dev/packages/convertlib"><img src="https://img.shields.io/badge/convertlib-b45309?style=for-the-badge&amp;logo=dart" alt="convertlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/hashlib"><img src="https://img.shields.io/badge/hashlib-15803d?style=for-the-badge&amp;logo=dart" alt="hashlib"></a>
  &rarr;
  <a href="https://pub.dev/packages/cipherlib"><img src="https://img.shields.io/badge/cipherlib-6d5ce7?style=for-the-badge&amp;logo=dart" alt="cipherlib"></a>
</p>

`convertlib` handles encodings such as hex and Base64, and `cipherlib` handles
encryption. Nearly everything in `hashlib` is a hash or is built on one: HMAC
is a keyed hash; Argon2, scrypt, bcrypt and PBKDF2 are password hashes; HKDF,
HOTP and TOTP are built on HMAC.

## ✨ Highlights

|     | Feature                          | What you get                                                                                                                                                                 |
| :-: | -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 🔋  | **Batteries included**           | Fourteen hash families, CRC and Adler-32 checksums, MACs, password hashing (Argon2, scrypt, bcrypt, PBKDF2), HKDF, HOTP/TOTP, secure random and UUIDs.                       |
| 🧪  | **Tested against the standards** | Checked against official test vectors, and most algorithms byte for byte against other Dart packages, on the VM, Node.js and WASM. See [testing](#-testing-and-reliability). |
| ⚡  | **Fast**                         | Fastest in every row of the [benchmarks](#-benchmarks), against `crypto`, `PointyCastle`, `cryptography`, `hash` and seven other packages.                                   |
| 🌍  | **Runs on every Dart platform**  | Pure Dart with no native code or FFI, so the same code runs on the VM, Flutter mobile and desktop, and the web (dart2js and dart2wasm).                                      |
| 🧹  | **Secrets wiped after use**      | Password hashes, MACs, HKDF and OTPs zero their working memory and key copies before they return. `dispose()` clears the key an object still holds.                          |
| 🍃  | **Tiny memory footprint**        | Importing costs nothing: your app holds only the algorithms it calls, and each call frees its working memory when it returns. See [memory](#-memory-footprint).              |

## 📦 Install

```sh
dart pub add hashlib
```

One import gives every algorithm:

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

The full API reference is on [pub.dev][api].

## 🧭 Which tool do I need?

A hash turns any input (text, a file, bytes) into a short, fixed-size
fingerprint. Each job needs its own kind:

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

Three rules of thumb:

- **Never store a password as a plain hash,** not even `sha256`. Use a KDF
  such as `argon2id`: it is slow on purpose, which makes guessing passwords
  expensive.
- **Checksums are not security.** `crc32`, `adler32`, the xxHash family and
  `rapidhash` are fast but trivial to forge. Use them against accidents,
  never against an attacker.
- **Unsure which cryptographic hash?** `sha256` is the safe default;
  `blake2b256` is faster. Avoid `md5` and `sha1` for anything security
  related.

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
[Usage](#-usage) section below shows one short recipe per task, and
[`example/showcase_example.dart`][showcase-example] prints the tour in the
picture above.

## 📚 Guides

Start with the first three, then pick the task at hand. The
[guide index][guide-index] says what each one covers, and the
[API reference][api] groups every symbol under the same topics.

| Section     | Guides                                                                                                                                                                                                                                             |
| ----------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Get started | [Getting started][getting-started] · [Choosing an algorithm][choosing-an-algorithm] · [Hashing data][hashing]                                                                                                                                      |
| How-to      | [Storing passwords][passwords] · [Message authentication][macs] · [Deriving keys][key-derivation] · [One-time passwords][one-time-passwords] · [Random values and UUIDs][random-and-uuid] · [Checksums and fast hashes][checksums-and-fast-hashes] |
| Advanced    | [Secrets in memory][secrets-and-memory] · [Performance and platforms][performance-and-platforms] · [Building on hashlib][building-on-hashlib]                                                                                                      |
| Contributor | [Architecture][architecture] · [Contributing][contributing] · [Testing][testing] · [Benchmarking][benchmarking]                                                                                                                                    |
| Reference   | [Vocabulary][vocabulary]                                                                                                                                                                                                                           |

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
| BLAKE2b   | `blake2b160`, `blake2b256`, `blake2b384`, `blake2b512`             |       [RFC-7693]       |
| BLAKE2s   | `blake2s128`, `blake2s160`, `blake2s224`, `blake2s256`             |       [RFC-7693]       |
| BLAKE3    | `Blake3`, `blake3`, `blake3sum`, `#.of`, `#.deriveKey`             |        [BLAKE3]        |
| RIPEMD    | `ripemd128`, `ripemd160`, `ripemd256`, `ripemd320`                 | [ISO/IEC 10118-3:2018] |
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

| Algorithm | Available methods                                                |          Source          |
| --------- | ---------------------------------------------------------------- | :----------------------: |
| Argon2    | `Argon2`, `argon2d`, `argon2i`, `argon2id`, `argon2Verify`       |        [RFC-9106]        |
| PBKDF2    | `PBKDF2`, `pbkdf2`, `#.pbkdf2`                                   |        [RFC-8018]        |
| HKDF      | `HKDF`, `hkdf`, `#.hkdf`                                         |        [RFC-5869]        |
| scrypt    | `Scrypt`, `scrypt`                                               |        [RFC-7914]        |
| bcrypt    | `Bcrypt`, `bcrypt`, `bcryptSalt`, `bcryptVerify`, `bcryptDigest` | [Wikipedia][bcrypt-wiki] |

### 🏷️ Message authentication codes (MAC)

| Algorithm | Available methods                      |   Source   |
| --------- | -------------------------------------- | :--------: |
| HMAC      | `HMAC`, `#.hmac`                       | [RFC-2104] |
| BLAKE2    | `Blake2bMAC`, `Blake2sMAC`, `#.mac`    | [RFC-7693] |
| BLAKE3    | `Blake3MAC`, `blake3.mac`              |  [BLAKE3]  |
| Poly1305  | `Poly1305`, `poly1305`, `poly1305auth` | [RFC-8439] |

### 📱 One-time passwords (2FA)

| Algorithm | Available methods |   Source   |
| --------- | ----------------- | :--------: |
| HOTP      | `HOTP`            | [RFC-4226] |
| TOTP      | `TOTP`            | [RFC-6238] |

### ✅ Checksums

| Algorithm | Available methods         |       Source       |
| --------- | ------------------------- | :----------------: |
| CRC       | `crc16`, `crc32`, `crc64` |  [Wikipedia][crc]  |
| Adler-32  | `adler32`                 | [Wikipedia][adler] |

### 🎲 Random and UUID

The `random` library provides random number generators through `HashlibRandom`
(`secure`, `system`, `keccak`, `sha256`, `md5`, `xxh64`, `sm3`), plus helpers
like `randomBytes`, `randomNumbers`, and `randomString`. UUID versions v1, v3,
v4, v5, v6, v7, and v8 are available through `uuid`.

Only `secure`, the default of every helper, is cryptographically secure. The
other generators are deterministic, for tests and simulations: never use them
for keys, salts, nonces, tokens or passwords. A UUID is an ID, not a secret.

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
- **Secrets are zeroed after use.** Password hashes, MACs, HKDF and OTPs
  zero their working memory and their own copies of keys and passwords
  before they return. An object that keeps a key (a MAC from `by(key)`,
  `HOTP`, `TOTP`, `Argon2`) holds its own copy: call `dispose()` when you
  are done with it. Plain hashes do not wipe, so hash a secret through
  `createSink()` and `dispose()` the sink. A `String` and copies the garbage
  collector made cannot be zeroed. See
  [Secrets in memory][secrets-and-memory].
- **Runtime timing.** Pure-Dart execution (JIT, AOT, dart2js) is not
  guaranteed to run in constant time; weigh the deployment environment
  before relying on it in side-channel-sensitive settings. Hashes that index
  tables with their data (MD2, Whirlpool, Streebog) are not hardened against
  cache timing, and Argon2d reads memory at addresses that depend on the
  password.

[SECURITY.md](SECURITY.md) describes the security model and how to report a
vulnerability privately.

## 🧪 Testing and reliability

**Over 1,000 tests in nearly 100 files** run on every change and before each
release, on **three platforms: the Dart VM, Node.js and Chrome (WASM)**. Every
algorithm is checked in several independent ways:

- **Official known-answer vectors.** Digests are pinned against the published
  test vectors of the relevant standard (RFCs, FIPS/NIST publications) and of
  each algorithm's reference implementation. Expected values are never
  invented; each vector cites its source in the test file.
- **Differential cross-validation.** For every algorithm that a mature,
  independent Dart package also implements, the output is compared byte for
  byte against [`crypto`][crypto], [`pointycastle`][pointycastle],
  [`cryptography`][cryptography] and single-algorithm packages (`argon2`,
  `bcrypt`, `sha3`, `xxh3`, `archive`, `otp`, `uuid`) over random inputs of
  many lengths. This covers MD2, MD4, MD5, SHA-1, the SHA-2 family, SHA-3 and
  SHAKE, Keccak, RIPEMD, BLAKE2b, BLAKE2s, SM3, Whirlpool, XXH3, CRC-32,
  CRC-64, Adler-32, HMAC, Poly1305, HKDF, PBKDF2, scrypt, Argon2, bcrypt,
  HOTP/TOTP and UUIDs. A subtle divergence in padding, endianness, or a block
  boundary would fail these tests even if it slipped past a fixed vector.
- **Boundary and edge coverage.** Inputs are exercised at the empty string,
  single bytes, and lengths straddling each algorithm's internal block or
  rate size (`block - 1`, `block`, `block + 1`, and multi-block messages):
  the exact places where length-encoding and padding bugs hide.
- **Streaming equals one-shot.** Chunked and streamed input and the
  incremental `Sink` API (including `reset()`, a second `close()`, and use
  after close) are verified to produce the same digests as the one-shot
  path.
- **Secrets zeroed.** Tests check that `dispose()` zeroes the buffers, state
  and key copies it owns, and that a disposed object throws instead of
  working on with zeros.
- **Argument validation.** Invalid key, salt, digest, and parameter lengths are
  asserted to throw typed errors rather than silently producing weak output.

The tests show that each algorithm computes what its standard defines; they
cannot pick the algorithm for you. The [Security notes](#-security-notes)
say which primitive fits which threat (a KDF for passwords, a cryptographic
hash rather than a checksum against an attacker), and that pure-Dart
execution makes no hard constant-time guarantee.

To run them locally:

```sh
dart test              # vm, node, and chrome
dart test -p vm        # fast, VM-only iteration
```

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
a table of 0.5 to 2 KiB for each instance. CRC-16, CRC-32, Whirlpool and
Streebog build their lookup tables on first use and keep them (4, 8, 16 and
16 KiB). CRC-64 does so with the `xz` and `goEcma` presets only, taking
16 KiB on its first call and 16 KiB more on its first input of 64 bytes or
more.

**Password hashes need working memory while they run.** They zero it before
they return:

| Algorithm | Working memory              | Built-in security presets                                  |
| --------- | --------------------------- | ---------------------------------------------------------- |
| Argon2    | `memorySizeKB` KiB          | `owasp` 46 MiB <br/> `good` 64 MiB <br/> `strong` 2 GiB    |
| scrypt    | about 128 × `N` × `r` bytes | `good` 16 MiB <br/> `owasp` 128 MiB <br/> `strong` 256 MiB |
| bcrypt    | about 4 KiB at any cost     |                                                            |

## 🍳 Usage

One short snippet per task follows. Every algorithm in the tables above
takes the same calls, and the [example][example-folder] folder holds full
programs you can run.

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

### Derive keys from a secret

Turn one strong secret, such as a random key or the result of a key
exchange, into separate keys. A different `info` gives an unrelated key:

```dart
final encKey = hkdf(secret, info: toUtf8('enc'), keyLength: 32); // HKDF-SHA256
final macKey = hkdf(secret, info: toUtf8('mac'), keyLength: 32);

// BLAKE3 has a key derivation of its own, named by a fixed context string
final sessionKey =
    blake3.deriveKey('example.com 2026-12 session keys').convert(secret);
```

For a password, use a password hash instead, as above.

### Output of any length

SHAKE and BLAKE3 give as many bytes as you ask for:

```dart
shake256.of(64).convert(seed); // 64 bytes
blake3.of(100).string('Happy Hashing!'); // 100 bytes
```

### Fast checksum for accidental corruption

Cheap integrity checks against bit-rot and transfer errors, not attackers:

```dart
crc32code('Happy Hashing!');   // => 3003384410 (an int)
adler32code('Happy Hashing!'); // another fast, non-secure checksum
crc32.codeBytes(bytes);        // the int of a byte list, without a digest
```

Each format names its own CRC variant. Pass its preset to get the others:

```dart
CRC32(CRC32Params.castagnoli).code('123456789'); // CRC-32C: 0xe3069283
CRC16(CRC16Params.modbus).code('123456789');     // 0x4b37
```

### One-time passwords (2FA)

```dart
import 'package:hashlib/random.dart'; // for randomBytes

final secret = randomBytes(20); // a new 160-bit secret for each user

TOTP(secret).value();                  // 6-digit code, rotates every 30 seconds
HOTP(secret, counter: counter).value(); // counter-based code (counter is bytes)

final totp = TOTP(secret, label: 'alice@example.com', issuer: 'Example');
final nextAt = DateTime.now().add(totp.period);
totp.valueStringAt(nextAt); // code for a supplied time, with leading zeros
totp.verify(int.parse(userInput));      // true within +/- 1 period of drift
totp.uri; // otpauth://totp/Example:alice@example.com?secret=... (for a QR code)
totp.dispose(); // done: zero its copy of the secret and stop its stream
```

`verify` checks validity only. To [prevent replay][otp-replay], the server
must remember every accepted code for each authenticator until it leaves
the window. Atomically reject duplicates and record new uses before
granting access. Keep codes at 6 digits or more and secrets at 16 bytes or
more (RFC 4226).

### Secure random values and UUIDs

```dart
import 'package:hashlib/codecs.dart'; // for toHex
import 'package:hashlib/random.dart';

randomBytes(16);          // 16 cryptographically secure bytes, such as a salt
toHex(randomBytes(16));   // the same, as a hex string
// a random text token of letters and digits
randomString(32, lower: true, upper: true, numeric: true);
uuid.v4();                // a random ID, not a secret (v1/v3/v5/v6/v7/v8 too)
uuid.v7();                // time first: new IDs sort after old ones
// the same name gives the same ID, every time
uuid.v5(namespace: Namespace.url.value, name: 'https://bitanon.dev');
// => a8f93a3d-a8ea-5d53-a0b5-f76b367adbe1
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
    <th>2 MiB message</th>
    <th>1 KiB message</th>
    <th>10 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="4">MD5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>841 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>706 MB/s</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.2 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>485 MB/s ±1.5% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>428 MB/s ±2.7% &#128315;1.65x</small></td>
    <td><code>████████████░░░░</code> <br> <small>44.7 MB/s ±3.1% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.3 MB/s ±2.8% &#128315;16.07x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>67.6 MB/s ±2.1% &#128315;10.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.11 MB/s ±2.6% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>90.4 MB/s ±3.9% &#128315;9.3x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>84.4 MB/s ±2.6% &#128315;8.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>13.2 MB/s ±2.7% &#128315;4.48x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>846 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>532 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.7 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>489 MB/s ±0.2% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>343 MB/s ±2% &#128315;1.55x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.1 MB/s ±4.9% &#128315;1.22x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.7 MB/s ±0.5% &#128315;16.05x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>54.3 MB/s ±2% &#128315;9.79x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.03 MB/s ±3.1% &#128315;7.25x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>250 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.3 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.2% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>170 MB/s ±1.4% &#128315;1.48x</small></td>
    <td><code>█████████████░░░</code> <br> <small>21.1 MB/s ±2% &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>55.4 MB/s ±2.8% &#128315;5.08x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>50.8 MB/s ±2.1% &#128315;4.93x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>5.93 MB/s ±2% &#128315;4.42x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>35.8 MB/s ±0.5% &#128315;7.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>40.5 MB/s ±1.8% &#128315;6.18x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>5.32 MB/s ±2.3% &#128315;4.93x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.3% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>169 MB/s ±1.2% &#128315;1.48x</small></td>
    <td><code>█████████████░░░</code> <br> <small>21.1 MB/s ±2.7% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>168 MB/s</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.44 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.3% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>118 MB/s ±3% &#128315;1.43x</small></td>
    <td><code>████████████░░░░</code> <br> <small>3.41 MB/s ±2.3% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.2% &#128315;1.51x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>104 MB/s ±1.9% &#128315;1.61x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.39 MB/s ±1.7% &#128315;1.86x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>211 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>183 MB/s ±0.4% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>164 MB/s ±1.1% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>18.9 MB/s ±2.7% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.1 MB/s ±1.4% &#128315;9.99x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.5 MB/s ±3.3% &#128315;8.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±2.7% &#128315;6.71x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.6 MB/s ±2.4% &#128315;8.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.2% &#128315;8.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±3.9% &#128315;6.71x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>99.4 MB/s ±0.4% &#128315;2.12x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>93.1 MB/s ±0.3% &#128315;2.06x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.7 MB/s ±2.2% &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>210 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>193 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21.1 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>182 MB/s ±1.8% &#128315;1.16x</small></td>
    <td><code>██████████████░░</code> <br> <small>165 MB/s ±1.8% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>19 MB/s ±2.6% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.3 MB/s ±1.6% &#128315;9.9x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.9% &#128315;8.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.19 MB/s ±1.9% &#128315;6.62x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±2.5% &#128315;9.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.5% &#128315;8.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.16 MB/s ±2.4% &#128315;6.67x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>99.6 MB/s ±0.5% &#128315;2.11x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>93.9 MB/s ±0.4% &#128315;2.05x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.8 MB/s ±2.3% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>212 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>129 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>183 MB/s ±0.5% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>114 MB/s ±4.8% &#128315;1.13x</small></td>
    <td><code>███████████████░</code> <br> <small>3.21 MB/s ±2.3% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>95.2 MB/s ±1% &#128315;2.22x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>65.2 MB/s ±0.9% &#128315;1.98x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.86 MB/s ±3.1% &#128315;1.87x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>336 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>270 MB/s</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.3% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.1 MB/s ±1.8% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.6 MB/s ±0.3% &#128315;19.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.7 MB/s ±2.9% &#128315;13.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±1.7% &#128315;9.75x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.73 MB/s ±2.5% &#128315;58.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5 MB/s ±3.3% &#128315;53.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>421 kB/s ±3.1% &#128315;36.69x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.7% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>█████████████░░░</code> <br> <small>13 MB/s ±1.9% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>270 MB/s</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.2 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±1.4% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>210 MB/s ±2.2% &#128315;1.28x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.8 MB/s ±1.9% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.5 MB/s ±1.6% &#128315;19.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.7 MB/s ±2.1% &#128315;13.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±2.1% &#128315;9.56x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.2% &#128315;58.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.99 MB/s ±3.1% &#128315;54.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>421 kB/s ±2.9% &#128315;36x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>257 MB/s ±1.7% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>210 MB/s ±2.4% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.8 MB/s ±1.3% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>333 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>182 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.02 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±2% &#128315;1.3x</small></td>
    <td><code>█████████████░░░</code> <br> <small>150 MB/s ±2.5% &#128315;1.21x</small></td>
    <td><code>███████████████░</code> <br> <small>3.68 MB/s ±2.1% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±1.9% &#128315;1.3x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>102 MB/s ±4.7% &#128315;1.79x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.69 MB/s ±9.4% &#128315;2.38x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>271 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>255 MB/s ±1.8% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.2 MB/s ±2.4% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.1% &#128315;57.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.49 MB/s ±3.3% &#128315;60.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>216 kB/s ±3.7% &#128315;71.61x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>271 MB/s</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±2.1% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±4.6% &#128315;1.29x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.2 MB/s ±2.4% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.2% &#128315;57.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.48 MB/s ±3.4% &#128315;60.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>216 kB/s ±3.2% &#128315;71.57x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>294 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.51 MB/s ±2.8% &#128315;83.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±3% &#128315;81.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.9% &#128315;74.41x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.8% &#128315;12.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.5 MB/s ±1.8% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.7% &#128315;7.07x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>279 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.33 MB/s ±2.5% &#128315;83.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±2.6% &#128315;81.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.87x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.4 MB/s ±1.7% &#128315;11.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.8% &#128315;11.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±3% &#128315;7.09x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>216 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>209 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.7% &#128315;84.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.51 MB/s ±2.9% &#128315;83.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 kB/s ±2.9% &#128315;74.57x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.9 MB/s ±1.7% &#128315;10.86x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.6 MB/s ±1.8% &#128315;10.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.56 MB/s ±3.1% &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 MB/s ±3% &#128315;85.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.68 MB/s ±2.9% &#128315;84.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±3% &#128315;74.47x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.5 MB/s ±1.7% &#128315;9.76x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>14.9 MB/s ±1.5% &#128315;9.52x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.3% &#128315;6.99x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>341 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>286 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.8 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.11 MB/s ±2.7% &#128315;83.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.58 MB/s ±2.6% &#128315;80.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.8% &#128315;69.3x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.3 MB/s ±1.8% &#128315;12.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.7% &#128315;11.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.9% &#128315;6.6x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>279 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>252 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.8 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.33 MB/s ±3.8% &#128315;83.76x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±3% &#128315;80.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±3.1% &#128315;65.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±1.8% &#128315;11.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.5% &#128315;11.24x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.54 MB/s ±2.4% &#128315;6.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>294 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>256 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.52 MB/s ±2.7% &#128315;83.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±2.9% &#128315;81.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.46x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.9% &#128315;12.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.6% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.56 MB/s ±3% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>280 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.34 MB/s ±3% &#128315;83.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±3.1% &#128315;81.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.6% &#128315;74.09x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.4 MB/s ±1.8% &#128315;11.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.5 MB/s ±1.6% &#128315;11.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.54 MB/s ±2.4% &#128315;7.04x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>216 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>209 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.8% &#128315;84.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.51 MB/s ±2.8% &#128315;83.27x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 kB/s ±2.8% &#128315;74.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.9 MB/s ±1.7% &#128315;10.85x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.6 MB/s ±1.6% &#128315;10.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.57 MB/s ±2.8% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 MB/s ±2.6% &#128315;85.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.68 MB/s ±2.8% &#128315;84.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.51x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.5 MB/s ±1.7% &#128315;9.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>14.9 MB/s ±1.6% &#128315;9.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.5% &#128315;6.98x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>324 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>293 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.7 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>53.5 MB/s ±2.3% &#128315;6.04x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>50.2 MB/s ±2.3% &#128315;5.83x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.95 MB/s ±2.5% &#128315;3.86x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>96.9 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.2 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.4 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.6 MB/s ±1.6% &#128315;3.39x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>31.5 MB/s ±2% &#128315;2.86x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.48 MB/s ±1.6% &#128315;2.77x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>30.1 MB/s ±2.8% &#128315;3.22x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.2 MB/s ±2.3% &#128315;3.2x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.35 MB/s ±3.8% &#128315;2.85x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>373 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.1 MB/s</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>53.7 MB/s ±2.1% &#128315;6.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>50.1 MB/s ±1.7% &#128315;6.63x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.82 MB/s ±1.9% &#128315;4.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>98 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.8 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.2 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>30.2 MB/s ±2.6% &#128315;3.25x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.2 MB/s ±2.5% &#128315;3.22x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.33 MB/s ±1.8% &#128315;2.81x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>298 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>286 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.8 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>145 MB/s ±1.8% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>142 MB/s ±2% &#128315;2.01x</small></td>
    <td><code>█████████████░░░</code> <br> <small>22.2 MB/s ±2.4% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>635 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>582 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.1 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.7 MB/s ±2% &#128315;46.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.5 MB/s ±1.7% &#128315;43.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.01 MB/s ±2.7% &#128315;23.81x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>188 MB/s ±1.6% &#128315;3.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>182 MB/s ±1.4% &#128315;3.2x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>13.8 MB/s ±2% &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>314 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>301 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.2 MB/s</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>847 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>751 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.9 MB/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>171 MB/s ±1.8% &#128315;4.97x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>166 MB/s ±2.1% &#128315;4.52x</small></td>
    <td><code>█████████████░░░</code> <br> <small>48 MB/s ±4.2% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>74.1 MB/s ±1.5% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>71.8 MB/s ±1.4% &#128315;10.45x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>16.7 MB/s ±2.1% &#128315;3.58x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.17 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 GB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.18 GB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.95 GB/s</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 MB/s</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.94 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.06 GB/s</b> ±4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>781 MB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>3.27 GB/s ±1.5% &#128315;3.04x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.83 GB/s ±2.3% &#128315;1.44x</small></td>
    <td><code>█████████████░░░</code> <br> <small>651 MB/s ±4.6% &#128315;1.2x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.94 GB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 GB/s</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>400 MB/s</b> ±3.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.65 GB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.07 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>175 MB/s</b> ±4.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>128 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.3 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±2.2% &#128315;5.48x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>21.9 MB/s ±1.9% &#128315;5.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>3.48 MB/s ±2.2% &#128315;4.39x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>73.7 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.5 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>73.5 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.58 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>159 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.3 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.63 MB/s ±1.5% &#128315;18.46x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.02 MB/s ±1.7% &#128315;18.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.14 MB/s ±1.3% &#128315;15.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>11.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.1 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.57 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.5 kB/s ±4.5% &#128315;182.93x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>7.46 MB/s ±2.5% &#128315;1.49x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.42 MB/s ±2.5% &#128315;1.48x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>543 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>473 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>43.5 MB/s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>102 MB/s ±2.6% &#128315;5.3x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>95.5 MB/s ±2.3% &#128315;4.96x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>15.3 MB/s ±2.8% &#128315;2.85x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.23 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.22 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 GB/s</b> ±3.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.62 GB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.07 GB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>█████████████░░░</code> <br> <small>4.6 GB/s ±2.2% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.86 GB/s ±2.6% &#128315;1.6x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>708 MB/s ±2% &#128315;1.51x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.08 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.03 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.04 GB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>2.06 GB/s ±2.7% &#128315;1.5x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.05 GB/s ±1.7% &#128315;1.47x</small></td>
    <td><code>███████████████░</code> <br> <small>1.01 GB/s ±3.3% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.38 GB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.32 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.58 GB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>2.99 GB/s ±2.3% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.98 GB/s ±1.7% &#128315;1.45x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.17 GB/s ±1.8% &#128315;1.34x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** crypto 1.28x slower (36 cells) · hash 8.49x slower (24 cells) · PointyCastle 21.41x slower (84 cells) · cryptography 1.94x slower (33 cells) · sha3 9.5x slower (30 cells) · archive 1.39x slower (9 cells)

### Key Expansion

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>32 B key</th>
    <th>256 B key</th>
    <th>7.97 KiB key</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HKDF-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.74 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21.8 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.3 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.08 MB/s ±1.5% &#128315;6.27x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.34 MB/s ±1.5% &#128315;9.29x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.79 MB/s ±1.6% &#128315;11.25x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>603 kops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>296 kops/s ±2.6% &#128315;2.04x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>601 kops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>293 kops/s ±2.2% &#128315;2.05x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19.9 Mops/s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>9.4 Mops/s ±0.9% &#128315;2.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.4 Mops/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████████████</code> <br> <small>3.34 Mops/s ±1.4% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.5 Mops/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>413 kops/s ±3.5% &#128315;3.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19 Mops/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.89 Mops/s ±0.3% &#128315;4.88x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.84 Mops/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.96 Mops/s ±2.3% &#128315;1.96x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** otp 2.05x slower (2 cells) · uuid 2.37x slower (5 cells)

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
    <td><code>████████████████</code> <br> <small><b>960.22 µs</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.97 ms</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.04 ms</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.31 ms ±2.3% &#128315;2.41x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>23.82 ms ±1.9% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>118.81 ms ±2.8% &#128315;1.91x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.48 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.6 ms</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>184.64 ms</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.01 ms ±2% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.67 ms ±2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>249.08 ms ±2.1% &#128315;1.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>478.07 µs</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.68 ms</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>93.64 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.11 s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.28 ms ±1.8% &#128315;4.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>67.97 ms ±1.7% &#128315;11.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.13 s ±1.4% &#128315;12.1x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>664.97 µs ±2.2% &#128315;1.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.73 ms ±2.2% &#128315;3.48x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>327.32 ms ±3.3% &#128315;3.5x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.11 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.54 ms</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176.21 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.28 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>173.63 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.1 s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.03 ms</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.38 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176.09 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.14 ms ±0.3% &#128315;5x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>42.7 ms ±0.4% &#128315;3.19x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>526.2 ms ±1.5% &#128315;2.99x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>4.43 ms ±0.4% &#128315;2.18x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>31.61 ms ±0.6% &#128315;2.36x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>398.24 ms ±1.3% &#128315;2.26x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** PointyCastle 4.37x slower (6 cells) · cryptography 2.41x slower (6 cells)

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT; peak memory 2.56 GiB

<!-- end BENCHMARK.md -->

## 📄 License

BSD 3-Clause License. See the [LICENSE](LICENSE) file for details. Issues and
contributions are welcome at
[github.com/bitanon/hashlib](https://github.com/bitanon/hashlib).

[api]: https://pub.dev/documentation/hashlib/latest/
[showcase-example]: https://github.com/bitanon/hashlib/blob/main/example/showcase_example.dart
[guide-index]: https://github.com/bitanon/hashlib/blob/main/guides/README.md
[getting-started]: https://github.com/bitanon/hashlib/blob/main/guides/getting-started.md
[choosing-an-algorithm]: https://github.com/bitanon/hashlib/blob/main/guides/choosing-an-algorithm.md
[hashing]: https://github.com/bitanon/hashlib/blob/main/guides/hashing.md
[passwords]: https://github.com/bitanon/hashlib/blob/main/guides/passwords.md
[macs]: https://github.com/bitanon/hashlib/blob/main/guides/macs.md
[key-derivation]: https://github.com/bitanon/hashlib/blob/main/guides/key-derivation.md
[one-time-passwords]: https://github.com/bitanon/hashlib/blob/main/guides/one-time-passwords.md
[random-and-uuid]: https://github.com/bitanon/hashlib/blob/main/guides/random-and-uuid.md
[checksums-and-fast-hashes]: https://github.com/bitanon/hashlib/blob/main/guides/checksums-and-fast-hashes.md
[secrets-and-memory]: https://github.com/bitanon/hashlib/blob/main/guides/secrets-and-memory.md
[performance-and-platforms]: https://github.com/bitanon/hashlib/blob/main/guides/performance-and-platforms.md
[building-on-hashlib]: https://github.com/bitanon/hashlib/blob/main/guides/building-on-hashlib.md
[architecture]: https://github.com/bitanon/hashlib/blob/main/guides/architecture.md
[contributing]: https://github.com/bitanon/hashlib/blob/main/guides/contributing.md
[testing]: https://github.com/bitanon/hashlib/blob/main/guides/testing.md
[benchmarking]: https://github.com/bitanon/hashlib/blob/main/guides/benchmarking.md
[vocabulary]: https://github.com/bitanon/hashlib/blob/main/guides/vocabulary.md
[RFC-1319]: https://datatracker.ietf.org/doc/html/rfc1319
[RFC-1320]: https://datatracker.ietf.org/doc/html/rfc1320
[RFC-1321]: https://datatracker.ietf.org/doc/html/rfc1321
[RFC-3174]: https://datatracker.ietf.org/doc/html/rfc3174
[RFC-6234]: https://datatracker.ietf.org/doc/html/rfc6234
[FIPS-202]: https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.202.pdf
[Team Keccak]: https://keccak.team/
[RFC-7693]: https://datatracker.ietf.org/doc/html/rfc7693
[BLAKE3]: https://github.com/BLAKE3-team/BLAKE3-specs/blob/master/blake3.pdf
[ISO/IEC 10118-3:2018]: https://www.iso.org/standard/67116.html
[GB/T 32905-2016]: https://www.codeofchina.com/standard/GBT32905-2016.html
[RFC-6986]: https://datatracker.ietf.org/doc/html/rfc6986
[Cyan4973]: https://github.com/Cyan4973/xxHash
[Nicoshev]: https://github.com/Nicoshev/rapidhash
[RFC-9106]: https://datatracker.ietf.org/doc/html/rfc9106
[RFC-8018]: https://datatracker.ietf.org/doc/html/rfc8018
[RFC-5869]: https://datatracker.ietf.org/doc/html/rfc5869
[RFC-7914]: https://datatracker.ietf.org/doc/html/rfc7914
[bcrypt-wiki]: https://en.wikipedia.org/wiki/Bcrypt
[RFC-2104]: https://datatracker.ietf.org/doc/html/rfc2104
[RFC-8439]: https://datatracker.ietf.org/doc/html/rfc8439
[RFC-4226]: https://datatracker.ietf.org/doc/html/rfc4226
[RFC-6238]: https://datatracker.ietf.org/doc/html/rfc6238
[crc]: https://en.wikipedia.org/wiki/Cyclic_redundancy_check
[adler]: https://en.wikipedia.org/wiki/Adler-32
[crypto]: https://pub.dev/packages/crypto
[pointycastle]: https://pub.dev/packages/pointycastle
[cryptography]: https://pub.dev/packages/cryptography
[example-folder]: https://github.com/bitanon/hashlib/tree/main/example
[otp-replay]: https://github.com/bitanon/hashlib/blob/main/guides/one-time-passwords.md#check-a-code
