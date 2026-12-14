# Message authentication

A message authentication code (MAC) is a hash that needs a key. The sender
computes a tag from the key and the message and sends both; the receiver,
who has the same key, computes the tag again and compares. Anyone without
the key can change the message but cannot make a tag that matches.

A MAC proves the message came from someone with the key and was not
changed. It does not hide the message: encrypt it for that, with
[cipherlib](https://pub.dev/packages/cipherlib).

## HMAC

HMAC turns any cryptographic hash into a MAC. Every block hash has an
`.hmac` getter; `by` takes the key as bytes, and `byString` as text:

```dart
final mac = sha256.hmac.by(key);
final tag = mac.string('transfer 100 coins');
```

The receiver checks a tag with `verify`, which compares in constant time:

```dart
final ok = mac.verify(receivedTag, toUtf8('transfer 100 coins'));
```

Never compare a tag with `==` on its hex string or a loop of your own: the
time it takes tells an attacker how much of a forged tag is right.

A MAC made with `by` keeps its own copy of the key. Call `dispose()` when
you are done, which zeroes that copy; a disposed MAC throws
`StateError: Bad state: The key is disposed` when used again:

```dart
mac.dispose();
```

For one message, `sign` and `verify` on the HMAC itself take the key each
time and leave no copy behind:

```dart
final tag = sha256.hmac.sign(key, message);
sha256.hmac.verify(key, tag.bytes, message); // true
```

`hmac_sha256` is a constant for `sha256.hmac`. This matches the well-known
example of HMAC-SHA256:

```dart
sha256.hmac.byString('key').string('The quick brown fox jumps over the lazy dog');
// f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8
```

A MAC takes input the way a hash does: `convert`, `string`, a sink from
`createSink()`, and streams through `bind`.

### Keys

Make the key with `randomBytes(32)` from `package:hashlib/random.dart`, or
derive it with [HKDF](key-derivation.md). A key as long as the digest is
enough; a shorter one is weaker, and a password is not a key. HMAC accepts
keys of any length, so it does not stop you from using a weak one.

## BLAKE2 and BLAKE3

BLAKE2 and BLAKE3 take a key directly, with no HMAC around them:

```dart
blake2b256.mac.by(key).string('message'); // key of up to 64 bytes
blake2s256.mac.by(key).string('message'); // key of up to 32 bytes
blake3.mac.by(key32).string('message'); // key of exactly 32 bytes
```

`blake2b256.mac.by` also takes a 16-byte `salt` and a 16-byte `aad`, which
change the tag without changing the key.

## Poly1305

Poly1305 is very fast, but a key may sign **one** message only: two tags
made with the same 32-byte key let anyone forge more. It is made for
protocols that derive a fresh key for each message, such as
ChaCha20-Poly1305:

```dart
poly1305auth(message, oneTimeKey32);
```

This is the example from RFC 8439, section 2.5.2:

```dart
final key = fromHex(
    '85d6be7857556d337f4452fe42d506a80103808afb0db2fd4abff6af4149f51b');
poly1305auth(toUtf8('Cryptographic Forum Research Group'), key);
// a8061dc1305136c6c22b8baf0c0127a9
```

For a key that you keep and use many times, use HMAC or a BLAKE MAC.

## Which MAC

| MAC                      | Key                 | Use it when                                   |
| ------------------------ | ------------------- | --------------------------------------------- |
| `sha256.hmac`            | any length; use 32+ | a format or protocol names HMAC, or by default |
| `blake2b256.mac`         | up to 64 bytes      | both sides have BLAKE2                        |
| `blake3.mac`             | 32 bytes            | both sides have BLAKE3                         |
| `poly1305`               | 32 bytes, once      | a protocol derives a new key per message      |

[All guides](README.md) · Next: [Deriving keys](key-derivation.md)
