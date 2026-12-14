# Deriving keys

A key derivation function turns one secret into the keys you need: a key
for encryption and another for a MAC, one key per user or per session, or
a key of the length a cipher wants. Each derived key looks unrelated to the
others, so leaking one does not leak the rest.

The secret has to be strong already: a random key, or a shared secret from
a key exchange. To make a key from a password, use a password hash, as
[Storing passwords](passwords.md#scrypt-and-pbkdf2) shows, and derive from
its output.

## HKDF

HKDF (RFC 5869) is the standard choice. `hkdf` uses HMAC-SHA256:

```dart
final key = hkdf(
  secret,
  salt: salt,
  info: toUtf8('aes key'),
  keyLength: 16,
);
```

- **`info`** names what the key is for. Different `info` gives an
  unrelated key from the same secret, so one secret can serve many uses:

  ```dart
  final encKey = hkdf(secret, info: toUtf8('enc'), keyLength: 32);
  final macKey = hkdf(secret, info: toUtf8('mac'), keyLength: 32);
  ```

- **`salt`** is optional. A random salt, which need not be secret, makes
  HKDF stronger when the secret is not uniformly random, such as the output
  of a key exchange. Without one, HKDF uses zero bytes.
- **`keyLength`** is 32 bytes by default, and at most 255 times the hash
  length (8160 bytes for SHA-256).

HKDF over another hash comes from the hash:

```dart
sha512.hkdf(salt: salt, info: info, keyLength: 64).convert(secret);
```

The `HKDF` class also has the two steps of RFC 5869 apart: `extract`
makes a pseudorandom key from the secret, and `expand` stretches one into
output keys. This is test case 1 of RFC 5869:

```dart
final okm = hkdf(
  fromHex('0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b'),
  salt: fromHex('000102030405060708090a0b0c'),
  info: fromHex('f0f1f2f3f4f5f6f7f8f9'),
  keyLength: 42,
);
// 3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf34007208d5b887185865
```

## BLAKE3 key derivation

BLAKE3 has a key derivation of its own. The context string names the
application and the purpose, and should be fixed in your code, unique and
never made from user input:

```dart
final kdf = blake3.deriveKey('example.com 2026-12 session keys');
final key = kdf.convert(secret); // 32 bytes
```

`blake3.of(64).deriveKey(context)` gives 64 bytes instead.

## Output of any length

SHAKE and BLAKE3 are extendable-output functions (XOFs): they give as many
bytes as you ask for, and a shorter output is the start of a longer one:

```dart
shake256.of(64).convert(seed); // 64 bytes
blake3.of(64).convert(seed); // 64 bytes
```

`shake128generator(seed)` and `shake256generator(seed)` return an endless
`Iterable<int>` of bytes. Take what you need, and never call `toList()` on
the whole of it:

```dart
shake128generator(toUtf8('seed')).take(8).toList();
// [37, 98, 147, 71, 88, 146, 66, 118]
```

A XOF is not a password hash: it is fast, so use it only on a secret that
is already strong.

[All guides](README.md) · Next: [One-time passwords](one-time-passwords.md)
