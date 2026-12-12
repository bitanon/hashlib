// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';

/// The high half of a 64-bit word: every MD5 word is kept there.
const int _hi = 0xFFFFFFFF << 32;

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

/// The MD5 sink for the VM, where `int` has 64 bits. `md5_32bit.dart` is the
/// web copy (dart2js and dart2wasm).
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

  /// The block buffer as 8 64-bit words.
  late final Uint64List _words = Uint64List.view(buffer.buffer);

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
    // Every word is held in the high half of a 64-bit int, with the low half
    // zero: a 64-bit sum then wraps modulo 2^32 by itself, so nothing is
    // masked. The bitwise functions keep the low half zero, except ~d in I,
    // written d ^ _hi instead. A rotation by s is the sum of u << s and the
    // top s bits of u moved down to bit 32; the two share no bit.
    //
    // The steps are ordered for a short dependency chain: only the newest of
    // a, b, c, d waits. X[k] + K[i] + a is summed before F joins, and G is
    // the sum (c & ~d) + (b & d), whose terms share no bit, so only b & d
    // waits.

    // Each 64-bit word holds two message words, the first in its low half:
    // MD5 reads little-endian words, as the VM's views do.
    final q = _words;
    int u;
    u = q[0];
    final x0 = u << 32, x1 = u & _hi;
    u = q[1];
    final x2 = u << 32, x3 = u & _hi;
    u = q[2];
    final x4 = u << 32, x5 = u & _hi;
    u = q[3];
    final x6 = u << 32, x7 = u & _hi;
    u = q[4];
    final x8 = u << 32, x9 = u & _hi;
    u = q[5];
    final x10 = u << 32, x11 = u & _hi;
    u = q[6];
    final x12 = u << 32, x13 = u & _hi;
    u = q[7];
    final x14 = u << 32, x15 = u & _hi;

    final state = this.state;
    int a = state[0] << 32;
    int b = state[1] << 32;
    int c = state[2] << 32;
    int d = state[3] << 32;

    // Round 1: a = b + ((a + F(b, c, d) + K[i] + X[k]) <<< s)
    u = x0 + (0xd76aa478 << 32) + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u >>> 57) << 32);
    u = x1 + (0xe8c7b756 << 32) + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u >>> 52) << 32);
    u = x2 + (0x242070db << 32) + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u >>> 47) << 32);
    u = x3 + (0xc1bdceee << 32) + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u >>> 42) << 32);
    u = x4 + (0xf57c0faf << 32) + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u >>> 57) << 32);
    u = x5 + (0x4787c62a << 32) + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u >>> 52) << 32);
    u = x6 + (0xa8304613 << 32) + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u >>> 47) << 32);
    u = x7 + (0xfd469501 << 32) + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u >>> 42) << 32);
    u = x8 + (0x698098d8 << 32) + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u >>> 57) << 32);
    u = x9 + (0x8b44f7af << 32) + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u >>> 52) << 32);
    u = x10 + (0xffff5bb1 << 32) + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u >>> 47) << 32);
    u = x11 + (0x895cd7be << 32) + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u >>> 42) << 32);
    u = x12 + (0x6b901122 << 32) + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u >>> 57) << 32);
    u = x13 + (0xfd987193 << 32) + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u >>> 52) << 32);
    u = x14 + (0xa679438e << 32) + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u >>> 47) << 32);
    u = x15 + (0x49b40821 << 32) + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u >>> 42) << 32);

    // Round 2: a = b + ((a + G(b, c, d) + K[i] + X[k]) <<< s)
    u = x1 + (0xf61e2562 << 32) + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u >>> 59) << 32);
    u = x6 + (0xc040b340 << 32) + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u >>> 55) << 32);
    u = x11 + (0x265e5a51 << 32) + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u >>> 50) << 32);
    u = x0 + (0xe9b6c7aa << 32) + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u >>> 44) << 32);
    u = x5 + (0xd62f105d << 32) + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u >>> 59) << 32);
    u = x10 + (0x02441453 << 32) + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u >>> 55) << 32);
    u = x15 + (0xd8a1e681 << 32) + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u >>> 50) << 32);
    u = x4 + (0xe7d3fbc8 << 32) + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u >>> 44) << 32);
    u = x9 + (0x21e1cde6 << 32) + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u >>> 59) << 32);
    u = x14 + (0xc33707d6 << 32) + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u >>> 55) << 32);
    u = x3 + (0xf4d50d87 << 32) + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u >>> 50) << 32);
    u = x8 + (0x455a14ed << 32) + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u >>> 44) << 32);
    u = x13 + (0xa9e3e905 << 32) + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u >>> 59) << 32);
    u = x2 + (0xfcefa3f8 << 32) + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u >>> 55) << 32);
    u = x7 + (0x676f02d9 << 32) + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u >>> 50) << 32);
    u = x12 + (0x8d2a4c8a << 32) + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u >>> 44) << 32);

    // Round 3: a = b + ((a + H(b, c, d) + K[i] + X[k]) <<< s)
    u = x5 + (0xfffa3942 << 32) + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u >>> 60) << 32);
    u = x8 + (0x8771f681 << 32) + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u >>> 53) << 32);
    u = x11 + (0x6d9d6122 << 32) + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u >>> 48) << 32);
    u = x14 + (0xfde5380c << 32) + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u >>> 41) << 32);
    u = x1 + (0xa4beea44 << 32) + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u >>> 60) << 32);
    u = x4 + (0x4bdecfa9 << 32) + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u >>> 53) << 32);
    u = x7 + (0xf6bb4b60 << 32) + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u >>> 48) << 32);
    u = x10 + (0xbebfbc70 << 32) + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u >>> 41) << 32);
    u = x13 + (0x289b7ec6 << 32) + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u >>> 60) << 32);
    u = x0 + (0xeaa127fa << 32) + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u >>> 53) << 32);
    u = x3 + (0xd4ef3085 << 32) + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u >>> 48) << 32);
    u = x6 + (0x04881d05 << 32) + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u >>> 41) << 32);
    u = x9 + (0xd9d4d039 << 32) + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u >>> 60) << 32);
    u = x12 + (0xe6db99e5 << 32) + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u >>> 53) << 32);
    u = x15 + (0x1fa27cf8 << 32) + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u >>> 48) << 32);
    u = x2 + (0xc4ac5665 << 32) + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u >>> 41) << 32);

    // Round 4: a = b + ((a + I(b, c, d) + K[i] + X[k]) <<< s)
    u = x0 + (0xf4292244 << 32) + a + (c ^ (b | (d ^ _hi)));
    a = b + (u << 6) + ((u >>> 58) << 32);
    u = x7 + (0x432aff97 << 32) + d + (b ^ (a | (c ^ _hi)));
    d = a + (u << 10) + ((u >>> 54) << 32);
    u = x14 + (0xab9423a7 << 32) + c + (a ^ (d | (b ^ _hi)));
    c = d + (u << 15) + ((u >>> 49) << 32);
    u = x5 + (0xfc93a039 << 32) + b + (d ^ (c | (a ^ _hi)));
    b = c + (u << 21) + ((u >>> 43) << 32);
    u = x12 + (0x655b59c3 << 32) + a + (c ^ (b | (d ^ _hi)));
    a = b + (u << 6) + ((u >>> 58) << 32);
    u = x3 + (0x8f0ccc92 << 32) + d + (b ^ (a | (c ^ _hi)));
    d = a + (u << 10) + ((u >>> 54) << 32);
    u = x10 + (0xffeff47d << 32) + c + (a ^ (d | (b ^ _hi)));
    c = d + (u << 15) + ((u >>> 49) << 32);
    u = x1 + (0x85845dd1 << 32) + b + (d ^ (c | (a ^ _hi)));
    b = c + (u << 21) + ((u >>> 43) << 32);
    u = x8 + (0x6fa87e4f << 32) + a + (c ^ (b | (d ^ _hi)));
    a = b + (u << 6) + ((u >>> 58) << 32);
    u = x15 + (0xfe2ce6e0 << 32) + d + (b ^ (a | (c ^ _hi)));
    d = a + (u << 10) + ((u >>> 54) << 32);
    u = x6 + (0xa3014314 << 32) + c + (a ^ (d | (b ^ _hi)));
    c = d + (u << 15) + ((u >>> 49) << 32);
    u = x13 + (0x4e0811a1 << 32) + b + (d ^ (c | (a ^ _hi)));
    b = c + (u << 21) + ((u >>> 43) << 32);
    u = x4 + (0xf7537e82 << 32) + a + (c ^ (b | (d ^ _hi)));
    a = b + (u << 6) + ((u >>> 58) << 32);
    u = x11 + (0xbd3af235 << 32) + d + (b ^ (a | (c ^ _hi)));
    d = a + (u << 10) + ((u >>> 54) << 32);
    u = x2 + (0x2ad7d2bb << 32) + c + (a ^ (d | (b ^ _hi)));
    c = d + (u << 15) + ((u >>> 49) << 32);
    u = x9 + (0xeb86d391 << 32) + b + (d ^ (c | (a ^ _hi)));
    b = c + (u << 21) + ((u >>> 43) << 32);

    state[0] += a >>> 32;
    state[1] += b >>> 32;
    state[2] += c >>> 32;
    state[3] += d >>> 32;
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
