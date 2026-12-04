// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/md5/md5_common.dart';

const int _mask32 = 0xFFFFFFFF;

/// MD5 for the Dart VM, dart2wasm, and dart2js since Dart 3.0.
///
/// The 64 steps of [$update] are written out. Dart 2.19's dart2js cannot
/// compile this: its `SsaCodeGenerator.bitWidth` walks every `+`, `&`, `|`,
/// `^` and shift chain back to its leaves without memoizing, which takes
/// time exponential in the number of steps. Dart 3.0 dropped that walk;
/// Dart 2.19's dart2js uses `md5_loop.dart` instead.
class MD5Hash extends MD5HashBase {
  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    final x = sbuffer;
    final state = this.state;
    int a, b, c, d, t;

    a = state[0];
    b = state[1];
    c = state[2];
    d = state[3];

    // The 64 steps written out: constant shifts and word indices, and the
    // roles of a, b, c, d rotate instead of the values moving between them.
    // Only t is masked, as the rotation shifts it right. Bits above 31 of a
    // rotation or of ~x reach only bits above 31 of a, b, c, d: the bitwise
    // functions keep them there, the next t drops them, and so does the
    // store into the state (a Uint32List, not a view).
    // Round 1: a = b + ((a + F(b, c, d) + K[i] + X[k]) <<< s)
    t = (a + (d ^ (b & (c ^ d))) + md5K[0] + x[0]) & _mask32;
    a = b + ((t << 7) | (t >>> 25));
    t = (d + (c ^ (a & (b ^ c))) + md5K[1] + x[1]) & _mask32;
    d = a + ((t << 12) | (t >>> 20));
    t = (c + (b ^ (d & (a ^ b))) + md5K[2] + x[2]) & _mask32;
    c = d + ((t << 17) | (t >>> 15));
    t = (b + (a ^ (c & (d ^ a))) + md5K[3] + x[3]) & _mask32;
    b = c + ((t << 22) | (t >>> 10));
    t = (a + (d ^ (b & (c ^ d))) + md5K[4] + x[4]) & _mask32;
    a = b + ((t << 7) | (t >>> 25));
    t = (d + (c ^ (a & (b ^ c))) + md5K[5] + x[5]) & _mask32;
    d = a + ((t << 12) | (t >>> 20));
    t = (c + (b ^ (d & (a ^ b))) + md5K[6] + x[6]) & _mask32;
    c = d + ((t << 17) | (t >>> 15));
    t = (b + (a ^ (c & (d ^ a))) + md5K[7] + x[7]) & _mask32;
    b = c + ((t << 22) | (t >>> 10));
    t = (a + (d ^ (b & (c ^ d))) + md5K[8] + x[8]) & _mask32;
    a = b + ((t << 7) | (t >>> 25));
    t = (d + (c ^ (a & (b ^ c))) + md5K[9] + x[9]) & _mask32;
    d = a + ((t << 12) | (t >>> 20));
    t = (c + (b ^ (d & (a ^ b))) + md5K[10] + x[10]) & _mask32;
    c = d + ((t << 17) | (t >>> 15));
    t = (b + (a ^ (c & (d ^ a))) + md5K[11] + x[11]) & _mask32;
    b = c + ((t << 22) | (t >>> 10));
    t = (a + (d ^ (b & (c ^ d))) + md5K[12] + x[12]) & _mask32;
    a = b + ((t << 7) | (t >>> 25));
    t = (d + (c ^ (a & (b ^ c))) + md5K[13] + x[13]) & _mask32;
    d = a + ((t << 12) | (t >>> 20));
    t = (c + (b ^ (d & (a ^ b))) + md5K[14] + x[14]) & _mask32;
    c = d + ((t << 17) | (t >>> 15));
    t = (b + (a ^ (c & (d ^ a))) + md5K[15] + x[15]) & _mask32;
    b = c + ((t << 22) | (t >>> 10));

    // Round 2: a = b + ((a + G(b, c, d) + K[i] + X[k]) <<< s)
    t = (a + (c ^ (d & (b ^ c))) + md5K[16] + x[1]) & _mask32;
    a = b + ((t << 5) | (t >>> 27));
    t = (d + (b ^ (c & (a ^ b))) + md5K[17] + x[6]) & _mask32;
    d = a + ((t << 9) | (t >>> 23));
    t = (c + (a ^ (b & (d ^ a))) + md5K[18] + x[11]) & _mask32;
    c = d + ((t << 14) | (t >>> 18));
    t = (b + (d ^ (a & (c ^ d))) + md5K[19] + x[0]) & _mask32;
    b = c + ((t << 20) | (t >>> 12));
    t = (a + (c ^ (d & (b ^ c))) + md5K[20] + x[5]) & _mask32;
    a = b + ((t << 5) | (t >>> 27));
    t = (d + (b ^ (c & (a ^ b))) + md5K[21] + x[10]) & _mask32;
    d = a + ((t << 9) | (t >>> 23));
    t = (c + (a ^ (b & (d ^ a))) + md5K[22] + x[15]) & _mask32;
    c = d + ((t << 14) | (t >>> 18));
    t = (b + (d ^ (a & (c ^ d))) + md5K[23] + x[4]) & _mask32;
    b = c + ((t << 20) | (t >>> 12));
    t = (a + (c ^ (d & (b ^ c))) + md5K[24] + x[9]) & _mask32;
    a = b + ((t << 5) | (t >>> 27));
    t = (d + (b ^ (c & (a ^ b))) + md5K[25] + x[14]) & _mask32;
    d = a + ((t << 9) | (t >>> 23));
    t = (c + (a ^ (b & (d ^ a))) + md5K[26] + x[3]) & _mask32;
    c = d + ((t << 14) | (t >>> 18));
    t = (b + (d ^ (a & (c ^ d))) + md5K[27] + x[8]) & _mask32;
    b = c + ((t << 20) | (t >>> 12));
    t = (a + (c ^ (d & (b ^ c))) + md5K[28] + x[13]) & _mask32;
    a = b + ((t << 5) | (t >>> 27));
    t = (d + (b ^ (c & (a ^ b))) + md5K[29] + x[2]) & _mask32;
    d = a + ((t << 9) | (t >>> 23));
    t = (c + (a ^ (b & (d ^ a))) + md5K[30] + x[7]) & _mask32;
    c = d + ((t << 14) | (t >>> 18));
    t = (b + (d ^ (a & (c ^ d))) + md5K[31] + x[12]) & _mask32;
    b = c + ((t << 20) | (t >>> 12));

    // Round 3: a = b + ((a + H(b, c, d) + K[i] + X[k]) <<< s)
    t = (a + (b ^ c ^ d) + md5K[32] + x[5]) & _mask32;
    a = b + ((t << 4) | (t >>> 28));
    t = (d + (a ^ b ^ c) + md5K[33] + x[8]) & _mask32;
    d = a + ((t << 11) | (t >>> 21));
    t = (c + (d ^ a ^ b) + md5K[34] + x[11]) & _mask32;
    c = d + ((t << 16) | (t >>> 16));
    t = (b + (c ^ d ^ a) + md5K[35] + x[14]) & _mask32;
    b = c + ((t << 23) | (t >>> 9));
    t = (a + (b ^ c ^ d) + md5K[36] + x[1]) & _mask32;
    a = b + ((t << 4) | (t >>> 28));
    t = (d + (a ^ b ^ c) + md5K[37] + x[4]) & _mask32;
    d = a + ((t << 11) | (t >>> 21));
    t = (c + (d ^ a ^ b) + md5K[38] + x[7]) & _mask32;
    c = d + ((t << 16) | (t >>> 16));
    t = (b + (c ^ d ^ a) + md5K[39] + x[10]) & _mask32;
    b = c + ((t << 23) | (t >>> 9));
    t = (a + (b ^ c ^ d) + md5K[40] + x[13]) & _mask32;
    a = b + ((t << 4) | (t >>> 28));
    t = (d + (a ^ b ^ c) + md5K[41] + x[0]) & _mask32;
    d = a + ((t << 11) | (t >>> 21));
    t = (c + (d ^ a ^ b) + md5K[42] + x[3]) & _mask32;
    c = d + ((t << 16) | (t >>> 16));
    t = (b + (c ^ d ^ a) + md5K[43] + x[6]) & _mask32;
    b = c + ((t << 23) | (t >>> 9));
    t = (a + (b ^ c ^ d) + md5K[44] + x[9]) & _mask32;
    a = b + ((t << 4) | (t >>> 28));
    t = (d + (a ^ b ^ c) + md5K[45] + x[12]) & _mask32;
    d = a + ((t << 11) | (t >>> 21));
    t = (c + (d ^ a ^ b) + md5K[46] + x[15]) & _mask32;
    c = d + ((t << 16) | (t >>> 16));
    t = (b + (c ^ d ^ a) + md5K[47] + x[2]) & _mask32;
    b = c + ((t << 23) | (t >>> 9));

    // Round 4: a = b + ((a + I(b, c, d) + K[i] + X[k]) <<< s)
    t = (a + (c ^ (b | ~d)) + md5K[48] + x[0]) & _mask32;
    a = b + ((t << 6) | (t >>> 26));
    t = (d + (b ^ (a | ~c)) + md5K[49] + x[7]) & _mask32;
    d = a + ((t << 10) | (t >>> 22));
    t = (c + (a ^ (d | ~b)) + md5K[50] + x[14]) & _mask32;
    c = d + ((t << 15) | (t >>> 17));
    t = (b + (d ^ (c | ~a)) + md5K[51] + x[5]) & _mask32;
    b = c + ((t << 21) | (t >>> 11));
    t = (a + (c ^ (b | ~d)) + md5K[52] + x[12]) & _mask32;
    a = b + ((t << 6) | (t >>> 26));
    t = (d + (b ^ (a | ~c)) + md5K[53] + x[3]) & _mask32;
    d = a + ((t << 10) | (t >>> 22));
    t = (c + (a ^ (d | ~b)) + md5K[54] + x[10]) & _mask32;
    c = d + ((t << 15) | (t >>> 17));
    t = (b + (d ^ (c | ~a)) + md5K[55] + x[1]) & _mask32;
    b = c + ((t << 21) | (t >>> 11));
    t = (a + (c ^ (b | ~d)) + md5K[56] + x[8]) & _mask32;
    a = b + ((t << 6) | (t >>> 26));
    t = (d + (b ^ (a | ~c)) + md5K[57] + x[15]) & _mask32;
    d = a + ((t << 10) | (t >>> 22));
    t = (c + (a ^ (d | ~b)) + md5K[58] + x[6]) & _mask32;
    c = d + ((t << 15) | (t >>> 17));
    t = (b + (d ^ (c | ~a)) + md5K[59] + x[13]) & _mask32;
    b = c + ((t << 21) | (t >>> 11));
    t = (a + (c ^ (b | ~d)) + md5K[60] + x[4]) & _mask32;
    a = b + ((t << 6) | (t >>> 26));
    t = (d + (b ^ (a | ~c)) + md5K[61] + x[11]) & _mask32;
    d = a + ((t << 10) | (t >>> 22));
    t = (c + (a ^ (d | ~b)) + md5K[62] + x[2]) & _mask32;
    c = d + ((t << 15) | (t >>> 17));
    t = (b + (d ^ (c | ~a)) + md5K[63] + x[9]) & _mask32;
    b = c + ((t << 21) | (t >>> 11));

    state[0] += a;
    state[1] += b;
    state[2] += c;
    state[3] += d;
  }
}
