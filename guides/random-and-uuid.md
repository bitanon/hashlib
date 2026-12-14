# Random values and UUIDs

`package:hashlib/random.dart` makes random bytes, numbers and strings, and
UUIDs of every version.

```dart
import 'package:hashlib/random.dart';
```

## Secure random values

Keys, salts, nonces, tokens and secrets need values no one can predict.
The helpers use the platform's secure generator unless you name another:

```dart
randomBytes(16); // a Uint8List of 16 bytes: a salt or a key
randomNumbers(4); // a Uint32List of 4 numbers
randomString(32, lower: true, upper: true, numeric: true); // a token
```

`randomString` picks from the character groups you turn on (`lower`,
`upper`, `numeric`, `punctuations`, `controls`), and takes a `whitelist`
or `blacklist` of character codes too. `fillRandom(buffer)` fills a buffer
you already have.

For many values in a row, keep one generator:

```dart
final rng = HashlibRandom.secure();
rng.nextBetween(1, 6); // a die roll, both ends included
rng.nextBytes(32);
rng.nextDouble(); // in [0, 1)
```

`nextBetween` takes a range of at most 2^32 values. Its bias toward some
values is below 1 in 2 million.

## Seeded generators

The other generators of `RNG` (`system`, `keccak`, `sha256`, `md5`,
`xxh64`, `sm3`) take a seed and give the same values for the same seed:

```dart
final a = HashlibRandom(RNG.keccak, seed: 42);
final b = HashlibRandom(RNG.keccak, seed: 42);
a.nextInt() == b.nextInt(); // true
```

That suits tests, simulations and procedural content. **None of them is
secure**: a little of their output gives away all that follows. Never use
them for keys, salts, nonces, tokens or passwords. `RNG.secure` ignores a
seed.

## UUIDs

A UUID is a 128-bit ID, written as 36 characters. It is unique, not
secret: never use one as a password or a session token.

```dart
uuid.v4(); // random
uuid.v7(); // time first, then random
uuid.v5(namespace: Namespace.url.value, name: 'https://bitanon.dev');
// a8f93a3d-a8ea-5d53-a0b5-f76b367adbe1
```

| Version | Made from                       | Use it for                                          |
| ------- | ------------------------------- | --------------------------------------------------- |
| `v4`    | random bits                     | IDs in general                                      |
| `v7`    | the time in ms, then random     | database keys: new IDs sort after old ones          |
| `v5`    | SHA-1 of a namespace and a name | the same ID for the same name, every time           |
| `v3`    | MD5 of a namespace and a name   | matching a system that already uses v3              |
| `v6`    | the time, then a node and clock | time-ordered IDs in the v1 layout                   |
| `v1`    | the time, a node and a clock    | matching a system that already uses v1; prefer `v6` |
| `v8`    | a 16-byte nonce you give        | your own layout                                     |

`v3` and `v5` give the same UUID for the same namespace and name.
`Namespace` has the standard ones: `dns`, `url`, `oid` and `x500`, plus
`nil` and `max`:

```dart
uuid.v3(namespace: Namespace.dns.value, name: 'bitanon.dev');
// ad24dbc5-8e10-3f11-aaa1-91fdf7f4110b
```

The time-based versions take `utc:` for a time other than now, which is
handy in tests. `v1` and `v6` use a random node ID unless you give
`node:`, so they do not reveal the computer's network address.

[`example/random_example.dart`](../example/random_example.dart) prints
every version and the generators.

[All guides](README.md) · Next: [Checksums and fast hashes](checksums-and-fast-hashes.md)
