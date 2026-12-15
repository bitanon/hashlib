// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:typed_data';

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/wipe.dart';

/// Base class for the sink used by Message-Authentication-Code generators
///
/// {@category Building blocks}
abstract class MACSinkBase extends HashDigestSink {
  /// The length of generated key in bytes
  int get derivedKeyLength => hashLength;
}

/// This can be used as a mixin for MAC algorithm interfaces
///
/// Every method here that makes its own sink disposes it before returning,
/// so the sink's copies of the key and the message are zeroed. A sink from
/// [createSink] is the caller's to dispose, and so is this instance: its
/// [dispose] zeroes the copy of the key that [MACHash.by] made.
///
/// {@category Building blocks}
abstract mixin class MACHashBase<T extends HashDigestSink>
    implements HashBase<T> {
  /// Zeroes this instance's copy of the key and makes it unusable: later
  /// calls that need the key, such as [sign], [verify], [convert] and
  /// [createSink], throw a [StateError]. Sinks made before keep working
  /// until they are disposed. Calling it again does nothing more.
  ///
  /// An instance that holds no copy of a key is not changed: an unkeyed
  /// hash such as `blake2b256`, or one made with a `const` constructor such
  /// as `Poly1305(keypair)`, which keeps the caller's list.
  void dispose() {}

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
      convert(encoding.encode(input));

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
///
/// {@category Building blocks}
abstract class MACHash<T extends HashDigestSink> {
  /// Const constructor for subclasses and const instances.
  const MACHash();

  /// The name of this algorithm
  String get name;

  /// Get a [MACHashBase] instance initialized by a [key].
  ///
  /// The instance keeps its own copy of [key], so a later change to [key]
  /// does not change its tags. Its [MACHashBase.dispose] zeroes that copy,
  /// never [key]. An implementation must copy the key too: [byString]
  /// zeroes the bytes it passes here once this returns.
  ///
  /// An empty [key] is a key everyone knows: anyone can make tags that
  /// verify. Use a secret key, such as `randomBytes(32)`.
  MACHashBase<T> by(List<int> key);

  /// Get a [MACHashBase] instance initialized by a string [key].
  ///
  /// If [encoding] is not specified, the string is encoded as UTF-8, and an
  /// unpaired surrogate throws a [FormatException]. The encoded bytes are
  /// zeroed once the instance has copied them; the [String] itself cannot
  /// be.
  MACHashBase<T> byString(String key, [Charset encoding = Charset.utf8]) {
    final bytes = encoding.encode(key);
    try {
      return by(bytes);
    } finally {
      if (bytes is Uint8List) {
        wipe(bytes);
      }
    }
  }

  /// Signing the [message] using a [key] to generate a tag.
  ///
  /// The instance it makes for [key] is disposed before it returns.
  HashDigest sign(List<int> key, List<int> message) {
    final mac = by(key);
    try {
      return mac.sign(message);
    } finally {
      mac.dispose();
    }
  }

  /// Verify if the [tag] is derived from the [message] using a [key].
  ///
  /// The instance it makes for [key] is disposed before it returns.
  bool verify(List<int> key, List<int> tag, List<int> message) {
    final mac = by(key);
    try {
      return mac.verify(tag, message);
    } finally {
      mac.dispose();
    }
  }
}
