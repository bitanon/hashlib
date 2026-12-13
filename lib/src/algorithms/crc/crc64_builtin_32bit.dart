// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

part 'crc64_tables_32bit.dart';

const int _mask32 = 0xFFFFFFFF;

/// Feeds `chunk[start..end)` to the reflected register [state] (high, low),
/// with the built-in ISO polynomial if [iso] is set, else the ECMA one:
/// two 32-bit halves and the constant slicing-by-4 tables, for the web.
void crc64UpdateBuiltin(
    Uint32List state, bool iso, List<int> chunk, int start, int end) {
  int i, h = state[0], l = state[1];
  // Slicing-by-4: one lookup per byte of a 4-byte word, all independent
  final List<int> builtin, t1, t2, t3;
  if (iso) {
    builtin = _reflected000000000000001B;
    t1 = _reflected000000000000001Bx1;
    t2 = _reflected000000000000001Bx2;
    t3 = _reflected000000000000001Bx3;
  } else {
    builtin = _reflected42F0E1EBA9EA3693;
    t1 = _reflected42F0E1EBA9EA3693x1;
    t2 = _reflected42F0E1EBA9EA3693x2;
    t3 = _reflected42F0E1EBA9EA3693x3;
  }
  int a, b, c, d;
  for (; start + 4 <= end; start += 4) {
    l ^= (chunk[start] & 0xFF) |
        ((chunk[start + 1] & 0xFF) << 8) |
        ((chunk[start + 2] & 0xFF) << 16) |
        ((chunk[start + 3] & 0xFF) << 24);
    a = (l & 0xFF) << 1;
    b = ((l >>> 8) & 0xFF) << 1;
    c = ((l >>> 16) & 0xFF) << 1;
    d = ((l >>> 24) & 0xFF) << 1;
    l = h ^ t3[a + 1] ^ t2[b + 1] ^ t1[c + 1] ^ builtin[d + 1];
    h = t3[a] ^ t2[b] ^ t1[c] ^ builtin[d];
  }
  for (; start < end; start++) {
    i = ((l ^ chunk[start]) & 0xFF) << 1;
    l = builtin[i + 1] ^ ((h & 0xFF) << 24) ^ (l >>> 8);
    h = builtin[i] ^ (h >>> 8);
  }
  state[0] = h;
  state[1] = l;
}

/// The CRC-64 of [input] with the built-in ISO polynomial if [iso] is set,
/// else the ECMA one, from the seed ([seedHigh], [seedLow]) and with the
/// output XOR ([xorOutHigh], [xorOutLow]): the value `number()` reads from
/// its digest.
int crc64CodeBuiltin(int seedHigh, int seedLow, int xorOutHigh, int xorOutLow,
    bool iso, List<int> input) {
  final state = Uint32List(2);
  state[0] = seedHigh;
  state[1] = seedLow;
  crc64UpdateBuiltin(state, iso, input, 0, input.length);
  return _value(state[0] ^ xorOutHigh, state[1] ^ xorOutLow);
}

/// The CRC-64 value of the register halves ([high], [low]) as `number()`
/// reads it from the digest: byte by byte, so that the web rounds the same
/// way.
@pragma('dart2js:prefer-inline')
int _value(int high, int low) {
  low &= _mask32;
  return (((high * 256 + (low >>> 24)) * 256 + ((low >>> 16) & 0xFF)) * 256 +
              ((low >>> 8) & 0xFF)) *
          256 +
      (low & 0xFF);
}
