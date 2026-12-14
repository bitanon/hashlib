// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:convertlib/convertlib.dart' show Charset, IterableCodec;
import 'package:hashlib/src/core/hash_digest.dart';

export 'hash_base_stub.dart' if (dart.library.io) 'hash_base_io.dart';

/// This sink allows adding arbitrary length byte arrays
/// and produces a [HashDigest] on [close].
///
/// {@category Hash functions}
abstract class HashDigestSink implements Sink<List<int>> {
  /// Creates a new hash-digest sink in its initial state.
  HashDigestSink();

  /// The message digest, set by the first [digest] call; `null` while open.
  HashDigest? _digest;

  /// Whether [dispose] was called.
  bool _disposed = false;

  /// Returns true if the sink is closed or disposed, false otherwise
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  bool get closed => _disposed || _digest != null;

  /// The length of generated hash in bytes
  int get hashLength;

  /// Resets the current state to start from fresh state
  ///
  /// Throws a [StateError] if the sink is disposed.
  void reset() {
    if (_disposed) {
      throw StateError('The sink is disposed');
    }
    _digest = null;
  }

  /// Zeroes the buffers and state of this sink, and the copies of a key it
  /// holds, then makes it unusable: [add], [digest], [close] and [reset]
  /// throw a [StateError] after it. Calling it again does nothing more.
  ///
  /// Call it when the sink has hashed a secret, so the bytes do not stay in
  /// memory until it is reused. A [HashDigest] already returned is not
  /// changed, nor are the lists passed to [add]. Zeroing is best effort:
  /// the copies the garbage collector made of a buffer are out of reach.
  void dispose() {
    _disposed = true;
  }

  /// Adds [data] to the message-digest: only the bytes from [start] up to,
  /// but not including, [end] when they are given.
  ///
  /// Throws a [StateError] if it is called after closing the digest or
  /// disposing the sink, and a [RangeError] if [start] and [end] are not a
  /// valid range of [data].
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void add(List<int> data, [int start = 0, int? end]) {
    if (closed) _throwClosed();
    $process(
      data,
      start,
      RangeError.checkValidRange(start, end, data.length),
    );
  }

  /// Throws the [StateError] of [add] after closing or disposing, kept out
  /// of line so that the inlined [add] does not build it.
  @pragma('vm:never-inline')
  Never _throwClosed() {
    throw StateError(
      _disposed
          ? 'The sink is disposed'
          : 'The message-digest is already closed',
    );
  }

  /// Processes a chunk of input data
  void $process(List<int> chunk, int start, int end);

  /// Finalizes the message-digest and returns a [HashDigest]
  ///
  /// Throws a [StateError] if the sink is disposed.
  HashDigest digest() {
    if (_disposed) {
      throw StateError('The sink is disposed');
    }
    return _digest ??= HashDigest($finalize());
  }

  /// Finalizes the message digest with the remaining message block,
  /// and returns the output as byte array.
  Uint8List $finalize();

  /// Finalizes the message-digest. It calls [digest] method internally.
  @override
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void close() => digest();
}

/// The base class used by the hash algorithm implementations. It implements
/// the [StreamTransformer] and exposes few convenient methods to handle any
/// types of data source.
///
/// {@category Building blocks}
abstract class HashBase<T extends HashDigestSink>
    implements StreamTransformer<List<int>, HashDigest> {
  /// Const constructor for subclasses and const algorithm instances.
  const HashBase();

  /// The name of this algorithm
  String get name;

  /// Create a [HashDigestSink] for generating message-digests
  T createSink();

  /// Process the byte array [input] and returns a [HashDigest].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  HashDigest convert(List<int> input) => (createSink()..add(input)).digest();

  /// Process the byte array [input] and returns a hash in hexadecimal.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  String hex(List<int> input) => convert(input).hex();

  /// Process the [input] string and returns a [HashDigest].
  ///
  /// If [encoding] is not specified, the string is encoded as UTF-8, and an
  /// unpaired surrogate throws a [FormatException].
  HashDigest string(String input, [Charset encoding = Charset.utf8]) {
    var sink = createSink();
    sink.add(encoding.encode(input));
    return sink.digest();
  }

  /// Transforms the byte array input stream to generate a new stream
  /// which contains a single [HashDigest]
  ///
  /// The expected behavior of this method is described below:
  ///
  /// - When the returned stream has a subscriber (calling [Stream.listen]),
  ///   the message-digest generation begins from the input [stream].
  /// - If the returned stream is paused, the processing of the input [stream]
  ///   is also paused, and on resume, it continue processing from where it was
  ///   left off.
  /// - If the returned stream is cancelled, the subscription to the input
  ///   [stream] is also cancelled.
  /// - When the input [stream] is closed, the returned stream also gets closed
  ///   with a [HashDigest] data. The returned stream may produce only one
  ///   such data event in its life-time.
  /// - On error reading the input [stream], or while processing the message
  ///   digest, the subscription to input [stream] cancels immediately and the
  ///   returned stream closes with an error event.
  @override
  Stream<HashDigest> bind(Stream<List<int>> stream) async* {
    var sink = createSink();
    await for (var x in stream) {
      sink.add(x);
    }
    yield sink.digest();
  }

  /// Consumes the entire [stream] of byte array and generates a [HashDigest].
  Future<HashDigest> byteStream(
    Stream<int> stream, [
    int bufferSize = 1024,
  ]) async {
    var sink = createSink();
    var buffer = Uint8List(bufferSize);
    int p = 0;
    await for (var x in stream) {
      buffer[p++] = x;
      if (p == bufferSize) {
        sink.add(buffer);
        p = 0;
      }
    }
    if (p > 0) {
      sink.add(buffer, 0, p);
    }
    return sink.digest();
  }

  /// Consumes the entire [stream] of string and generates a [HashDigest].
  ///
  /// If [encoding] is not specified, the strings are encoded as UTF-8, and an
  /// unpaired surrogate throws a [FormatException]. A surrogate pair may be
  /// split between two strings.
  Future<HashDigest> stringStream(
    Stream<String> stream, [
    Charset encoding = Charset.utf8,
  ]) {
    // Every [Charset] wraps an [IterableCodec], whose encoder takes code
    // units.
    final encoder = (encoding.codec as IterableCodec).encoder;
    final codeUnits = stream.map<Iterable<int>>((s) => s.codeUnits);
    return bind(codeUnits.transform(encoder).cast()).first;
  }

  @override
  StreamTransformer<RS, RT> cast<RS, RT>() {
    throw UnsupportedError('The transformer do not support casting');
  }
}
