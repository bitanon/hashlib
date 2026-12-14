// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'hash_base.dart';
import 'hash_digest.dart';

/// Extends the base hash algorithm class with file IO support
///
/// {@category Hash functions}
extension HashBaseFileSupport on HashBase {
  /// Converts the [input] file and returns a [HashDigest] asynchronously.
  ///
  /// If [start] is present, the file will be read from byte-offset [start].
  /// Otherwise from the beginning (index 0).
  ///
  /// If [end] is present, only bytes up to byte-index [end] will be read.
  /// Otherwise, until end of file.
  Future<HashDigest> file(File input, [int start = 0, int? end]) {
    return bind(input.openRead(start, end)).first;
  }

  /// Converts the [input] file and returns a [HashDigest] synchronously.
  ///
  /// If [start] is present, the file will be read from byte-offset [start].
  /// Otherwise from the beginning (index 0).
  ///
  /// If [end] is present, only bytes up to byte-index [end] will be read.
  /// Otherwise, until end of file.
  ///
  /// If [bufferSize] is present, the file will be read in chunks of this size.
  /// By default the [bufferSize] is `2048`.
  HashDigest fileSync(
    File input, {
    int start = 0,
    int? end,
    int bufferSize = 2048,
  }) {
    var raf = input.openSync();
    try {
      var sink = createSink();
      var buffer = Uint8List(bufferSize);
      int length = raf.lengthSync();
      if (end != null && end < length) {
        length = end;
      }
      raf.setPositionSync(start);
      int i = start, l, n;
      while (i < length) {
        n = length - i;
        l = raf.readIntoSync(buffer, 0, n < bufferSize ? n : bufferSize);
        if (l <= 0) break; // the file shrank while reading
        sink.add(buffer, 0, l);
        i += l;
      }
      return sink.digest();
    } finally {
      raf.closeSync();
    }
  }
}
