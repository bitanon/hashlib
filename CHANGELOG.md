# 4.2.6

HKDF, PBKDF2 and HMAC are faster, and SHA-1 and SHA-2 keep their speed whatever lists a program hashes.

- ⚡ **Performance**
  - SHA-1, SHA-224, SHA-256, SHA-384 and SHA-512 on the VM no longer slow
    down once a program also hashes a typed-data view or calls
    `randomBytes`, which cost SHA-1 and SHA-256 up to 1.6x and SHA-512 up
    to 2x. They are also a few percent faster in every program.
  - `HKDF` with HMAC-SHA256 is about 1.3x faster: making the instance
    hashes nothing, and a key of n blocks takes 2n + 2 hash blocks, down
    from 2n + 3.
  - `PBKDF2` with HMAC-SHA256 is about 1.2x faster at any iteration count,
    and with any hash it hashes one block less per key.
  - An `HMAC` sink that is reset before it took any input no longer hashes
    its key again. A hash that is not of the MD or SHA-2 kind, such as
    SHA-3, gains the most.

# 4.2.5

`package:hashlib/codecs.dart` now exports the PEM codec and `toNfc` of convertlib 4.4.4.

- 📦 **Dependencies**
  - Bump `convertlib` to `^4.4.4`.

# 4.2.4

Verification clears temporary tags and keys on errors, and the TOTP guide explains how to prevent replay.

- 🐛 **Fixes**
  - MAC and KDF `verify` now zero the computed tag or derived key even
    when reading the supplied list throws.
- 📝 **Documentation**
  - The TOTP guide explains how to reject reuse of every accepted code
    while it remains valid. Tracking only the last code can miss a replay.

# 4.2.3

Authenticator apps can generate TOTP codes for a supplied time, and bcrypt,
PBKDF2, HKDF, Argon2 and BLAKE3 close four ways a caller's mistake could
weaken them.

- ✨ **New**
  - `TOTP.valueAt(DateTime)` and `TOTP.valueStringAt(DateTime)` generate codes
    from a supplied timestamp, so apps can use a corrected clock and preview
    the next code.
- 🔧 **Improvements**
  - `PBKDF2`, `HKDF` and their `pbkdf2` and `hkdf` extensions throw
    `ArgumentError` for `poly1305`, a one-time MAC: two of its tags under one
    key give the key away, and here the key is the password. Use HMAC:
    `poly1305` -> `sha256.hmac`.
  - Argon2 with a disposed key throws `StateError` before it reads the
    password, so no hash buffer is left holding it.
- 🐛 **Fixes**
  - `bcrypt`, `Bcrypt.fromEncoded` and `BcryptContext.fromEncoded` throw
    `FormatException` for a salt without a cost, such as `$2b`. They hashed
    it at cost 0.
  - `Blake3Hash.keyed` keeps the low 8 bits of each key value, as
    `blake3.mac.by` already did. A value above 255 spilled into the next
    byte, so the keys `[256, 0, ...]` and `[0, 1, ...]` gave the same tag.
    Tags change only for keys with a value outside 0 to 255.
- 📝 **Documentation**
  - The password guide stores scrypt keys with `ScryptSecurity.owasp`; its
    example used N = 2^14, below OWASP's minimum.
  - `SECURITY.md` and the secrets guide list scrypt and bcrypt among the
    password hashes whose memory or table reads depend on the password.
  - `SECURITY.md` says security fixes ship in the latest 4.x release only.
  - `MACHash.by` and the BLAKE2 MACs say that an empty key is no secret.
- 📦 **Dependencies**
  - Bump `convertlib` to `^4.4.2`.

# 4.2.2

- 📝 **Documentation**
  - New guides in `guides/`, from beginner to contributor: getting
    started, choosing an algorithm, hashing data, storing passwords,
    message authentication, deriving keys, one-time passwords, random
    values and UUIDs, checksums and fast hashes, secrets in memory,
    performance and platforms, building on hashlib, architecture,
    contributing, testing, benchmarking and a vocabulary.
  - The API reference groups every symbol in eight categories, each with
    its guide as its page: hash functions, password hashing, message
    authentication, key derivation, one-time passwords, random and UUID,
    checksums and fast hashes, and building blocks.
  - The README shows the output of a new `example/showcase_example.dart`,
    links the guides, and has recipes for deriving keys, output of any
    length, CRC variants and name-based UUIDs. pub.dev shows that output
    and an excerpt of the benchmark tables as screenshots.

# 4.2.1

SHA-1, SHA-2, MD4, BLAKE2s, BLAKE3, Whirlpool, Streebog, XXH3, rapidhash,
Adler-32, the default CRCs, Argon2 and scrypt are faster on the VM, and
RIPEMD and bcrypt several times faster on the web.

- ⚡ **Performance**
  - On the VM, for 10 bytes, 1 KB and 2 MB: Adler-32 is about 1.14-1.64x
    faster, BLAKE3 1.2-1.4x, Streebog 1.23-1.35x, Whirlpool 1.17-1.26x,
    CRC-16 1.19-1.22x, CRC-32 1.12-1.23x, SHA-1 1.1-1.17x, BLAKE2s
    1.05-1.17x, MD4 1.06-1.13x, SHA-224 and SHA-256 1.06-1.1x, CRC-64
    1.05-1.07x, and SHA-384, SHA-512 and SHA-512/t 1.04-1.06x. The CRC
    gains need the reflected polynomials of the built-in tables: 0x8005
    for CRC-16 (ARC, the default), 0x04C11DB7 for CRC-32 (IEEE, the
    default) and ECMA-182 for CRC-64 (XZ).
  - On the VM, for 1 KB and 2 MB: XXH3 is about 1.15-1.47x faster, XXH128
    1.13-1.43x and rapidhash 1.06-1.13x.
  - On the VM, at every security preset: Argon2 is about 1.09-1.23x faster
    and scrypt 1.09-1.19x.
  - On node (dart2js): RIPEMD-160 and RIPEMD-320 are about 2.5-9x faster
    and RIPEMD-128 and RIPEMD-256 1.12-1.73x at every size; SHA-384 and
    SHA-512 1.07-1.13x and HMAC 1.06x for 10 bytes and 1 KB; bcrypt
    3.4-3.8x at every security preset; HOTP and TOTP 1.13-1.18x; UUID v1
    and v6 1.04-1.06x.

# 4.2.0

Every `encoding` is a convertlib `Charset`, secrets are wiped after use,
checksums and XXH3 give an `int` without a digest, and MD5, CRC-64, XXH3,
Whirlpool and Streebog are faster.

- 💥 **Breaking Changes**
  - Every `encoding` parameter takes convertlib's `Charset`, not
    `dart:convert`'s `Encoding`, and is no longer nullable: it defaults to
    `Charset.utf8`, and `package:hashlib/hashlib.dart` exports `Charset`
    and `Codecs`. Migrate `md5sum(text, latin1)` to
    `md5sum(text, Codecs.latin1)`, and a `null` passed to reach `uppercase`
    to `Codecs.utf8`. A character the encoding cannot hold throws an error
    that names only its position, not the whole string (a password).
  - `uuid.v3` and `uuid.v5` throw a `FormatException` for a name with an
    unpaired surrogate, which hashed as U+FFFD.
  - MAC instances, `HOTP`, `TOTP` and `Argon2` keep their own copy of the
    key: changing your list afterwards no longer changes their output.
    `HOTP.secret`, `Argon2.key`, `Argon2Context.key` and a digest's
    `ctx.key` return that copy and throw a `StateError` after `dispose()`.
    A `MACHash` subclass outside hashlib must copy the key in `by`.
- ✨ **New**
  - `crc16`, `crc32`, `crc64`, `adler32` (now a public `Adler32`) and
    `XXH3` have `codeBytes(bytes)`: the `int` without a digest, on the VM
    about 2.6x faster for 10 bytes with CRC-16 and CRC-32 and 3.5x with
    Adler-32. `XXH3` also has `code(String)`.
  - `dispose()` on every sink zeroes its buffers, state and key copies, and
    later calls throw a `StateError`. `HashDigest.dispose()` zeroes a
    derived key or tag.
  - `dispose()` on MAC instances, `HOTP`, `TOTP`, `Argon2` and
    `Argon2Context` zeroes their key copy, and later calls that need the key
    throw a `StateError`; `TOTP` also closes `stream`. Sinks made before
    keep working, and objects without a copy, such as `blake2b256`, are not
    changed.
- 🔧 **Improvements**
  - Argon2, scrypt and bcrypt zero their working memory and password copies
    before they return, so a memory dump no longer gives away Argon2's tag,
    cheap scrypt guesses or bcrypt's password.
  - MACs, `poly1305auth`, PBKDF2, HKDF, HOTP, TOTP and every KDF's `verify`
    and `string` dispose the sinks and instances they make and zero their
    intermediate secrets: HMAC key pads, PBKDF2 blocks, the HKDF key,
    computed tags and encoded keys. Plain hashes such as `sha256.convert`
    do not wipe and stay as fast; use `createSink()` and `dispose()` for a
    secret.
  - Large lookup tables are built on first use instead of being loaded at
    startup: a native app that can call Whirlpool starts with about 80 KiB
    less memory, Streebog 108 KiB, CRC-16 36 KiB and CRC-32 24 KiB. CRC-64
    `iso` and `goIso` need no table, and on the web XXH3 and XXH128 no
    longer keep a copy of the default secret.
- ⚡ **Performance**
  - On the VM, MD5 is about 1.8x faster for 2 MB, 1.7x for 1 KB and 1.4x
    for 10 bytes.
  - CRC-64 reads 8 bytes at a time. On the VM, `codeBytes` is about 6.5x
    faster than `convert(bytes).number()` was for 10 bytes, 10x for 1 KB
    and 2.1x for 2 MB with `iso`, and 5.2x, 4.6x and 1.6x with `xz`.
  - XXH3 and XXH128 hash up to 240 bytes straight from the input. On the
    VM, XXH128 is about 3.9x faster for 10 bytes and 1.1x for 1 KB, and
    XXH3's `codeBytes` 6.3x and 1.1x; 2 MB is unchanged.
  - On the VM, Whirlpool is about 2.1x and Streebog 1.7x faster at every
    size, CRC-16 1.26x for 1 KB and 2 MB and 1.1x for 10 bytes, and CRC-32
    1.09x for 10 bytes.
- 🐛 **Fixes**
  - On dart2js, a KDF's `verify` accepted a `derivedKey` value of 2^32 or
    more whose low 32 bits matched, such as `0x100000002` for `2`. It now
    compares whole values in constant time.
- 📝 **Documentation**
  - The README has a Memory footprint section.
- 📦 **Dependencies**
  - Bump `convertlib` to `^4.4.1`.

# 4.1.0

Strings hash as UTF-8, the OTP, MAC and KDF APIs refuse unsafe use, and
hashes of 512 MiB and more are correct on the web.

- 💥 **Breaking Changes**
  - A `String` without an encoding is hashed as UTF-8, not `codeUnits`, in
    every `string`, `byString`, `stringStream`, `*sum` and `*code` helper
    and KDF. `codeUnits` kept only the low byte of each unit (`'ł'` hashed
    as `'B'`). ASCII output is unchanged; to verify an old non-ASCII hash,
    pass `s.codeUnits` as bytes. An unpaired surrogate throws a
    `FormatException`.
  - `HOTP` and `TOTP` throw an `ArgumentError` for a digest under 19 bytes
    (MD4, MD5, RIPEMD-128), which threw a `RangeError` for about 3 codes in
    16, and for a `TOTP` period under 1 millisecond.
  - `XXHash32`, `XXHash64`, `XXH3`, `XXH128` and `Rapidhash` extend
    `HashBase`, not `BlockHashBase`: they lose `.hmac`, `.pbkdf2` and
    `.hkdf`, and `HMAC`, `HOTP` and `TOTP` no longer take them. A custom
    non-cryptographic hash should extend `HashBase` too.
  - Poly1305 takes only a 32-byte key, and `poly1305.pair` requires its
    `secret`: a 16-byte key has no `s`, so one tag gives away `r`.
  - Remove `BlockHashSink.messageLengthInBits`: use `messageLength * 8`.
  - `Scrypt` and `scrypt` throw an `ArgumentError` for a cost (`N`) of 1:
    RFC 7914 requires more than 1.
  - `pbkdf2`, `.pbkdf2` and `scrypt` require their work factor (the
    iterations, or `N`) and lose `security:`. Their output stores no
    parameters, so a call that relied on the old default stops compiling
    instead of silently deriving another key. For the old output:
    `pbkdf2(pw, salt, 50000)`, `x.pbkdf2(salt, iterations: 50000)`,
    `scrypt(pw, salt, N: 16384)`; for a preset, `PBKDF2.fromSecurity` or
    `Scrypt.fromSecurity`.
  - The PBKDF2 presets derive one block of their hash, at half the cost:
    `good`, `strong` and `owasp2` give 32 bytes, not 64, and `owasp`
    (SHA-1) 20, not 32. The new key is the start of the old one; pass
    `keyLength:` to keep the old length.
  - `argon2Verify`, `bcryptVerify`, `bcrypt` and the `fromEncoded`
    constructors throw a `FormatException`, not an `ArgumentError`, for
    anything wrong in an encoded hash (a parameter, salt, tag, type, cost or
    character), so one `on FormatException` handles a corrupt or hostile
    stored hash. An argument you pass, such as an Argon2 `key`, still throws
    an `ArgumentError`.
- ✨ **New**
  - `argon2Verify` and `Argon2.fromEncoded` take optional `maxMemoryKB`,
    `maxIterations` and `maxParallelism`, and `bcryptVerify` and
    `Bcrypt.fromEncoded` take `maxCost`. A stored hash that asks for more
    throws a `FormatException` before any work.
- 🐛 **Fixes**
  - On the web (dart2js), hashes of 512 MiB and more were wrong for MD4,
    MD5, SHA-1, SHA-2, RIPEMD and SM3 (4 GiB and more for BLAKE2), and a
    `TOTP` period under about 0.4 seconds gave wrong codes. The VM and wasm
    were right.
  - A seeded `HashlibRandom` gives the same numbers on every platform, from
    `dart:math`'s `Random(seed)`; the numbers for a seed change. Unseeded,
    it fills its whole state from `RNG.secure`, and `RNG.system` is the
    unseeded `Random`.
  - `fillRandom` and `HashlibRandom.fill` no longer overwrite up to 3 bytes
    before `start`. They and `fillNumbers` throw a `RangeError` for a
    negative start or length, or a start past the end.
  - A sink's `add(data, start, end)` throws a `RangeError` for a range
    outside `data`, before changing anything. An `end` below `start` gave a
    wrong digest without an error.
  - BLAKE2b and BLAKE2s with an empty key give the unkeyed hash, as RFC
    7693 says, instead of hashing an extra block of zeros.
- 📝 **Documentation**
  - Only `RNG.secure`, the default of every random helper, is
    cryptographically secure; the docs say why each other generator is
    predictable. `fillNumbers` counts in elements, `randomString` with no
    options includes control characters, and a UUID is an ID, not a secret.
  - The README recipes pass passwords as `toUtf8` bytes, give a `bcrypt`
    preset through `bcryptSalt`, make a TOTP secret with `randomBytes(20)`,
    and compare digests with `isEqual`.
  - `HOTP` and `TOTP` give the RFC 4226 minimums and how to refuse a
    replayed code (RFC 6238 section 5.2). A Poly1305 key signs one message.
  - KDF presets below the OWASP minimums say so, and preset docs match
    their values. Prefer `argon2id`, and verify only hashes from your own
    store: an encoded hash sets the memory and time spent.
- 📦 **Dependencies**
  - Bump `convertlib` to `^4.1.1`.

# 4.0.0

![Dart 3.0](https://img.shields.io/badge/dart-%3e%3d%203.0-39f?logo=dart)

- 💥 **Breaking Changes**
  - Requires Dart 3.0.
  - Remove the deprecated `HashRegistry` and `BlockHashRegistry`.
  - Remove the deprecated `HashBase.stringStraem`; use `stringStream`.
- 🔒 **Class modifiers**
  - Algorithm classes with no subclasses (sinks such as `SHA256Hash`, and
    `Blake2b`, `HMAC`, `Argon2`, `Bcrypt`, `PBKDF2`, `Scrypt`, `HKDF`, `TOTP`,
    `HashlibRandom`, `UUIDv1`..`UUIDv8`, the `*Context`/`*Security`/`*Params`
    classes, ...) are now `final`: they can no longer be extended or
    implemented outside the package.
  - `CRC16Hash`, `CRC32Hash` and `CRC64Hash` are `abstract final`: only
    their built-in normal and reverse sinks extend them.
  - `ChainingStateSink` is an `abstract interface class`: it can be
    implemented, but no longer extended.
  - The base classes (`HashBase`, `BlockHashBase`, `BlockHashSink`,
    `HashDigestSink`, `MACHash`, `MACSinkBase`, `KeyDerivatorBase`,
    `OTPAuth`, `HOTP`, `HashDigest`, ...) stay open.
  - `MACHashBase` is a `mixin class`, so it can still be mixed in.
- 📝 **Documentation**
  - Every public member has a dartdoc comment.
- 📦 **Dependencies**
  - Bump `convertlib` to `^4.0.0`.

# 3.0.0

- Bump `convertlib` to `^3.8.0`
- [**Breaking Changes**]:
  - Argon2 tags over 64 bytes follow RFC 9106: the last block of the
    variable-length hash is a BLAKE2b of the remaining length, not a
    truncated 64-byte one. Such tags change unless their length is a
    multiple of 32, and now match other implementations.
  - `HashlibRandom.nextBetween(low, high)` includes `high`, as documented
    (`nextBetween(0, 1)` always returned 0), and throws `ArgumentError` for a
    range of more than 2^32 values instead of covering only the first 2^32.
  - `HashlibRandom.nextDouble` returns a 53-bit value in `[0, 1)` from two
    draws; it could return `1.0`. Seeded sequences change.
  - `RNG.md5` uses MD5, not MD4. Seeded sequences change.
  - `adler32` reads each value as a byte (`& 0xFF`), like every other
    algorithm, and its `name` is `'ADLER-32'` (was `'ALDER-32'`).
  - `Bcrypt` and `uuid.v8` read a salt or nonce that is a typed-data view
    from the view's own bytes, not from the start of its buffer; a bcrypt
    hash made with such a salt could never be verified.
  - `bcryptVerify` throws `FormatException` when the hash part is not 53
    characters; it threw `TypeError` or `RangeError`, or returned `false`.
  - `PBKDF2`, `pbkdf2`, `Scrypt` and `scrypt` throw `ArgumentError` instead
    of `StateError` for out-of-range parameters, like Argon2 and bcrypt.
  - `HOTP` and `TOTP` throw `ArgumentError` unless `digits` is 4 to 10; only
    asserts checked it, and values above 10 just added leading zeros.
  - From `convertlib` 3.7.0: `HashDigest.bigInt()` defaults to `Endian.big`,
    like `number()` (pass `endian: Endian.little` for the old values), and
    `fromHex` throws `FormatException` for values outside `0..255`.
- [**Fixes**]:
  - Argon2 encoded strings without `$v=` are read as version 1.0 (`0x10`),
    as the reference does; they threw `Unknown version`.
  - `verify` of Argon2, bcrypt, scrypt and PBKDF2 compares keys in constant
    time.
  - `fileSync` reads from `start` and stops at `end` or the end of the file;
    it ignored `start`, read past `end`, and never returned when `end` was
    past the end of the file.
  - `HashlibRandom.nextBool` returns `true` half the time, not 1 in 16.
  - `HashlibRandom.nextString` and `randomString` pick every allowed
    character equally; some were up to 25% more likely.
  - Random UUIDs and seeds use the full range: `nextInt(0xFFFF)` and
    `nextInt(0xFFFFFFFF)` never returned the top value.
  - `uuid.v1` and `uuid.v6` set the multicast bit of a random node, as
    RFC 9562 section 6.10 requires.
  - XXH3 and XXH128 sinks reused after `reset()` hashed a message of up to
    240 bytes together with the end of the previous one.
- [**New**]:
  - BLAKE3, with keyed hashing, key derivation and extendable output:
    `blake3`, `blake3sum`, `blake3.of`, `blake3.mac` and `blake3.deriveKey`
    (#18)
  - HKDF ([RFC 5869](https://datatracker.ietf.org/doc/html/rfc5869)): `HKDF`,
    `hkdf`, and `#.hkdf` on block hashes and MACs
  - Whirlpool (ISO/IEC 10118-3): `whirlpool` and `whirlpoolsum` (#15)
  - Streebog (GOST R 34.11-2012, RFC 6986): `streebog256`,
    `streebog512`, `streebog256sum` and `streebog512sum` (#14)
  - Rapidhash v3, a fast 64-bit non-cryptographic hash: `Rapidhash`,
    `rapidhash`, `rapidhashCode` and `rapidhashSum`, with seeds (#34)
  - `TOTP.verify(code, window: 1)` checks a code against the current period
    and its neighbors.
  - `HOTP.uri` and `TOTP.uri` give the `otpauth://` Key Uri Format string
    that authenticator apps read from a QR code.
  - `ChainingStateSink`, implemented by the MD4, MD5, SHA-1, SHA-2, SM3 and
    RIPEMD sinks, so that HMAC can restore their saved state.
- [**Performance**]:
  - Sinks copy a `Uint8List` into the block buffer with `setRange` on the
    VM and wasm, and no longer update a field per byte. With `Uint8List`
    input on the VM: XXH64 about 7x faster, XXH32 3.6x, BLAKE2b 2.8x, MD4
    2.4x, RIPEMD-128 and RIPEMD-256 2x, BLAKE3 1.7x, BLAKE2s and Poly1305
    1.6x, SM3 1.4x, and RIPEMD-160 and RIPEMD-320 1.3x.
  - Adler-32: a `Uint8List` is summed eight bytes per step without masks,
    about 1.6x faster on the VM.
  - bcrypt: about 17% faster on the VM and over 20% on the web.
  - BLAKE2b: its 12 rounds are written out, about 1.15x faster on the VM.
  - CRC-16, CRC-32 and CRC-64: the default polynomials use built-in tables
    instead of building one per sink (CRC-32 of 10 bytes about 60x faster),
    and CRC-32 and CRC-64 read 4 bytes per step (CRC-32 about 1.7x faster
    on large inputs).
  - CRC-32 (IEEE table): a `Uint8List` over 72 bytes uses the Chorba method
    on the VM and wasm, reading 64-bit words through a `Uint64List` view once
    it is 8-byte aligned, about 5.5x faster on large inputs.
  - HMAC: about 1.5x faster on short messages. The sink reads its key as a
    `Uint8List` (`by` copies any other list once) and pads it without
    interface calls, about 1.2x faster on short messages.
  - MD2: about 10% faster on the VM.
  - MD5: about 1.25x faster on the VM, 1.4x on short inputs.
  - PBKDF2: about 1.8x faster on the VM and 1.4x on the web; a reused HMAC
    sink restores the states saved after the padded keys.
  - Poly1305: each block's limbs come from two 64-bit words instead of 17
    bytes, about 1.1x faster on the VM.
  - Rapidhash: whole blocks of 8-byte-aligned `Uint8List` input are read
    through a `Uint64List` view instead of `ByteData`, about 1.18x faster on
    large inputs on the VM.
  - SHA-1: a `Uint8List` block is read without masks or interface calls,
    about 1.4x faster on the VM.
  - SHA-224 and SHA-256: 8 rounds per pass with no register shuffle, about
    1.4x faster on the VM. SHA-384, SHA-512 and SHA-512/t: about 1.15x, and
    1.35x on short inputs.
  - SHA-3, SHAKE and Keccak: whole 64-bit lanes of a `Uint8List` are
    absorbed at once, about 1.5-2x faster on the VM.
  - UUID generation: about 2x faster; `uuid.v1` and `uuid.v6` draw the
    random clock sequence and node from two secure random values, not three.
  - Whirlpool: a `Uint8List` block is read without masking each byte, about
    1.03x faster on the VM.
  - XXH3 and XXH128: about 4x faster on the VM and 1.8x on the web. A
    `Uint8List` is hashed in place instead of being copied into the buffer
    (about 10x faster on large inputs). On the VM, 64-bit words of 8-byte
    aligned input are read through a `Uint64List` view instead of
    `ByteData`, and the secret's last stripe is read once per sink instead
    of once per block (together about 1.2x faster on large inputs).
- [**Docs**]:
  - `HashlibRandom.secure` and `RNG.secure` ignore a seed.
  - The bcrypt cost range is 0 to 31, and `$2x` is hashed like the other
    versions, without PHP's sign-extension bug.
  - `crc16code`, `crc32code`, `crc64code`, `adler32code` and `CRC*.code`
    compute an `int` directly, with no sink, digest or byte array.
  - CRC-16 and CRC-32 slice by 8 bytes over the built-in tables, Adler-32
    unrolls `List<int>` input, and CRC-64 keeps one 64-bit register on the
    VM, reading `Uint8List` input by words past 4 KiB.

# 2.4.4

- Fixes Argon2 32bit implementation for dart2js

# 2.4.3

- Migrate away from deprecated dart.library.js conditional imports
- Optimise Argon2 on the Web/JS platform by replacing `BigInt` arithmetic in
  the compression function with 32-bit integer math.
- Improve the benchmark harness (`benchmark/_base.dart`): it now reports the
  median per-iteration time sampled across ~25ms batches instead of the
  arithmetic mean, making results robust against GC pauses and keeping each
  batch well above the coarsened web timer resolution. Benchmark tooling only;
  no library code or output is affected.
- Bump `convertlib` to `^3.6.1`

# 2.4.2

- Bump `convertlib` to `^3.5.1`

# 2.4.1

- Replace the `hashlib_codecs` dependency with its renamed successor `convertlib` (`^3.5.0`).
  The `hashlib` public API, including `package:hashlib/codecs.dart`, is unchanged.

# 2.4.0

- Fix `CRC64Params` splitting of 64-bit `poly`, `seed`, and `xorOut` values in the custom polynomial constructor.
- New method `stringStream` in `HashBase`. Deprecates the misspelled `stringStraem`.
- Documents that `XXHash64`, `XXH3`, and `XXH128` are not supported on the web platform.
- Updates the removal target of the deprecated `HashRegistry` and `BlockHashRegistry` to 4.0.0.
- Update `hashlib_codecs` dependency to 3.3.1
- Adds a security policy: `SECURITY.md`

# 2.3.4

- Update `hashlib_codecs` dependency to 3.1.2
- Refactor `HashDigest` class to extend `ByteCollector`.

# 2.3.0

- `generator_vm.dart`
  - Avoids mixing predictable datetime output with CSPRNG output.
- `generator_js.dart`
  - Avoids mixing predictable datetime output with CSPRNG output.
  - Adds `NodeRandom` as an implementation of `Random` for NodeJS.
    - `nextInt(max)` draws 32-bit values from NodeJS's internal `crypto` package.
  - `secureRandom()` uses `NodeRandom` for secure random numbers.
  - `$generateSeed()` delegates to `secureRandom()`.
- `generators.dart`
  - Fixes spelling of `_hashGenerator`

# 2.2.0

- Fixes typo: Alder is renamed to Adler

# 2.1.0

- Enhances the CRCs with custom polynomial support.
- Reduces global variables to optimize runtime memory.
- Removes deprecated utilities: `src/core/utils.dart`.

# 2.0.0

- ![dart support](https://img.shields.io/badge/dart-%3e%3d%202.19.0-39f?logo=dart)
- Support for random number generator based on sm3: `RNG.sm3`
- Improves documentation

# 1.24.0

- Includes changes from v2.3.0 in `v1` branch to support Dart SDK 2.14+

# 1.23.0

- Includes changes from v2.2.0 in `v1` branch to support Dart SDK 2.14+

# 1.21.2

- Updates README.md

# 1.21.1

- Support for MD2: `md2`, `md2sum`

# 1.21.0

- Moves random generators outside of the base package; `import 'package:hashlib/random.dart';`
- Introduces UUID generators. Example: `uuid.v4()`

# 1.20.4

- Ensure seed uniqueness in `RandomGenerators` across Isolates

# 1.20.3

- Exports hashlib_codecs from current package; `import 'package:hashlib/codecs.dart';`

# 1.20.2

- Modifies `Poly1305` interface: `poly1305` is now available as the builder.

# 1.20.1

- Modifies `MACHash` and `MACHashBase` interfaces for better accessibility.

# 1.20.0

- [![codecov](https://codecov.io/gh/bitanon/hashlib/graph/badge.svg?token=ISIYJ8MNI0)](https://codecov.io/gh/bitanon/hashlib)
- Fixes issue in `shake128generator` and `shake256generator`: wrong bytes sequence after 168th and 136th.
- Fixes `number` for 64-bit integer output in `HashDigest`
- Fixes `oct` for octal string outupt in `HashDigest`
- Bump version for `hashlib_codecs`
- [**Breaking Changes**]:
  - Refactors `HashBase` and `MACHashBase`
  - Renames `argon2verify` -> `argon2Verify`
  - Renames `poly1305` -> `poly1305auth`, and removes `poly1305pair`
  - Removes for `tuneArgon2Security`. It has been moved to examples folder.
  - Interfaces for `hmac`, `pbkdf2`, `Blake2bMAC` and `BLAKE2sMAC`
  - Duration for period in `TOTP`.

# 1.19.2

- Expose infinite generator methods for SHAKE
  - `shake128generator`
  - `shake256generator`
- Generalize the random seed list generation to support web
- Expose methods to get padded string value from TOTP:
  - `valueString`
  - `streamString`

# 1.19.1

- Improve support for random generator
  - `HashlibRandom` class for generating random number, bool, strings etc.
  - Refactor `KeccakRandom` to be available as `HashlibRandom.keccak`
- [**Breaking Changes**]:
  - Remove all deprecated string extension
  - Remove `consume`, use `bind` instead.
  - `consumeAs` is renamed to `stringStraem` .
  - Introduced `byteStream`
  - Adds `fillNumbers` to fill List<int> with random integers.
  - Use secure random generator by default

# 1.18.1

- Fix import issue for _web_ platform.

# 1.18.0

- Implement BCrypt algorithm.
  - New class: `Bcrypt`
  - New methods: `bcrypt`, `bcryptSalt`, `bcryptVerify`, `bcryptDigest`
- Convert all asUint...List to Uint...List.view
- Refactor: `Argon2.fromEncoded` will now accept `CryptData` only.
- New method: `Argon2Context.fromEncoded` accepting `CryptData`.

# 1.17.0

- Update **Argon2** interface:
  - Paramters `salt` and `hashLength` are now optional.
  - If absent, `salt` is generated using default random generator.
  - Default hash length is now 32 instead of 24.
  - Extracts method `Argon2Security.optimize` -> `tuneArgon2Security`
- Put deprecation message on string extensions
- Update benchmarks

# 1.16.0

- Implement SM3 algorithm.
  - New constant: `sm3`
  - New method: `sm3sum`

# 1.15.0

- Expose `currentTime` in `TOTP`
- Implement MD4 algorithm.
  - New constant: `md4`
  - New method: `md4sum`

# 1.14.0

- Accept random number generator input in the following method parameters:
  - `randomBytes`
  - `fillRandom`
- Adds new method to generate 32-bit random numbers: `randomNumbers`
- Adds `KeccakRandom` as proof of concept random number generator.

# 1.13.1

- Expose `Poly1305Sink` to public.

# 1.13.0

- **Breaking** changes on public methods:
  - renames `poly1305` -> `poly1305pair`
  - renames `poly1305auth` -> `poly1305`
  - accepts 16 bytes key for `poly1305`
- Refactor `Poly1305` class structure.
  **Breaking** changes:
  - renames `Poly1305.auth` -> `Poly1305.pair`
  - removes getter `secret` (`key` contains both keypair).
- Refactor benchmark calculation.

# 1.12.1

- Optimize `HMAC` runtime.
- Refactor `Argon2` class structure.
  **Breaking** changes:
  - renames variable: `lanes` to `parallelism`
  - renames variable: `passes` to `iterations`
- Bump version of the [hashlib_codecs](https://pub.dev/packages/hashlib_codecs)

# 1.12.0

- **Breaking**: The `HashDigest.base32` and `HashDigest.base64` will have padding by default.
- Bump version of the [hashlib_codecs](https://pub.dev/packages/hashlib_codecs)

# 1.11.4

- Move codecs to separate package: [hashlib_codecs](https://github.com/bitanon/hashlib_codecs)
- Support BigInt conversion in `HashDigest`
  - Renames `remainder` -> `number`
  - Adds `bigInt` method to get `BigInt` from bytes

# 1.11.3

- Throws `FormatException` for invalid characters in codecs
- Adds `base2` codes. New methods:
  - `fromBinary`
  - `toBinary`

# 1.11.2

- Export codecs
- Update documentation
- Truncate seed to 32-bit integer for xxh32

# 1.11.1

- Export a few additional clases
  - `BlockHashBase`
  - `BlockHashSink`
  - `HashBase`
  - `HashDigestSink`
  - `HashDigest`
  - `Argon2HashDigest`
  - `BlockHashRegistry`
  - `HashRegistry`
  - `Uint8Codec`

# 1.11.0

- Optimize Poly1305 implementation (30x improvement in hashrate)
- Optimize scrypt implementation (10x improvement in runtime)
- RIPEMD algorithm series. New hash functions:
  - `ripemd128`, `ripemd128sum`
  - `ripemd160`, `ripemd160sum`
  - `ripemd256`, `ripemd256sum`
  - `ripemd320`, `ripemd320sum`
- Codecs are now able to handle padding characters

# 1.10.0

- Adds support for `Poly1305` MAC generation: [#5](https://github.com/bitanon/hashlib/issues/5)
  - New class: `Poly1305`
  - New methods: `poly1305`, `poly1305auth`
- Adds support for OTP generation:
  - `HOTP` - Hash-based OTP generation [#8](https://github.com/bitanon/hashlib/issues/8)
  - `TOTP` - Time-based OTP generation [#9](https://github.com/bitanon/hashlib/issues/9)
- Name all hash algorithms and a registry to loopup algorithms by name.
  - `BlockHashRegistry` - for block hash algorithms
  - `HashRegistry` - for all hash algorithms
- Adds random byte generator:
  - `randomBytes` method returns a `List<int>`
  - `fillRandom` method fills a `ByteBuffer` with random values
- New default instances for `Shake128`:
  - `shake128_128`
  - `shake128_160`
  - `shake128_224`
  - `shake128_256`
  - `shake128_384`
  - `shake128_512`
- New default instances for `Shake256`:
  - `shake256_128`
  - `shake256_160`
  - `shake256_224`
  - `shake256_256`
  - `shake256_384`
  - `shake256_512`
- Adds two new methods to `MACHashBase`:
  - `sign`: generates a tag from a message
  - `verify`: verifies if a message and tag matches
- Updates `HashDigest`
  - Adds `isEqual` to match it with other `HashDigest`, `String`, `TypedData`, `ByteBuffer`, `List<int>`, `Iterable<int>`
  - Use custom equality check
- Extracts few methods from utils and create codecs:
  - Available:
    - `ASCIICodec`
    - `B16Codec`
    - `B32Codec`
    - `B64Codec`
    - `B64URLCodec`
  - New or transferred methods:
    - `toAscii`
    - `fromAscii`
    - `toHex`
    - `fromHex`
    - `toBase32`
    - `fromBase32`
    - `toBase64`
    - `fromBase64`
    - `toBase64Url`
    - `fromBase64Url`
  - New constants:
    - `ascii`
    - `base16`
    - `base16lower`
    - `base32`
    - `base32lower`
    - `base64`
    - `base64url`
- New example: `otpauth_parser.dart`. It can decode migration string from Google Authenticator and parse any valid otpauth string.
- Updates benchmarks

# 1.9.0

- Adds SCRYPT:
  - New class: `Scrypt`
  - New method: `scrypt`
- Changes in `PBKDF2` and extensions:
  - parameter type of `keyLength`
  - use default iterations = 1000
  - adds validation in the constructor
  - adds global `pbkdf2` function

# 1.8.1

- Improves `dart run` using `@pragma('vm:prefer-inline')`
- Adds new methods:
  - `crc64sum`
  - `xxh64sum`
  - `xxh3sum`
  - `xxh128sum`
- Removes methods:
  - `xxh128code`

# 1.8.0

- Adds xxHash64
  - New class: `XXHash64`
  - New constants: `xxh64`, `xxh64code`
  - String extension: `xxh64code`
- Adds xxHash32
  - New class: `XXHash32`
  - New constants: `xxh32`, `xxh32code`
  - String extension: `xxh32code`
- Adds XXH3-64
  - New class: `XXH3`
  - New constants: `xxh3`, `xxh3code`
  - String extension: `xxh3code`
- Adds XXH3-128
  - New class: `XXH128`
  - New constants: `xxh128`, `xxh128code`
  - String extension: `xxh128code`
- Internal changes:
  - Removes the parameters from `$finalize` method in `BlockHash`
  - Uses `>>>` instead of `>>`
- Uses Hash Rate instead of Runtime for benchmarks

# 1.7.0

- Renames `Argon2Security.small` -> `Argon2Security.little`
- Adds `Argon2Security.optimize` method to find optimal parameters for a desired runtime.
- Define `KeyDerivator` and extend it for `Argon2`
- Modify internal structure of `Argon2` to make it faster.
- Implement `reset` functionality for all hash sinks.
- Define and use `BlockHashBase` for some algorithms.
- Renames `BlockHash` -> `BlockHashSink`
- Replaces the RFC links to ietf domain.
- Adds `PBKDF2` key derivator.
- Adds extension to `HMAC` to create `PBKDF2` instance.
- Define `MACHashBase` and `MACSinkBase` for Message Authentication Code generators.
- Reset features for `crc16`, `crc32`, `crc64`, `adler32`, and `hmac` internal sinks.
- Enhance `blake2b` and `blake2s` for MAC generation
- **Breaking change**:
  - Accept number of bytes instead of bits for `Blake2b` and `Blake2s`
  - Removes all `Blake2b.of##` and `Blake2s.of##` methods

# 1.6.1

- Fixes enum name getter usage issue for Dart < 2.15.0

# 1.6.0

- Optimize Argon2 (Now it is 6 times faster than 1.5.0)
- Support for Argon2 in Node platform (TODO: requires optimization)
- Renames `Argon2Context` -> `Argon2` with the following change:
  - `convert()` will generate password hash and return an `Argon2HashDigest`
  - `encode()` will generate password hash and return argon2 encoded string.
  - `toInstance()` is renamed to `instance` to get a singleton instance.
  - The method `encode()` is renamed to `convert()` inside the `instance`.
- Adds `Argon2Security` exposing some default parameter choices which can be used with these quick access functions:
  - `argon2d`
  - `argon2i`
  - `argon2id`
- Argon2 will now return the `Argon2HashDigest`, containing a few changes over `HashDigest`:
  - `encoded()` will return the argon2 hash as encoded format.
  - `toString()` will return the encoded hash instead of the password hash.
- Implement custom `toBase64` and `fromBase64` in utils for faster conversion without padding.
- Changes to `HashDigest`:
  - merge `base64` and `base64url` methods into one.
  - uses custom base64 conversion that does not include `=` padding.
  - removes `lantin1`

# 1.5.0

- Fixes issues with web platform
- Adds web support to `blake2b`
- Adds Argon2, the [Password Hashing Competition](https://www.password-hashing.net/) winner.

# 1.4.0

- Modifies the internal structure for better accessibility
- Fixes stream binding issue in `HashBase`
- Removes a lot of string extensions. Remaining ones are:
  - `sha512digest`
  - `sha256digest`
  - `sha224digest`
  - `sha3_512digest`
  - `sha3_384digest`
  - `sha3_256digest`
  - `sha3_224digest`
  - `sha1digest`
  - `md5digest`
  - `crc32code`
- Accepts file input in `HashBase`
- Accepts `salt` and `personalization` values with `Blake2s` and `Blake2b`

# 1.3.0

- Reduces memory overhead by utilizing the buffer in all `BlockHash`
- Fixes broken sha512 hash fo web VM
- New features:
  - `blake2s`
  - `blake2b`

# 1.2.0

- New features available:
  - `crc16`
  - `crc32`
  - `crc64`
  - `adler32`

# 1.1.0

- Adds `String` extensions for convenient use all algorithms.
- Renames functions:
  - `sha512sum224` -> `sha512t224sum`
  - `sha512sum256` -> `sha512t256sum`
- Renames function for `HashBase`:
  - `HashBase.stream` -> `HashBase.consume`
  - `HashBase.stringString` -> `HashBase.consumeAs`
- Modifies the internal `HashDigestSink`:
  - Implements `ByteConversionSink` instead of extending `Sink<List<int>>`
  - Use `addSlice` instead of `add`
- Improves performance of some algorithms

# 1.0.0

- First release
