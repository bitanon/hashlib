# Choosing an algorithm

hashlib has dozens of algorithms because hashing serves many jobs, and each
job has its own rules. Start from what you want to do:

| You want to                                         | Use                              | Guide                                                     |
| --------------------------------------------------- | -------------------------------- | --------------------------------------------------------- |
| Fingerprint data, find changes, build a cache key   | a cryptographic hash: `sha256`   | [Hashing data](hashing.md)                                |
| Store a password and check it at login              | a password hash: `argon2id`      | [Storing passwords](passwords.md)                         |
| Prove a message comes from someone with a key       | a MAC: `sha256.hmac`             | [Message authentication](macs.md)                         |
| Turn one secret into several keys                   | a key derivation: `hkdf`         | [Deriving keys](key-derivation.md)                        |
| Make two-factor login codes                         | `TOTP` or `HOTP`                 | [One-time passwords](one-time-passwords.md)               |
| Make a token, a salt or a key                       | secure random: `randomBytes`     | [Random values and UUIDs](random-and-uuid.md)             |
| Give a record an ID                                 | `uuid.v4()` or `uuid.v7()`       | [Random values and UUIDs](random-and-uuid.md)             |
| Catch corruption on a disk or a network             | a checksum: `crc32`              | [Checksums and fast hashes](checksums-and-fast-hashes.md) |
| Key a hash table or find duplicates                 | a fast hash: `xxh3`              | [Checksums and fast hashes](checksums-and-fast-hashes.md) |

The table splits on one question first: **could someone try to fool
you?** If an attacker may choose the input, forge a value or guess a
secret, you need an algorithm built to resist them. Checksums and fast
hashes are not: anyone can make two inputs with the same CRC or xxHash.

## Cryptographic hashes

- **`sha256`** is the safe default. Every platform and language has it,
  and most formats and protocols that name a hash name it.
- **`sha512`** is about 1.6 times as fast as `sha256` for large inputs on
  the VM, as [BENCHMARK.md](../BENCHMARK.md) shows, because it works on
  64-bit words. Its digest is 64 bytes; `sha512t256` cuts it to 32.
- **`blake2b256`** and **`blake2b512`** are about three times as fast as
  `sha256` for large inputs on the VM, and have a key and a variable
  length built in.
- **`blake3`** has a key, a key derivation and output of any length built
  in, as [Deriving keys](key-derivation.md) shows.
- **`sha3_256`** and the other SHA-3 hashes are the newer NIST standard,
  built unlike SHA-2. `keccak256` is the version Ethereum uses, which pads
  differently and gives other digests.
- **`sm3`** and **`streebog256`** are national standards of China and
  Russia, for systems that require them.

Avoid **`md5`**, **`sha1`**, **`md4`** and **`md2`** for anything an
attacker can touch: collisions for them are known. Use them only to match
an existing format, such as a file listing with MD5 sums.

The web runs 64-bit hashes on 32-bit code, so the speeds above hold for
the VM only. [Performance and platforms](performance-and-platforms.md)
explains how to measure the web.

## Password hashes

Pick the first one your system allows:

1. **`argon2id`**: the current recommendation of OWASP and RFC 9106. It
   needs memory as well as time, which makes guessing on graphics cards
   expensive.
2. **`scrypt`**: also needs memory; common in older systems.
3. **`bcrypt`**: widely supported, but it reads only the first 72 bytes of
   a password.
4. **`pbkdf2`**: needs time but little memory. Use it where a standard
   requires it.

Never store `sha256(password)`, with a salt or without one: a plain hash
is fast, so an attacker can try billions of guesses a second.

## Digest size

A digest of 256 bits (32 bytes) is enough for nearly every use. Longer
digests, such as `sha512` and `sha3_512`, give more margin. Shorter ones,
such as `blake2b160` or a cut SHA-512, fit tight formats but leave less
margin against collisions. Do not cut a digest yourself where a variant of
the right size exists: `sha512t256` is a different hash from the first 32
bytes of `sha512`, and other systems expect the variant.

[All guides](README.md) · Next: [Hashing data](hashing.md)
