// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'generators.dart' show secureRandom;
import 'uuid_format.dart';

const bool _isJs = identical(0, 0.0);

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
    int r, tl, th, nl, nh;

    // the epoch times below do not depend on the time zone
    final us = (now ?? DateTime.now()).microsecondsSinceEpoch;
    tl = us & _mask32;
    th = _isJs ? (us - tl) ~/ _pow32 : us >>> 32; // exact, also before 1970
    tl = 10 * tl + _g0;
    th = 10 * th + _g1 + (_isJs ? tl ~/ _pow32 : tl >>> 32);
    tl &= _mask32;

    final rng = secureRandom();
    if (node != null) {
      nl = node & _mask32;
      nh = _isJs ? node ~/ _pow32 : node >>> 32;
      clockSeq ??= rng.nextInt(_pow16);
    } else {
      // one draw gives the clock sequence (low 16 bits; 14 are used) and the
      // node's high 16 bits
      r = rng.nextInt(_pow32);
      clockSeq ??= r & 0xFFFF;
      nl = rng.nextInt(_pow32);
      // Random node: set the multicast bit (RFC 9562, section 6.10).
      nh = (r >>> 16) | 0x0100;
    }

    return $formatUuid(
      (th << 4) | (tl >>> 28),
      (((tl >>> 12) & 0xFFFF) << 16) | 0x6000 | (tl & 0xFFF),
      ((0x8000 | (clockSeq & 0x3FFF)) << 16) | (nh & 0xFFFF),
      nl,
    );
  }
}
