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
|                           unix_ts_ms                          |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|          unix_ts_ms           |  ver  |       rand_a          |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|var|                        rand_b                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
|                            rand_b                             |
+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+
*/

/// Implementation of Universally Unique Identifier version 7
final class UUIDv7 {
  /// Creates a UUID version 7 generator.
  const UUIDv7();

  /// UUIDv7 features a time-ordered value field derived from the widely
  /// implemented and well-known Unix Epoch timestamp source, the number of
  /// milliseconds since midnight 1 Jan 1970 UTC, leap seconds excluded.
  String generate({
    DateTime? now,
  }) {
    int ra, rbh, rbl, tl, th;
    final rng = secureRandom();

    ra = rng.nextInt(_pow16);
    rbh = rng.nextInt(_pow32);
    rbl = rng.nextInt(_pow32);

    now ??= DateTime.now().toUtc();
    final ms = now.millisecondsSinceEpoch;
    tl = ms & _mask32;
    th = _isJs ? ms ~/ _pow32 : ms >>> 32;

    return $formatUuid(
      ((th & 0xFFFF) << 16) | ((tl >>> 16) & 0xFFFF),
      ((tl & 0xFFFF) << 16) | 0x7000 | (ra & 0xFFF),
      0x80000000 | (rbh & 0x3FFFFFFF),
      rbl,
    );
  }
}
