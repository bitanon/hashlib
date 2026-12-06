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
      a = nonce[0] | (nonce[1] << 8) | (nonce[2] << 16) | (nonce[3] << 24);
      b = nonce[4] | (nonce[5] << 8) | (nonce[6] << 16) | (nonce[7] << 24);
      c = nonce[8] | (nonce[9] << 8) | (nonce[10] << 16) | (nonce[11] << 24);
      d = nonce[12] | (nonce[13] << 8) | (nonce[14] << 16) | (nonce[15] << 24);
    } else {
      a = rng.nextInt(_pow32);
      b = rng.nextInt(_pow32);
      c = rng.nextInt(_pow32);
      d = rng.nextInt(_pow32);
    }

    return $formatUuid([
      a,
      a >>> 8,
      a >>> 16,
      a >>> 24,
      b,
      b >>> 8,
      0x80 ^ ((b >>> 16) & 0xF),
      b >>> 24,
      0x80 ^ (c & 0x3F),
      c >>> 8,
      c >>> 16,
      c >>> 24,
      d,
      d >>> 8,
      d >>> 16,
      d >>> 24,
    ]);
  }
}
