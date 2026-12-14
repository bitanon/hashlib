# Hashing data

Every hash in hashlib, from `md5` to `blake3`, has the calls this guide
shows. The examples use `sha256`; any other hash works the same way.

## Text, bytes and encodings

A hash works on bytes, so text has to become bytes first. `string` uses
UTF-8 unless you pass another `Charset`, and the encoding changes the
digest:

```dart
sha256.string('café').hex(); // '850f7dc43910ff89...'  (UTF-8)
sha256.string('café', Codecs.latin1).hex(); // 'dafd66c0b98965e6...'
```

Use the encoding the other side uses; that is UTF-8 almost everywhere. Text
that the encoding cannot hold throws a `FormatException`, and so does an
unpaired surrogate in UTF-8.

Bytes go in as any `List<int>`, through `convert`:

```dart
sha256.convert(bytes);
sha256.hex(bytes); // the hex string at once
```

## Digests

`convert`, `string` and the other calls return a `HashDigest`:

```dart
final digest = sha256.string('Happy Hashing!');
digest.hex(); // 'd8d0b2ef14c59a9b...'
digest.hex(true); // 'D8D0B2EF14C59A9B...'
digest.base64(); // '2NCy7xTFmptRx3KejMgFB+s4RuafT3ibQtodmq49WgQ='
digest.bytes; // Uint8List
digest.bigInt(); // the bytes as one big-endian number
```

Compare digests with `isEqual`, which accepts another digest, bytes or hex
in either case, and takes the same time wherever they differ:

```dart
digest.isEqual('D8D0B2EF14C59A9B51C7729E8CC80507EB3846E69F4F789B42DA1D9AAE3D5A04'); // true
```

The `<name>sum` shortcut hashes a string straight to hex:

```dart
sha256sum('Happy Hashing!'); // 'd8d0b2ef...'
sha256sum('Happy Hashing!', Codecs.utf8, true); // 'D8D0B2EF...'
```

## Sinks: hash in pieces

A sink takes the input piece by piece. The digest equals the digest of all
the pieces joined:

```dart
final sink = sha256.createSink();
sink.add(toUtf8('Happy '));
sink.add(toUtf8('Hashing!'));
final digest = sink.digest(); // the same as sha256.string('Happy Hashing!')
```

`add` also takes a range: `sink.add(buffer, 0, count)` hashes the first
`count` bytes of a buffer you read into.

After `digest()` the sink is closed. Calling `digest()` again returns the
same digest, and `add` throws:

```text
StateError: Bad state: The message-digest is already closed
```

`reset()` opens the sink again for a new message, so one sink can hash
many messages. `dispose()` zeroes the sink's buffers and state and ends
it; anything called after that throws `The sink is disposed`. Dispose a
sink that hashed a secret, as [Secrets in memory](secrets-and-memory.md)
explains.

## Streams and files

A hash is also a `StreamTransformer`. `bind` turns a stream of byte lists
into a stream of one digest:

```dart
final digest = await sha256.bind(socket).first;
```

`byteStream` takes a `Stream<int>`, and `stringStream` a `Stream<String>`
with an encoding:

```dart
await sha256.stringStream(Stream.fromIterable(['Happy ', 'Hashing!']));
```

Where `dart:io` exists (the VM, Flutter on mobile and desktop), `file` and
`fileSync` read a file, or a range of it, and hash it:

```dart
await sha256.file(File('backup.tar'));
sha256.fileSync(File('backup.tar'), start: 0, end: 4096);
```

None of these hold the whole input in memory.

## Output of any length

Some hashes give a digest of the length you ask for:

```dart
shake256.of(64).string('x'); // 64 bytes of SHAKE-256
blake3.of(64).string('x'); // 64 bytes of BLAKE3
Blake2b(20).string('x'); // a 20-byte BLAKE2b
```

The presets such as `shake256_512` and `blake2b160` are the same thing
with a fixed length. A SHAKE or BLAKE3 output that is shorter is the start
of a longer one, but a BLAKE2b of 20 bytes is not the start of
`blake2b512`: the length is part of its setup.

[All guides](README.md) · Next: [Storing passwords](passwords.md)
