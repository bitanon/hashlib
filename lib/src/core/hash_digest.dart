// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/core/wipe.dart';

/// This holds generated hash digest and provides utilities to extract it in
/// multiple formats.
///
/// {@category Hash functions}
class HashDigest extends ByteCollector {
  @override
  final Uint8List bytes;

  /// Creates a new [HashDigest].
  const HashDigest(this.bytes);

  /// Zeroes [bytes], for a derived key or tag that is no longer needed.
  ///
  /// Every list that shares these bytes reads zeros afterwards. Text made
  /// from them before, such as [hex] or [base64], is not changed and cannot
  /// be zeroed.
  void dispose() => wipe(bytes);
}
