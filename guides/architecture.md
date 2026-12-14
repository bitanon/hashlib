# Architecture

This guide is for people who change hashlib itself. It shows where the
code lives, how a call reaches an algorithm, and the rules that keep every
algorithm fast and the same on every platform. [AGENTS.md](../AGENTS.md)
holds the full rules.

## Where the code lives

```text
lib/
  hashlib.dart, codecs.dart, random.dart   the three public libraries
  src/
    hashlib.dart          exports every public file
    <algo>.dart           the public wrapper of one algorithm
    algorithms/<family>/  the sinks: the algorithms themselves
    core/                 the bases, HashDigest, Uint64, wipe, KeyCopy
    random/               the generators and UUIDs, split per platform
```

`codecs.dart` only re-exports [convertlib](https://pub.dev/packages/convertlib),
which does all the hex, Base64 and text encoding. `HashDigest` extends
convertlib's `ByteCollector`, which gives it `hex()`, `base64()` and the
other formats.

## From a call to a digest

A public algorithm is a `const` instance of a private class, in
`lib/src/<algo>.dart`:

```dart
const BlockHashBase sha256 = _SHA256();

class _SHA256 extends BlockHashBase {
  const _SHA256();

  @override
  final String name = 'SHA-256';

  @override
  SHA256Hash createSink() => SHA256Hash();
}
```

Every call goes through a sink. `sha256.string(text)` encodes the text,
makes a sink with `createSink()`, adds the bytes, and returns
`sink.digest()`:

```mermaid
flowchart LR
  call["sha256.string(text)"] --> sink["createSink()"]
  sink --> add["add(bytes)<br/>HashDigestSink checks the range"]
  add --> process["$process(chunk, start, end)<br/>BlockHashSink fills blocks"]
  process --> update["$update(block)<br/>the algorithm mixes a block"]
  update --> fin["digest()<br/>$finalize() pads and outputs"]
  fin --> digest["HashDigest"]
```

The bases, in `lib/src/core/`:

| Class                                 | Role                                                                     |
| ------------------------------------- | ------------------------------------------------------------------------ |
| `HashBase`                            | the `const` algorithm: `convert`, `string`, `bind`, the streams          |
| `HashDigestSink`                      | one message's state: `add`, `digest`, `reset`, `dispose`                 |
| `BlockHashBase`, `BlockHashSink`      | hashes with blocks: buffering, `$update` per block, `.hmac` and the KDFs |
| `MACHash`, `MACHashBase`, `MACSinkBase` | a MAC before and after its key                                         |
| `KeyDerivatorBase`                    | password hashes and KDFs with their parameters set                       |
| `HashDigest`                          | the result: bytes, formats, `isEqual`, `dispose`                         |

The `$` members (`$process`, `$update`, `$finalize`) are public so that
subclasses in other files can override them, and they are part of the
frozen API like every other exported name.

## Two implementations of 64-bit algorithms

JavaScript has no 64-bit integers. An algorithm built on 64-bit words has
two sinks, `<name>_64bit.dart` for the VM and `<name>_32bit.dart` for the
web, and a dispatcher file that picks one when the app is compiled:

```dart
export 'blake2b_64bit.dart' if (dart.library.js_interop) 'blake2b_32bit.dart';
```

`dart.library.js_interop` is true on dart2js and on dart2wasm, so both run
the 32-bit sink. The 32-bit sinks keep each 64-bit word as two 32-bit
halves, using the `Uint64` register class in `lib/src/core/uint64.dart`.
The two must give the same output: a change to one is a change to both,
and the tests in `test/platform/` compare them on the VM.

`dart:io` is never imported by shared code. File hashing
(`hash_base_io.dart`) and the random generators pick their platform file
the same way, with a conditional export.

## Speed

The VM comes first. The sinks keep their state in `Uint32List` or
`Uint64List`, copy it into local `int` variables for the length of an
`$update`, and write it back once. Buffers are made once, in the
constructor, and reused by `reset()`. Every such trick, with what it was
measured to give, is in the shared
[optimize skill](https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/optimize/SKILL.md).

## Secrets

The APIs that take secrets copy a key once (`KeyCopy`), zero their copies
and working buffers with `wipe()` before they return, and throw a
`StateError` after `dispose()`. Plain hashes do not wipe, so they stay
fast. [Secrets in memory](secrets-and-memory.md) describes the behavior
users see.

[All guides](README.md) · Next: [Contributing](contributing.md)
