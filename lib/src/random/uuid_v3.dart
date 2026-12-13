// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/algorithms/md5.dart';
import 'package:hashlib/src/random.dart';

import 'uuid_format.dart';

/*
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                            md5_high                           |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|          md5_high             |  ver  |       md5_mid         |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|                        md5_low                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                            md5_low                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 3
final class UUIDv3 {
  /// Creates a UUID version 3 generator.
  const UUIDv3();

  /// UUIDv3 values are created by computing an MD5 hash over a given
  /// [namespace] concatenated with the desired [name] value.
  ///
  /// The [name] is encoded as UTF-8, and an unpaired surrogate throws a
  /// [FormatException].
  String generate({
    String? namespace,
    String? name,
  }) {
    final sink = MD5Hash();
    if (namespace != null) {
      sink.add(fromHex(namespace.split('-').join()));
    } else {
      sink.add(randomBytes(16));
    }
    if (name != null) {
      sink.add(toUtf8(name));
    }
    final h = sink.digest().bytes;
    return $formatUuid(
      (h[0] << 24) | (h[1] << 16) | (h[2] << 8) | h[3],
      (h[4] << 24) | (h[5] << 16) | 0x3000 | ((h[6] & 0xF) << 8) | h[7],
      0x80000000 | ((h[8] & 0x3F) << 24) | (h[9] << 16) | (h[10] << 8) | h[11],
      (h[12] << 24) | (h[13] << 16) | (h[14] << 8) | h[15],
    );
  }
}
