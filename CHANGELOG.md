# _next_

- Bump `convertlib` to `^3.8.0`
- Fix `fileSync` to read from `start`, stop at `end`, and stop at the end of
  the file; it ignored `start`, read past `end`, and never returned when `end`
  was past the end of the file
- Fix `HashlibRandom.nextBool` to return `true` half the time; it returned
  `true` only about 1 time in 16
- Fix `HashlibRandom.nextString` and `randomString` to pick every allowed
  character with equal probability; mapping one byte per character made some
  characters up to 25% more likely than others
- Compare keys in constant time in `verify` of Argon2, bcrypt, scrypt and
  PBKDF2; it stopped at the first mismatching byte
- Fix random UUIDs and seeds to use the full range: `nextInt(0xFFFF)` and
  `nextInt(0xFFFFFFFF)` never returned the top value, so some bits were
  slightly biased
- Set the multicast bit in the random node of `uuid.v1` and `uuid.v6`, as
  RFC 9562 section 6.10 requires
- Document that `HashlibRandom.secure` and `RNG.secure` ignore a seed
- Document the bcrypt cost range (0 to 31) and that `$2x` is hashed like the
  other versions, without PHP's sign-extension bug
- Add `TOTP.verify(code, window: 1)` to check a code against the current
  period and its neighbors
- Add `HOTP.uri` and `TOTP.uri`: the `otpauth://` Key Uri Format string that
  authenticator apps read from a QR code, using `label` and `issuer`
- Make `adler32` about 1.5x faster on large inputs by reducing its sums once
  every 5552 bytes instead of on every byte
- Accept Argon2 encoded strings without `$v=` as version 1.0 (`0x10`), as the
  reference implementation does; they threw `Unknown version`
- [**Breaking Changes**] (from `convertlib` 3.7.0)
  - `HashDigest.bigInt()` now defaults to `Endian.big`, matching `number()`.
    Pass `endian: Endian.little` to get the old values.
  - `fromHex` (re-exported from `package:hashlib/codecs.dart`) now throws a
    `FormatException` on input values outside `0..255`.
- [**Breaking Changes**]
  - Fix Argon2 tags longer than 64 bytes to follow RFC 9106: the last block of
    the variable-length hash is now a BLAKE2b of the remaining length, not a
    truncated 64-byte BLAKE2b. Tags over 64 bytes whose length is not a
    multiple of 32 change and now match other Argon2 implementations; tags of
    up to 64 bytes are unchanged.
  - `HashlibRandom.nextBetween(low, high)` now includes `high`, as documented;
    it used to exclude it, so `nextBetween(0, 1)` always returned 0. A range
    spanning more than 2^32 values now throws an `ArgumentError` instead of
    silently covering only its first 2^32 values.
  - `RNG.md5` now generates from MD5; it used MD4. Seeded `RNG.md5`
    sequences change.
  - `adler32` now reads each input value as a byte (`& 0xFF`), like every
    other algorithm; it summed values above 255 as they were, so strings with
    code units above 255 hashed differently from their bytes.
  - `adler32.name` is now `'ADLER-32'`; it was misspelled `'ALDER-32'`.
  - `Bcrypt` and `uuid.v8` now read a salt or nonce that is a typed-data view
    from the view's own bytes; they read from the start of its buffer, so a
    bcrypt hash made with such a salt could never be verified.
  - `bcryptVerify` now throws a `FormatException` when the hash part is not
    53 characters; it threw a `TypeError` or `RangeError`, or returned `false`
    for a salt with no hash.
  - `PBKDF2`, `pbkdf2`, `Scrypt` and `scrypt` now throw `ArgumentError`
    instead of `StateError` for out-of-range parameters, like Argon2 and
    bcrypt.
  - `HashlibRandom.nextDouble` now returns a value in `[0, 1)` with 53 bits
    of precision from two draws; it divided one 32-bit draw by `0xFFFFFFFF`,
    so it could return `1.0`. Seeded `nextDouble` sequences change.
  - `HOTP` and `TOTP` now throw an `ArgumentError` unless `digits` is between
    4 and 10; it was checked only by asserts, which release builds drop.
    Values above 10 used to work but only added leading zeros.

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
