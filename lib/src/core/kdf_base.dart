// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data' show Uint8List;

import 'package:convertlib/convertlib.dart' show Charset, constantTimeEquals;

import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/wipe.dart';

/// Base class for key generator algorithms
///
/// {@category Building blocks}
abstract class KeyDerivatorBase {
  /// Const constructor for subclasses and const algorithm instances.
  const KeyDerivatorBase();

  /// The name of this algorithm
  String get name;

  /// The length of derived key in bytes
  int get derivedKeyLength;

  /// Generate a derived key from a [password]
  HashDigest convert(List<int> password);

  /// Returns the derived key in hexadecimal.
  @pragma('vm:prefer-inline')
  String hex(List<int> password) => convert(password).hex();

  /// Process the [password] string and returns derived key as [HashDigest].
  ///
  /// If [encoding] is not specified, the string is encoded as UTF-8, and an
  /// unpaired surrogate throws a [FormatException]. The encoded bytes are
  /// zeroed once used; the [String] itself cannot be.
  HashDigest string(String password, [Charset encoding = Charset.utf8]) {
    final bytes = encoding.encode(password);
    try {
      return convert(bytes);
    } finally {
      if (bytes is Uint8List) {
        wipe(bytes);
      }
    }
  }

  /// Verify if the [derivedKey] was derived from the original [password]
  /// using the current parameters.
  ///
  /// The keys are compared in constant time: the comparison does not stop at
  /// the first mismatching byte. Values are compared whole on every
  /// platform, so a value outside 0..255 in [derivedKey] never matches.
  /// The computed key is zeroed even if reading [derivedKey] throws.
  bool verify(List<int> derivedKey, List<int> password) {
    if (derivedKey.length != derivedKeyLength) {
      return false;
    }
    final other = convert(password).bytes;
    try {
      return constantTimeEquals(derivedKey, other);
    } finally {
      wipe(other);
    }
  }
}
