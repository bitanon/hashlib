// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'generators.dart' show secureRandom;
import 'uuid_format.dart';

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

    now ??= DateTime.now().toUtc();
    ra = rng.nextInt(_pow16);
    rbh = rng.nextInt(_pow32);
    rbl = rng.nextInt(_pow32);
    tl = now.millisecondsSinceEpoch & _mask32;
    th = now.millisecondsSinceEpoch ~/ _pow32;

    return $formatUuid([
      th >>> 8,
      th,
      tl >>> 24,
      tl >>> 16,
      tl >>> 8,
      tl,
      0x70 ^ ((ra >>> 8) & 0xF),
      ra,
      0x80 ^ ((rbh >>> 24) & 0x3F),
      rbh >>> 16,
      rbh >>> 8,
      rbh,
      rbl >>> 24,
      rbl >>> 16,
      rbl >>> 8,
      rbl,
    ]);
  }
}
