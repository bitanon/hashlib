# Getting started

This guide installs hashlib, hashes text and bytes, reads the result in the
format you need, and compares two results the safe way.

## Install

```sh
dart pub add hashlib
```

One import brings in every algorithm:

```dart
import 'package:hashlib/hashlib.dart';
```

Two more libraries come with it. `codecs.dart` re-exports
[convertlib](https://pub.dev/packages/convertlib), for hex, Base64 and
UTF-8, and `random.dart` holds secure random values and UUIDs:

```dart
import 'package:hashlib/codecs.dart'; // toHex, fromHex, toUtf8, ...
import 'package:hashlib/random.dart'; // randomBytes, uuid, HashlibRandom
```

hashlib is pure Dart, so the same code runs on the VM, in Flutter and on the
web.

## Hash something

A hash turns any input into a short value of a fixed size, its digest. The
same input always gives the same digest, and a change of one bit gives a
different one:

```dart
final digest = sha256.string('Happy Hashing!');
print(digest); // d8d0b2ef14c59a9b51c7729e8cc80507eb3846e69f4f789b42da1d9aae3d5a04
```

`string` encodes the text as UTF-8 first. Bytes go in through `convert`:

```dart
sha256.convert([1, 2, 3]);
sha256.convert(toUtf8('Happy Hashing!')); // the same digest as above
```

Each hash also has a shortcut that returns the hex string at once:

```dart
sha256sum('Happy Hashing!'); // 'd8d0b2ef...'
```

Every hash in hashlib has the same calls: swap `sha256` for `sha3_256`,
`blake2b512`, `md5` or any other, and the code stays the same.

## Read the digest

A `HashDigest` holds the bytes and converts them to text:

```dart
digest.hex(); // 'd8d0b2ef14c5...'
digest.base64(); // '2NCy7xTFmptRx3KejMgFB+s4RuafT3ibQtodmq49WgQ='
digest.bytes; // a Uint8List of 32 bytes
digest.length; // 32
```

Printing a digest prints its hex. The other formats of convertlib are there
too, such as `base32()`, `base58()` and `bigInt()`.

## Compare digests

To check a digest against one you stored or received, use `isEqual`. It
takes another digest, a byte list or a hex string in either case, and it
takes the same time wherever the two differ:

```dart
digest.isEqual(digest.hex()); // true
digest.isEqual(storedBytes);
```

`==` is true only for another `HashDigest` with the same bytes, so
`digest == digest.bytes` is false. Never compare hex strings or byte lists
with `==` or a loop of your own when an attacker picks one side: the time
the comparison takes tells them how many leading characters match.

## Large inputs

To hash a file or a stream, feed it in chunks. The digest is the same as
hashing it all at once:

```dart
final sink = sha256.createSink();
sink.add(firstChunk);
sink.add(nextChunk);
final digest = sink.digest();
```

On the VM, `sha256.file(File('backup.tar'))` reads and hashes a file for
you. [Hashing data](hashing.md) covers sinks, streams and files in full.

## Next

- [Choosing an algorithm](choosing-an-algorithm.md): which of the many
  algorithms fits your task.
- [Storing passwords](passwords.md): never store a plain hash of a
  password.
- The runnable [showcase](../example/showcase_example.dart) and
  [examples](../example/).

[All guides](README.md) · Next: [Choosing an algorithm](choosing-an-algorithm.md)
