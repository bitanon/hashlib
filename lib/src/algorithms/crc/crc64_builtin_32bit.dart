// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'crc64_tables.dart';

/// Feeds `chunk[start..end)` to the reflected register [state] (high, low),
/// with the built-in table [builtin] and its x1..x3 tables: two 32-bit
/// halves, for the web.
void crc64UpdateBuiltin(
    Uint32List state, List<int> builtin, List<int> chunk, int start, int end) {
  int i, h = state[0], l = state[1];
  // Slicing-by-4: one lookup per byte of a 4-byte word, all independent
  final List<int> t1, t2, t3;
  if (identical(builtin, reflected000000000000001B)) {
    t1 = reflected000000000000001Bx1;
    t2 = reflected000000000000001Bx2;
    t3 = reflected000000000000001Bx3;
  } else {
    t1 = reflected42F0E1EBA9EA3693x1;
    t2 = reflected42F0E1EBA9EA3693x2;
    t3 = reflected42F0E1EBA9EA3693x3;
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

/// The CRC-64 of [input] with the built-in table [builtin], from the seed
/// ([seedHigh], [seedLow]) and with the output XOR ([xorOutHigh],
/// [xorOutLow]): the value `number()` reads from its digest.
int crc64CodeBuiltin(int seedHigh, int seedLow, int xorOutHigh, int xorOutLow,
    List<int> builtin, List<int> input) {
  final state = Uint32List(2);
  state[0] = seedHigh;
  state[1] = seedLow;
  crc64UpdateBuiltin(state, builtin, input, 0, input.length);
  return crc64Value(state[0] ^ xorOutHigh, state[1] ^ xorOutLow);
}
