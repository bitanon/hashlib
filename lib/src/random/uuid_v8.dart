// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'generators.dart' show secureRandom;
import 'uuid_format.dart';

const int _pow32 = 0x100000000;

/*
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                             nonce                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|            nonce              |  ver  |        nonce          |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|                         nonce                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                             nonce                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 8
final class UUIDv8 {
  /// Creates a UUID version 8 generator.
  const UUIDv8();

  /// UUIDv8 provides a format for experimental or vendor-specific use cases.
  /// This implementation uses random number by default.
  String generate({Uint8List? nonce}) {
    int a, b, c, d;
    final rng = secureRandom();

    if (nonce != null) {
      if (nonce.length != 16) {
        throw ArgumentError('Nonce length must be 16-byte');
      }
      a = (nonce[0] << 24) | (nonce[1] << 16) | (nonce[2] << 8) | nonce[3];
      b = (nonce[4] << 24) | (nonce[5] << 16) | (nonce[6] << 8) | nonce[7];
      c = (nonce[8] << 24) | (nonce[9] << 16) | (nonce[10] << 8) | nonce[11];
      d = (nonce[12] << 24) | (nonce[13] << 16) | (nonce[14] << 8) | nonce[15];
    } else {
      a = rng.nextInt(_pow32);
      b = rng.nextInt(_pow32);
      c = rng.nextInt(_pow32);
      d = rng.nextInt(_pow32);
    }

    return $formatUuid(
      a,
      (b & 0xFFFF0FFF) | 0x8000, // version 8
      (c & 0x3FFFFFFF) | 0x80000000, // variant 10
      d,
    );
  }
}
