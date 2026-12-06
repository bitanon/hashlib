// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'generators.dart' show secureRandom;
import 'uuid_format.dart';

const int _mask32 = 0xFFFFFFFF;
const int _pow16 = 0x10000;
const int _pow32 = 0x100000000;

/*
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                           time_high                           |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|           time_mid            |  ver  |       time_low        |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|         clock_seq         |             node              |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                              node                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 6
final class UUIDv6 {
  /// Creates a UUID version 6 generator.
  const UUIDv6();

  static const int _g0 = 0x13814000;
  static const int _g1 = 0x01b21dd2;

  /// UUIDv6 is a field-compatible version of UUIDv1 reordered for improved DB
  /// locality.
  String generate({
    DateTime? now,
    int? clockSeq,
    int? node,
  }) {
    // the epoch times below do not depend on the time zone
    now ??= DateTime.now();

    int tl, th, t0, t1, t2;
    t0 = now.millisecondsSinceEpoch & _mask32;
    t1 = now.millisecondsSinceEpoch ~/ _pow32;
    t2 = now.microsecondsSinceEpoch % 1000;

    tl = (10000 * t0 + 10 * t2 + _g0);
    th = (10000 * t1 + _g1);
    th += tl ~/ _pow32;
    tl &= _mask32;

    int nl, nh;
    final rng = secureRandom();
    if (node != null) {
      nl = node & _mask32;
      nh = node ~/ _pow32;
      clockSeq ??= rng.nextInt(_pow16);
    } else {
      // one draw gives the clock sequence (low 16 bits; 14 are used) and the
      // node's high 16 bits
      final r = rng.nextInt(_pow32);
      clockSeq ??= r & 0xFFFF;
      nl = rng.nextInt(_pow32);
      // Random node: set the multicast bit (RFC 9562, section 6.10).
      nh = (r >>> 16) | 0x0100;
    }

    return $formatUuid([
      th >>> 20,
      th >>> 12,
      th >>> 4,
      ((th & 0xF) << 4) ^ (tl >>> 28),
      tl >>> 20,
      tl >>> 12,
      0x60 ^ ((tl >>> 8) & 0xF),
      tl,
      0x80 ^ ((clockSeq >>> 8) & 0x3F),
      clockSeq,
      nh >>> 8,
      nh,
      nl >>> 24,
      nl >>> 16,
      nl >>> 8,
      nl,
    ]);
  }
}
