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
|                           time_low                            |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|           time_mid            |  ver  |       time_high       |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|         clock_seq         |             node              |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                              node                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 1
final class UUIDv1 {
  /// Creates a UUID version 1 generator.
  const UUIDv1();

  static const int _g0 = 0x13814000;
  static const int _g1 = 0x01b21dd2;

  /// UUIDv1 is a time-based UUID featuring a 60-bit timestamp represented by
  /// Coordinated Universal Time (UTC) as a count of 100-nanosecond intervals
  /// since 00:00:00.00, 15 October 1582.
  String generate({
    DateTime? now,
    int? clockSeq,
    int? node,
  }) {
    int r, tl, th, nl, nh;

    // the epoch times below do not depend on the time zone
    final us = (now ?? DateTime.now()).microsecondsSinceEpoch;

    // 100 ns intervals = 10 * microseconds. The halves of the microsecond
    // count are multiplied apart, so no value exceeds 2^53 on the web.
    tl = us & _mask32;
    th = _isJs ? (us - tl) ~/ _pow32 : us >>> 32;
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
      // Random node: set the multicast bit (RFC 9562, section 6.10).
      nl = rng.nextInt(_pow32);
      nh = (r >>> 16) | 0x0100;
    }

    return $formatUuid(
      tl,
      ((th & 0xFFFF) << 16) | 0x1000 | ((th >>> 16) & 0xFFF),
      ((0x8000 | (clockSeq & 0x3FFF)) << 16) | (nh & 0xFFFF),
      nl,
    );
  }
}
