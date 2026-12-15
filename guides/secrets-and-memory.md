# Secrets in memory

A password, a key or a derived key can outlive its use in memory: in a
buffer the garbage collector has not reused yet, or in a crash dump. hashlib
zeroes the copies of secrets it makes, and gives you `dispose()` for the
ones it has to keep. This guide says what is wiped, what you have to wipe,
and what no Dart code can wipe.

## What hashlib wipes for you

The APIs that take secrets zero their working memory and their copies of
the secret before they return:

- the password hashes: Argon2, scrypt, bcrypt and PBKDF2;
- HKDF;
- the MACs: HMAC, the BLAKE2 and BLAKE3 MACs, and Poly1305;
- HOTP and TOTP;
- the text versions: a KDF's `string(password)` and a MAC's
  `byString(key)` zero the bytes they encoded the text into.

Plain hashes do not wipe: `sha256.convert` and the rest stay as fast as
they can be. To hash a secret with a plain hash, use a sink and dispose
it:

```dart
final sink = sha256.createSink();
sink.add(secret);
final digest = sink.digest();
sink.dispose(); // zeroes the sink's buffer and state
```

## Objects that keep a key: dispose()

Some objects hold a key for as long as you use them: a MAC from `by(key)`,
`HOTP`, `TOTP` and an `Argon2` made with a `key:`. Each holds its own copy,
made when you created it; your list is never changed. Call `dispose()` when
you are done:

```dart
final mac = sha256.hmac.by(key);
final tag = mac.convert(message);
mac.dispose(); // zeroes the MAC's copy of the key
```

After `dispose()` the object cannot be used. A call throws a `StateError`
instead of carrying on with a zeroed key:

```text
StateError: Bad state: The key is disposed
```

For a single tag, `sha256.hmac.sign(key, message)` and
`sha256.hmac.verify(key, tag, message)` make the copy, use it and dispose
it in one call.

## Derived keys and tags

A `HashDigest` that holds a secret, such as an HKDF output or a raw
password hash, can zero its bytes too:

```dart
final key = hkdf(secret, info: toUtf8('enc'), keyLength: 32);
useKey(key.bytes);
key.dispose(); // every list that shares the bytes now reads zeros
```

Text made from the bytes earlier, such as `key.hex()`, is a `String`, and
cannot be zeroed.

Your own lists are yours to clear. Zero a key or a password you read into
a `Uint8List` with `fillRange(0, list.length, 0)` when you are done with
it.

## What cannot be wiped

- **Strings.** A Dart `String` cannot be changed, so a password that
  arrives as text stays in memory until the garbage collector reuses the
  space. Read secrets as bytes where you can.
- **Copies the runtime made.** A garbage collector may move a list and
  leave the old copy behind, and an encoder may leave a scratch buffer.
  Wiping lowers the number of copies; it cannot promise none is left.
- **Other code.** A secret you pass to another package, or print, or log,
  is out of hashlib's reach.

## Timing

How long an operation takes can leak a secret too:

- Compare digests and tags with `isEqual` or `verify`, which take the same
  time wherever the inputs differ. `==` on hex strings, or a loop that stops
  at the first difference, leaks how much of a guess is right.
- Pure Dart makes no promise of constant time: the compilers and the CPU
  decide. Weigh that where an attacker can time many operations closely.
- MD2, Whirlpool and Streebog look up tables at positions that depend on
  the data, which a cache-timing attack can read. Argon2d and scrypt read
  memory at addresses that depend on the password, and bcrypt looks up its
  S-boxes at positions that depend on it; prefer `argon2id`.

[SECURITY.md](../SECURITY.md) describes the security model and how to
report a vulnerability.

[All guides](README.md) · Next: [Performance and platforms](performance-and-platforms.md)
