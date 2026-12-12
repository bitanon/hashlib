// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

const int _mask32 = 0xFFFFFFFF;

const _iv = <int>[
  0x67452301, // a
  0xEFCDAB89, // b
  0x98BADCFE, // c
  0x10325476, // d
];

/// The 64 MD5 constants [Formula: floor(2^32 * abs(sin(i + 1)))]
const md5K = <int>[
  0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, //
  0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
  0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be,
  0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
  0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
  0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
  0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
  0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
  0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
  0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
  0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
  0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
  0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
  0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
  0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
  0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391
];

/// The MD5 sink for the web (dart2js and dart2wasm): every value it shifts
/// fits in 32 bits. `md5_64bit.dart` is the VM copy.
///
/// This implementation is derived from the RSA Data Security, Inc.
/// [MD5 Message-Digest Algorithm][rfc1321].
///
/// [rfc1321]: https://www.ietf.org/rfc/rfc1321.html
final class MD5Hash extends BlockHashSink implements ChainingStateSink {
  @override
  final Uint32List state;

  @override
  final int hashLength;

  /// Creates a sink in its initial state.
  MD5Hash()
      : state = Uint32List(4),
        hashLength = 128 >>> 3,
        super(512 >>> 3) {
    // faster than Uint32List.fromList on a const list
    state[0] = _iv[0];
    state[1] = _iv[1];
    state[2] = _iv[2];
    state[3] = _iv[3];
  }

  @override
  void reset() {
    // faster than setAll, which takes an Iterable
    state[0] = _iv[0];
    state[1] = _iv[1];
    state[2] = _iv[2];
    state[3] = _iv[3];
    super.reset();
  }

  @override
  void dispose() {
    wipe(state);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    int p = pos, k;
    messageLength += end - start;
    while (start < end) {
      k = p + end - start;
      if (k > 64) k = 64;
      if (k - p >= 16 && chunk is Uint8List) {
        // a memmove between typed lists; a few bytes copy faster in the loop
        buffer.setRange(p, k, chunk, start);
        start += k - p;
        p = k;
      } else {
        for (; p < k; p++, start++) {
          buffer[p] = chunk[start];
        }
      }
      if (p == 64) {
        $update();
        p = 0;
      }
    }
    pos = p;
  }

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

  @override
  Uint8List $finalize() {
    final buffer = this.buffer;
    int hi = messageLength ~/ 0x20000000;
    int lo = (messageLength & 0x1FFFFFFF) << 3;
    int n, p = pos;

    // Adding the signature byte
    buffer[p++] = 0x80;

    // If no more space left in buffer for the message length
    if (p > 56) {
      buffer.fillRange(p, 64, 0);
      $update();
      p = 0;
    }

    // Fill remaining buffer to put the message length at the end
    buffer.fillRange(p, 56, 0);
    pos = 56;

    // Append original message length in bits to message (little-endian)
    buffer[56] = lo;
    buffer[57] = lo >>> 8;
    buffer[58] = lo >>> 16;
    buffer[59] = lo >>> 24;
    buffer[60] = hi;
    buffer[61] = hi >>> 8;
    buffer[62] = hi >>> 16;
    buffer[63] = hi >>> 24;

    // Update with the final block
    $update();

    // Convert the state to 8-bit byte array (little-endian)
    final bytes = Uint8List(16);
    for (int j = 0, i = 0; j < 16; i++, j += 4) {
      n = state[i];
      bytes[j] = n;
      bytes[j + 1] = n >>> 8;
      bytes[j + 2] = n >>> 16;
      bytes[j + 3] = n >>> 24;
    }
    return bytes;
  }
}
