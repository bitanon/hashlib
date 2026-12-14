# Building on hashlib

hashlib's algorithms share a few base classes. Code written against them
takes any hash, MAC or key derivation, and a hash of your own built on them
gets every call the others have.

## Code that takes any hash

Every hash is a `HashBase`, so a function can take the algorithm as a
parameter:

```dart
HashDigest fingerprint(HashBase algo, List<int> data) => algo.convert(data);

fingerprint(md5, toUtf8('abc')); // 900150983cd24fb0d6963f7d28e17f72
fingerprint(blake3, toUtf8('abc'));
```

The other bases work the same way:

| Base               | What it is                                    | Examples                                  |
| ------------------ | --------------------------------------------- | ----------------------------------------- |
| `HashBase`         | any hash, checksum or keyed MAC instance      | `sha256`, `crc32`, `sha256.hmac.by(key)`  |
| `BlockHashBase`    | a hash with blocks, which HMAC and HKDF take  | `sha256`, `blake2b512`, `sm3`             |
| `MACHash`          | a MAC before it has a key: call `by(key)`     | `sha256.hmac`, `blake3.mac`, `poly1305`   |
| `KeyDerivatorBase` | a key derivation with its parameters set      | `Argon2(...)`, `sha256.pbkdf2(...)`       |

A function that takes a `MACHash` lets the caller pick HMAC or a BLAKE MAC:

```dart
String tagWith(MACHash algo, List<int> key, String message) {
  final mac = algo.by(key);
  try {
    return mac.string(message).hex();
  } finally {
    mac.dispose();
  }
}
```

To pick an algorithm by a name from a config file, keep a map of the ones
you allow. An allow-list keeps a config from choosing a weak hash:

```dart
const hashes = <String, BlockHashBase>{
  'sha256': sha256,
  'sha512': sha512,
  'blake2b512': blake2b512,
};
final algo = hashes[name] ?? (throw ArgumentError('Unknown hash: $name'));
```

## A hash of your own

A hash has two parts: a `HashBase`, which is the `const` algorithm, and a
`HashDigestSink`, which takes the input and holds the state. This is
FNV-1a, a simple 32-bit hash:

```dart
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';

final class Fnv1a32 extends HashBase<Fnv1a32Sink> {
  const Fnv1a32();

  @override
  String get name => 'FNV-1a/32';

  @override
  Fnv1a32Sink createSink() => Fnv1a32Sink();
}

final class Fnv1a32Sink extends HashDigestSink {
  int _h = 0x811C9DC5;

  @override
  int get hashLength => 4;

  @override
  void reset() {
    _h = 0x811C9DC5;
    super.reset();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    int h = _h;
    for (int i = start; i < end; i++) {
      h = ((h ^ (chunk[i] & 0xFF)) * 0x01000193) & 0xFFFFFFFF;
    }
    _h = h;
  }

  @override
  Uint8List $finalize() => Uint8List(4)..buffer.asByteData().setUint32(0, _h);
}
```

The sink gets each piece of input in `$process`, and makes the digest
bytes once in `$finalize`. `HashDigestSink` does the rest: it checks
ranges, closes the sink after `digest()`, and throws on use after close or
`dispose()`. `HashBase` adds `convert`, `string`, `bind`, the streams and,
on the VM, `file`:

```dart
const fnv = Fnv1a32();
fnv.convert([]); // 811c9dc5
fnv.string('a'); // e40c292c
fnv.string('foobar'); // bf9cf968
await fnv.bind(Stream.fromIterable([toUtf8('foo'), toUtf8('bar')])).first;
// bf9cf968, the same as one piece
```

These are the published FNV-1a test values; check a hash of your own
against its standard's vectors in the same way.

A hash that works on fixed blocks, as most cryptographic hashes do,
extends `BlockHashBase` and `BlockHashSink` instead. `BlockHashSink`
collects the input into blocks and calls `$update` for each full one, so
the sink only mixes blocks and pads the last one. A `BlockHashBase` also
gets `.hmac`, `.hkdf` and `.pbkdf2`. Read
[Architecture](architecture.md) and the sinks in `lib/src/algorithms/`
before writing one.

[All guides](README.md) · Next: [Architecture](architecture.md)
