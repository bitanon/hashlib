// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/wipe.dart';

/// A copy of a secret key, owned by the object that made it.
///
/// [dispose] zeroes the copy, and reading [bytes] afterwards throws a
/// [StateError], so an object that disposed its key cannot go on with a
/// zero key. The caller's list is never changed.
final class KeyCopy {
  Uint8List? _bytes;

  /// Copies [key], each value clipped to a byte.
  KeyCopy(List<int> key) : _bytes = Uint8List.fromList(key);

  /// Takes [bytes], a copy no one else holds, without copying it again.
  KeyCopy.owned(Uint8List bytes) : _bytes = bytes;

  /// The copy of the key.
  ///
  /// Throws a [StateError] after [dispose].
  Uint8List get bytes => _bytes ?? (throw StateError('The key is disposed'));

  /// Zeroes the copy. Calling it again does nothing more.
  void dispose() {
    final bytes = _bytes;
    if (bytes != null) {
      wipe(bytes);
      _bytes = null;
    }
  }
}
