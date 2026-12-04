// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';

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

/// The parts of the MD5 sink shared by the unrolled (`md5_unrolled.dart`) and
/// loop (`md5_loop.dart`) implementations, which differ only in [$update].
///
/// This implementation is derived from the RSA Data Security, Inc.
/// [MD5 Message-Digest Algorithm][rfc1321].
///
/// [rfc1321]: https://www.ietf.org/rfc/rfc1321.html
abstract class MD5HashBase extends BlockHashSink implements ChainingStateSink {
  @override
  final Uint32List state;

  @override
  final int hashLength;

  MD5HashBase()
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

  /// Compresses the block in [buffer] (read through [sbuffer]) into [state].
  @override
  void $update([List<int>? block, int offset = 0, bool last = false]);

  @override
  Uint8List $finalize() {
    final buffer = this.buffer;
    int n = messageLengthInBits;
    int p = pos;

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
    buffer[56] = n;
    buffer[57] = n >>> 8;
    buffer[58] = n >>> 16;
    buffer[59] = n >>> 24;
    buffer[60] = n >>> 32;
    buffer[61] = n >>> 40;
    buffer[62] = n >>> 48;
    buffer[63] = n >>> 56;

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
