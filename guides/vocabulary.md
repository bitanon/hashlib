# Vocabulary

The words the guides and the API use, in alphabetical order.

| Word                             | Meaning                                                                                                                                                        |
| -------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| block                            | The fixed-size piece of input most hashes mix at a time: 64 bytes for SHA-256, 128 for SHA-512. Padding fills the last one.                                    |
| checksum                         | A short value that catches accidental changes, such as CRC-32. It does not resist someone who changes data on purpose.                                        |
| collision                        | Two different inputs with the same digest. A cryptographic hash makes finding one infeasible; for MD5 and SHA-1 it is known how.                              |
| constant time                    | Taking the same time whatever the secret values are, so that timing reveals nothing. `isEqual` and `verify` compare this way.                                  |
| cryptographic hash               | A hash for which no one can find a collision, or an input for a given digest: SHA-2, SHA-3, BLAKE2, BLAKE3 and others.                                         |
| digest                           | The output of a hash, a `HashDigest` in hashlib. Also called a hash or a fingerprint.                                                                         |
| dispose                          | To zero the secrets an object holds and end it. A disposed object throws a `StateError` when used.                                                             |
| encoded hash                     | A password hash as one string that also holds the algorithm, the parameters and the salt, such as `$argon2id$v=19$m=65536,t=3,p=4$...`.                         |
| HKDF                             | A key derivation built on HMAC, from RFC 5869: it turns one secret into keys of any length.                                                                    |
| HMAC                             | A MAC built on a cryptographic hash, from RFC 2104. `sha256.hmac` is HMAC-SHA256.                                                                              |
| HOTP, TOTP                       | One-time passwords from a shared secret and a counter (HOTP) or the time (TOTP).                                                                               |
| key derivation function (KDF)    | A function that makes keys from a secret. A password hash is a KDF made slow on purpose.                                                                       |
| MAC                              | Message authentication code: a tag computed from a key and a message, which only holders of the key can make.                                                 |
| non-cryptographic hash           | A fast hash for tables and deduplication, such as xxHash, with no resistance to attack.                                                                        |
| one-time key                     | A key that may be used for one message only, such as a Poly1305 key.                                                                                           |
| password hash                    | A slow, salted KDF for storing passwords: Argon2, scrypt, bcrypt or PBKDF2.                                                                                    |
| preimage                         | An input that gives a chosen digest. A cryptographic hash makes finding one infeasible.                                                                        |
| preset                           | A named set of parameters, such as `Argon2Security.good` or `CRC32Params.castagnoli`.                                                                          |
| salt                             | Random bytes, not secret, mixed into a password hash so that equal passwords give different hashes and precomputed tables are useless.                         |
| seed                             | A starting value: it picks a variant of a fast hash, or the sequence of a deterministic random generator.                                                     |
| sink                             | The object that takes input piece by piece and holds a hash's state, from `createSink()`.                                                                      |
| tag                              | The output of a MAC.                                                                                                                                           |
| twin                             | The second, 32-bit implementation of a 64-bit algorithm, which the web runs.                                                                                   |
| UUID                             | A 128-bit identifier written as 36 characters, unique but not secret.                                                                                          |
| wipe                             | To overwrite a buffer with zeros, so that a secret does not stay in memory.                                                                                    |
| word                             | The unit of integer a hash computes on: 32 bits for SHA-256, 64 bits for SHA-512.                                                                              |
| XOF                              | Extendable-output function: a hash that gives output of any length, such as SHAKE and BLAKE3.                                                                  |

[All guides](README.md)
