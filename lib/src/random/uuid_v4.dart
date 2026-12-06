// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'generators.dart' show secureRandom;
import 'uuid_format.dart';

const int _pow32 = 0x100000000;

/*
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                           random_a                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|          random_a             |  ver  |       random_b        |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|                       random_c                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                           random_c                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 4
final class UUIDv4 {
  /// Creates a UUID version 4 generator.
  const UUIDv4();

  /// UUIDv4 is meant for generating UUIDs from random numbers.
  String generate() {
    int i, x;
    final rng = secureRandom();
    final bytes = Uint8List(16);
    for (i = 0; i < 16; i += 4) {
      x = rng.nextInt(_pow32);
      bytes[i] = x >>> 24;
      bytes[i + 1] = x >>> 16;
      bytes[i + 2] = x >>> 8;
      bytes[i + 3] = x;
    }
    bytes[6] = 0x40 | (bytes[6] & 0x0F); // version 4
    bytes[8] = 0x80 | (bytes[8] & 0x3F); // variant 10
    return $formatUuid(bytes);
  }
}
