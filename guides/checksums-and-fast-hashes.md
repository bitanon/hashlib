# Checksums and fast hashes

Checksums and fast hashes trade all resistance to attack for speed. They
catch accidents, such as a flipped bit on a disk or a cut download, and
spread keys over a hash table. Anyone who wants to can make two inputs
with the same value, so they never protect against a person.

Use a [cryptographic hash](hashing.md) when someone could gain from a
collision, and a [MAC](macs.md) to prove who sent a message. The
checksums and fast hashes have no `.hmac`, `.pbkdf2` or `.hkdf`, and
`HMAC`, `HOTP` and `TOTP` reject them.

## A number, not a digest

Each one also gives its value as an `int`, which is what most code stores:

```dart
crc32code('123456789').toRadixString(16); // 'cbf43926'
adler32code('Wikipedia').toRadixString(16); // '11e60398'
crc32.codeBytes(bytes); // the int of a byte list, with no digest made
```

`crc32.string(...)`, `crc32sum(...)` and the other calls of a hash work
too, and give the value as big-endian bytes.

## CRC

CRCs come in many variants with the same width but different parameters,
and each file format or protocol names its own. The defaults are:

| Function | Default variant              | Check value of `'123456789'` |
| -------- | ---------------------------- | ---------------------------- |
| `crc16`  | ARC (also IBM, ANSI, LHA)    | `bb3d`                       |
| `crc32`  | IEEE (zip, gzip, PNG, xz)    | `cbf43926`                   |
| `crc64`  | `CRC64Params.iso`            | `46a5a9388a5beffe`           |

For another variant, pass its parameters:

```dart
CRC32(CRC32Params.castagnoli).code('123456789'); // CRC-32C: e3069283
CRC16(CRC16Params.modbus).code('123456789'); // 4b37
CRC64(CRC64Params.ecma).string('123456789').hex(); // 6c40df5f0b497347
```

`CRC16Params`, `CRC32Params` and `CRC64Params` have the common variants by
name, with their aliases (`CRC32Params.iscsi` is Castagnoli). For a variant
they lack, give the polynomial yourself:
`CRC32Params(0x04C11DB7, seed: 0xFFFFFFFF, xorOut: 0xFFFFFFFF, reversed: true)`
is the IEEE CRC. A polynomial of your own builds a lookup table of 0.5 to
2 KiB for each instance.

To find which variant a format uses, compute the check value of the
ASCII text `123456789` and look it up in a CRC catalogue.

## Adler-32

Adler-32 is the checksum of zlib streams. Use it to match that format;
CRC-32 catches more errors, above all in short inputs.

## xxHash and rapidhash

For hash tables, deduplication and cache keys, use the xxHash family or
rapidhash. On large inputs, `xxh3`, `xxh128` and `rapidhash` are the
fastest hashes in hashlib, as [BENCHMARK.md](../BENCHMARK.md) shows:

```dart
xxh3code('Happy Hashing!'); // a 64-bit int
xxh3.withSeed(1).string(''); // 4dc5b0cc826f6703
xxh128.string(''); // 99aa06d3014798d86001c324468d497f
rapidhash.withSeed(7).convert(bytes);
```

- **`xxh3`** (64-bit) is the one to start with.
- **`xxh128`** gives 128 bits, for when a 64-bit value would collide too
  often, such as across billions of items.
- **`xxh32`** and **`xxh64`** are the older versions, for formats that use
  them.
- **`rapidhash`** is a newer 64-bit hash of the same kind.

A seed gives a different function, for example one per table or per run.
It is not a key: none of these hashes resists someone who wants
collisions, with a seed or without one. `xxh3.withSecret` takes a secret of your own, of 136 bytes or more.

On the web, the 64-bit values of `xxh64code`, `xxh3code` and
`xxh3.codeBytes` can lose bits above 2^53, because JavaScript numbers have
53 bits of precision. Use the hex or the bytes where the exact value
matters there, and keep seeds within 53 bits.

[All guides](README.md) · Next: [Secrets in memory](secrets-and-memory.md)
