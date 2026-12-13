// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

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
    final rng = secureRandom();
    return $formatUuid(
      rng.nextInt(_pow32),
      (rng.nextInt(_pow32) & 0xFFFF0FFF) | 0x4000, // version 4
      (rng.nextInt(_pow32) & 0x3FFFFFFF) | 0x80000000, // variant 10
      rng.nextInt(_pow32),
    );
  }
}
