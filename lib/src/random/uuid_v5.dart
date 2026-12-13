// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/algorithms/sha1.dart';
import 'package:hashlib/src/random.dart';

import 'uuid_format.dart';

/*
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                           sha1_high                           |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|         sha1_high             |  ver  |      sha1_mid         |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|                       sha1_low                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                           sha1_low                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 5
final class UUIDv5 {
  /// Creates a UUID version 5 generator.
  const UUIDv5();

  /// UUIDv5 values are created by computing an SHA1 hash over a given
  /// [namespace] concatenated with the desired [name] value.
  ///
  /// The [name] is encoded as UTF-8, and an unpaired surrogate throws a
  /// [FormatException].
  String generate({
    String? namespace,
    String? name,
  }) {
    final sink = SHA1Hash();
    if (namespace != null) {
      sink.add(fromHex(namespace.split('-').join()));
    } else {
      sink.add(randomBytes(16));
    }
    if (name != null) {
      sink.add(toUtf8(name));
    }
    final hash = Uint32List.view(sink.digest().buffer);
    int h0 = hash[0];
    int h1 = hash[1];
    int h2 = hash[2];
    int h3 = hash[3];

    return $formatUuid([
      h0,
      h0 >>> 8,
      h0 >>> 16,
      h0 >>> 24,
      h1,
      h1 >>> 8,
      0x50 ^ ((h1 >>> 16) & 0xF),
      h1 >>> 24,
      0x80 ^ (h2 & 0x3F),
      h2 >>> 8,
      h2 >>> 16,
      h2 >>> 24,
      h3,
      h3 >>> 8,
      h3 >>> 16,
      h3 >>> 24,
    ]);
  }
}
