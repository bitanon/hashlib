// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';

import 'package:convertlib/convertlib.dart' show toUtf8;

import 'package:hashlib/src/core/hash_digest.dart';

/// Base class for key generator algorithms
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
  /// unpaired surrogate throws a [FormatException].
  @pragma('vm:prefer-inline')
  HashDigest string(String password, [Encoding? encoding]) => convert(
        encoding != null ? encoding.encode(password) : toUtf8(password),
      );

  /// Verify if the [derivedKey] was derived from the original [password]
  /// using the current parameters.
  ///
  /// The keys are compared in constant time: the comparison does not stop at
  /// the first mismatching byte.
  bool verify(List<int> derivedKey, List<int> password) {
    if (derivedKey.length != derivedKeyLength) {
      return false;
    }
    int i, diff;
    var other = convert(password).bytes;
    for (i = diff = 0; i < other.length; ++i) {
      diff |= derivedKey[i] ^ other[i];
    }
    return diff == 0;
  }
}
