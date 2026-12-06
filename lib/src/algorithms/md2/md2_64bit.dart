// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/md2/md2_common.dart';

/// MD2 for the Dart VM.
///
/// The 48-byte state is held in local variables and the 48 steps of each
/// round are written out, which is ~10% faster than looping over [state]
/// (AOT, x64). Unrolling the 18 rounds as well is pointless: on the web it
/// made V8 refuse to optimize the function (10x slower).
final class MD2Hash extends MD2HashBase {
  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    int t, i;
    int x0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10, x11, x12, x13, x14, x15;
    int y0, y1, y2, y3, y4, y5, y6, y7, y8, y9, y10, y11, y12, y13, y14, y15;
    int z0, z1, z2, z3, z4, z5, z6, z7, z8, z9, z10, z11, z12, z13, z14, z15;
    int m0, m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12, m13, m14, m15;

    // The 48-byte state X = state | block | state ^ block, held in locals:
    // x = X[0..15], m = X[16..31] (the block), y = X[32..47].
    x0 = state[0];
    x1 = state[1];
    x2 = state[2];
    x3 = state[3];
    x4 = state[4];
    x5 = state[5];
    x6 = state[6];
    x7 = state[7];
    x8 = state[8];
    x9 = state[9];
    x10 = state[10];
    x11 = state[11];
    x12 = state[12];
    x13 = state[13];
    x14 = state[14];
    x15 = state[15];
    m0 = block[offset + 0];
    m1 = block[offset + 1];
    m2 = block[offset + 2];
    m3 = block[offset + 3];
    m4 = block[offset + 4];
    m5 = block[offset + 5];
    m6 = block[offset + 6];
    m7 = block[offset + 7];
    m8 = block[offset + 8];
    m9 = block[offset + 9];
    m10 = block[offset + 10];
    m11 = block[offset + 11];
    m12 = block[offset + 12];
    m13 = block[offset + 13];
    m14 = block[offset + 14];
    m15 = block[offset + 15];
    y0 = m0 ^ x0;
    y1 = m1 ^ x1;
    y2 = m2 ^ x2;
    y3 = m3 ^ x3;
    y4 = m4 ^ x4;
    y5 = m5 ^ x5;
    y6 = m6 ^ x6;
    y7 = m7 ^ x7;
    y8 = m8 ^ x8;
    y9 = m9 ^ x9;
    y10 = m10 ^ x10;
    y11 = m11 ^ x11;
    y12 = m12 ^ x12;
    y13 = m13 ^ x13;
    y14 = m14 ^ x14;
    y15 = m15 ^ x15;

    // m is reused below for the checksum, so its round copy is z.
    z0 = m0;
    z1 = m1;
    z2 = m2;
    z3 = m3;
    z4 = m4;
    z5 = m5;
    z6 = m6;
    z7 = m7;
    z8 = m8;
    z9 = m9;
    z10 = m10;
    z11 = m11;
    z12 = m12;
    z13 = m13;
    z14 = m14;
    z15 = m15;

    t = 0;
    for (i = 0; i < 18; i++) {
      t = x0 ^= md2Pi[t];
      t = x1 ^= md2Pi[t];
      t = x2 ^= md2Pi[t];
      t = x3 ^= md2Pi[t];
      t = x4 ^= md2Pi[t];
      t = x5 ^= md2Pi[t];
      t = x6 ^= md2Pi[t];
      t = x7 ^= md2Pi[t];
      t = x8 ^= md2Pi[t];
      t = x9 ^= md2Pi[t];
      t = x10 ^= md2Pi[t];
      t = x11 ^= md2Pi[t];
      t = x12 ^= md2Pi[t];
      t = x13 ^= md2Pi[t];
      t = x14 ^= md2Pi[t];
      t = x15 ^= md2Pi[t];
      t = z0 ^= md2Pi[t];
      t = z1 ^= md2Pi[t];
      t = z2 ^= md2Pi[t];
      t = z3 ^= md2Pi[t];
      t = z4 ^= md2Pi[t];
      t = z5 ^= md2Pi[t];
      t = z6 ^= md2Pi[t];
      t = z7 ^= md2Pi[t];
      t = z8 ^= md2Pi[t];
      t = z9 ^= md2Pi[t];
      t = z10 ^= md2Pi[t];
      t = z11 ^= md2Pi[t];
      t = z12 ^= md2Pi[t];
      t = z13 ^= md2Pi[t];
      t = z14 ^= md2Pi[t];
      t = z15 ^= md2Pi[t];
      t = y0 ^= md2Pi[t];
      t = y1 ^= md2Pi[t];
      t = y2 ^= md2Pi[t];
      t = y3 ^= md2Pi[t];
      t = y4 ^= md2Pi[t];
      t = y5 ^= md2Pi[t];
      t = y6 ^= md2Pi[t];
      t = y7 ^= md2Pi[t];
      t = y8 ^= md2Pi[t];
      t = y9 ^= md2Pi[t];
      t = y10 ^= md2Pi[t];
      t = y11 ^= md2Pi[t];
      t = y12 ^= md2Pi[t];
      t = y13 ^= md2Pi[t];
      t = y14 ^= md2Pi[t];
      t = y15 ^= md2Pi[t];
      t = (t + i) & 0xFF;
    }

    state[0] = x0;
    state[1] = x1;
    state[2] = x2;
    state[3] = x3;
    state[4] = x4;
    state[5] = x5;
    state[6] = x6;
    state[7] = x7;
    state[8] = x8;
    state[9] = x9;
    state[10] = x10;
    state[11] = x11;
    state[12] = x12;
    state[13] = x13;
    state[14] = x14;
    state[15] = x15;

    t = checksum[15];
    t = checksum[0] ^= md2Pi[m0 ^ t];
    t = checksum[1] ^= md2Pi[m1 ^ t];
    t = checksum[2] ^= md2Pi[m2 ^ t];
    t = checksum[3] ^= md2Pi[m3 ^ t];
    t = checksum[4] ^= md2Pi[m4 ^ t];
    t = checksum[5] ^= md2Pi[m5 ^ t];
    t = checksum[6] ^= md2Pi[m6 ^ t];
    t = checksum[7] ^= md2Pi[m7 ^ t];
    t = checksum[8] ^= md2Pi[m8 ^ t];
    t = checksum[9] ^= md2Pi[m9 ^ t];
    t = checksum[10] ^= md2Pi[m10 ^ t];
    t = checksum[11] ^= md2Pi[m11 ^ t];
    t = checksum[12] ^= md2Pi[m12 ^ t];
    t = checksum[13] ^= md2Pi[m13 ^ t];
    t = checksum[14] ^= md2Pi[m14 ^ t];
    t = checksum[15] ^= md2Pi[m15 ^ t];
  }
}
