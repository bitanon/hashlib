// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart' show toUtf8;

import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/wipe.dart';

/// Base class for the sink used by Message-Authentication-Code generators
abstract class MACSinkBase extends HashDigestSink {
  /// The length of generated key in bytes
  int get derivedKeyLength => hashLength;
}

/// This can be used as a mixin for MAC algorithm interfaces
///
/// Every method here that makes its own sink disposes it before returning,
/// so the sink's copies of the key and the message are zeroed. A sink from
/// [createSink] is the caller's to dispose.
abstract mixin class MACHashBase<T extends HashDigestSink>
    implements HashBase<T> {
  /// Signing the [message] using this MAC to generate a tag.
  @pragma('vm:prefer-inline')
  HashDigest sign(List<int> message) => convert(message);

  /// Verify if the [tag] is derived from the [message] using this MAC.
  ///
  /// The tag it computes is zeroed before it returns: for a [message] the
  /// [tag] does not match, it is a valid tag the caller never had.
  bool verify(List<int> tag, List<int> message) {
    final digest = convert(message);
    final ok = digest.isEqual(tag);
    wipe(digest.bytes);
    return ok;
  }

  @override
  HashDigest convert(List<int> input) {
    final sink = createSink();
    try {
      sink.add(input);
      return sink.digest();
    } finally {
      sink.dispose();
    }
  }

  @override
  HashDigest string(String input, [Charset encoding = Charset.utf8]) =>
      convert(identical(encoding, Charset.utf8)
          ? toUtf8(input)
          : encoding.encode(input));

  @override
  Stream<HashDigest> bind(Stream<List<int>> stream) async* {
    final sink = createSink();
    final HashDigest digest;
    try {
      await for (var x in stream) {
        sink.add(x);
      }
      digest = sink.digest();
    } finally {
      sink.dispose();
    }
    yield digest;
  }

  @override
  Future<HashDigest> byteStream(
    Stream<int> stream, [
    int bufferSize = 1024,
  ]) async {
    final sink = createSink();
    final buffer = Uint8List(bufferSize);
    try {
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
    } finally {
      wipe(buffer);
      sink.dispose();
    }
  }
}

/// Base class for a keyed Message-Authentication-Code (MAC) algorithm.
///
/// A [MACHash] describes the algorithm; call [by] (or [byString]) with a key
/// to obtain a [MACHashBase] instance that can sign and verify messages.
abstract class MACHash<T extends HashDigestSink> {
  /// Const constructor for subclasses and const instances.
  const MACHash();

  /// The name of this algorithm
  String get name;

  /// Get a [MACHashBase] instance initialized by a [key].
  @pragma('vm:prefer-inline')
  MACHashBase<T> by(List<int> key);

  /// Get a [MACHashBase] instance initialized by a string [key].
  ///
  /// If [encoding] is not specified, the string is encoded as UTF-8, and an
  /// unpaired surrogate throws a [FormatException].
  @pragma('vm:prefer-inline')
  MACHashBase<T> byString(String key, [Encoding? encoding]) =>
      by(encoding != null ? encoding.encode(key) : toUtf8(key));

  /// Signing the [message] using a [key] to generate a tag.
  @pragma('vm:prefer-inline')
  HashDigest sign(List<int> key, List<int> message) => by(key).sign(message);

  /// Verify if the [tag] is derived from the [message] using a [key].
  @pragma('vm:prefer-inline')
  bool verify(List<int> key, List<int> tag, List<int> message) =>
      by(key).verify(tag, message);
}
