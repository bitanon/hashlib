// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

const int _mask32 = 0xFFFFFFFF;

// The initial state as two 64-bit words, b:a and d:c
const int _iv0 = 0xEFCDAB8967452301;
const int _iv1 = 0x1032547698BADCFE;

/// The MD5 sink for the VM, where `int` has 64 bits. `md5_32bit.dart` is the
/// web copy (dart2js and dart2wasm).
///
/// It works on 64-bit words wherever MD5 allows: the state is two words,
/// the block is read as eight, and the length is written as one. A step
/// still adds and rotates one 32-bit word, as RFC 1321 defines it.
///
/// This implementation is derived from the RSA Data Security, Inc.
/// [MD5 Message-Digest Algorithm][rfc1321].
///
/// [rfc1321]: https://www.ietf.org/rfc/rfc1321.html
final class MD5Hash extends BlockHashSink implements ChainingStateSink {
  /// The state as two 64-bit words: `b:a` and `d:c`
  final Uint64List qstate = Uint64List(2);

  /// The [qstate] as four 32-bit words: a, b, c, d. Made on first use, by
  /// HMAC only.
  @override
  late final Uint32List state = Uint32List.view(qstate.buffer);

  @override
  final int hashLength;

  /// The [buffer] as Uint64List
  late final Uint64List qbuffer = Uint64List.view(buffer.buffer);

  /// Creates a sink in its initial state.
  MD5Hash()
      : hashLength = 128 >>> 3,
        super(512 >>> 3) {
    qstate[0] = _iv0;
    qstate[1] = _iv1;
  }

  @override
  void reset() {
    qstate[0] = _iv0;
    qstate[1] = _iv1;
    super.reset();
  }

  @override
  void dispose() {
    wipe(qstate);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    int p = pos, k;
    messageLength += end - start;

    // Top up a partly filled buffer
    if (p > 0) {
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
      if (p < 64) {
        pos = p;
        return;
      }
      $update();
      p = 0;
    }

    // Whole blocks
    final n = (end - start) & ~63;
    if (n > 0) {
      final q = qbuffer;
      if (chunk is Uint8List) {
        k = chunk.offsetInBytes + start;
        if (n >= 256 && k & 7 == 0) {
          // Read in place as 64-bit words, without a copy. The view and
          // `buffer` cost two allocations, so only from 4 blocks.
          final v = Uint64List.view(chunk.buffer, k, n >>> 3);
          for (k = 0; k < v.length; k += 8) {
            _compress(v, k);
          }
          start += n;
        } else {
          for (k = start + n; start < k; start += 64) {
            buffer.setRange(0, 64, chunk, start);
            _compress(q, 0);
          }
        }
      } else {
        for (k = start + n; start < k;) {
          for (p = 0; p < 64; p++, start++) {
            buffer[p] = chunk[start];
          }
          _compress(q, 0);
        }
        p = 0;
      }
    }

    // The rest, less than a block
    if (end - start >= 16 && chunk is Uint8List) {
      buffer.setRange(0, end - start, chunk, start);
      p = end - start;
    } else {
      for (; start < end; p++, start++) {
        buffer[p] = chunk[start];
      }
    }
    pos = p;
  }

  @override
  @pragma('vm:prefer-inline')
  void $update([
    List<int>? block,
    int offset = 0,
    bool last = false,
  ]) =>
      _compress(qbuffer, 0);

  /// Hashes the block of 8 words [q] holds from index [i].
  void _compress(Uint64List q, int i) {
    // the last index first: it bounds the others
    final w7 = q[i + 7];
    final w0 = q[i];
    final w1 = q[i + 1];
    final w2 = q[i + 2];
    final w3 = q[i + 3];
    final w4 = q[i + 4];
    final w5 = q[i + 5];
    final w6 = q[i + 6];
    final s = qstate;
    int a, b, c, d, u;

    // a and c keep b and d above bit 31, where the steps allow any bits
    a = s[0];
    b = a >>> 32;
    c = s[1];
    d = c >>> 32;

    // Round 1: a = b + ((a + F(b, c, d) + K[i] + X[k]) <<< s)
    u = w0 + 0xd76aa478 + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u << 32) >>> 57);
    u = (w0 >>> 32) + 0xe8c7b756 + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u << 32) >>> 52);
    u = w1 + 0x242070db + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u << 32) >>> 47);
    u = (w1 >>> 32) + 0xc1bdceee + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u << 32) >>> 42);
    u = w2 + 0xf57c0faf + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u << 32) >>> 57);
    u = (w2 >>> 32) + 0x4787c62a + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u << 32) >>> 52);
    u = w3 + 0xa8304613 + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u << 32) >>> 47);
    u = (w3 >>> 32) + 0xfd469501 + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u << 32) >>> 42);
    u = w4 + 0x698098d8 + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u << 32) >>> 57);
    u = (w4 >>> 32) + 0x8b44f7af + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u << 32) >>> 52);
    u = w5 + 0xffff5bb1 + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u << 32) >>> 47);
    u = (w5 >>> 32) + 0x895cd7be + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u << 32) >>> 42);
    u = w6 + 0x6b901122 + a + (d ^ (b & (c ^ d)));
    a = b + (u << 7) + ((u << 32) >>> 57);
    u = (w6 >>> 32) + 0xfd987193 + d + (c ^ (a & (b ^ c)));
    d = a + (u << 12) + ((u << 32) >>> 52);
    u = w7 + 0xa679438e + c + (b ^ (d & (a ^ b)));
    c = d + (u << 17) + ((u << 32) >>> 47);
    u = (w7 >>> 32) + 0x49b40821 + b + (a ^ (c & (d ^ a)));
    b = c + (u << 22) + ((u << 32) >>> 42);

    // Round 2: a = b + ((a + G(b, c, d) + K[i] + X[k]) <<< s)
    u = (w0 >>> 32) + 0xf61e2562 + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u << 32) >>> 59);
    u = w3 + 0xc040b340 + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u << 32) >>> 55);
    u = (w5 >>> 32) + 0x265e5a51 + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u << 32) >>> 50);
    u = w0 + 0xe9b6c7aa + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u << 32) >>> 44);
    u = (w2 >>> 32) + 0xd62f105d + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u << 32) >>> 59);
    u = w5 + 0x02441453 + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u << 32) >>> 55);
    u = (w7 >>> 32) + 0xd8a1e681 + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u << 32) >>> 50);
    u = w2 + 0xe7d3fbc8 + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u << 32) >>> 44);
    u = (w4 >>> 32) + 0x21e1cde6 + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u << 32) >>> 59);
    u = w7 + 0xc33707d6 + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u << 32) >>> 55);
    u = (w1 >>> 32) + 0xf4d50d87 + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u << 32) >>> 50);
    u = w4 + 0x455a14ed + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u << 32) >>> 44);
    u = (w6 >>> 32) + 0xa9e3e905 + a + (c & ~d) + (b & d);
    a = b + (u << 5) + ((u << 32) >>> 59);
    u = w1 + 0xfcefa3f8 + d + (b & ~c) + (a & c);
    d = a + (u << 9) + ((u << 32) >>> 55);
    u = (w3 >>> 32) + 0x676f02d9 + c + (a & ~b) + (d & b);
    c = d + (u << 14) + ((u << 32) >>> 50);
    u = w6 + 0x8d2a4c8a + b + (d & ~a) + (c & a);
    b = c + (u << 20) + ((u << 32) >>> 44);

    // Round 3: a = b + ((a + H(b, c, d) + K[i] + X[k]) <<< s)
    u = (w2 >>> 32) + 0xfffa3942 + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u << 32) >>> 60);
    u = w4 + 0x8771f681 + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u << 32) >>> 53);
    u = (w5 >>> 32) + 0x6d9d6122 + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u << 32) >>> 48);
    u = w7 + 0xfde5380c + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u << 32) >>> 41);
    u = (w0 >>> 32) + 0xa4beea44 + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u << 32) >>> 60);
    u = w2 + 0x4bdecfa9 + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u << 32) >>> 53);
    u = (w3 >>> 32) + 0xf6bb4b60 + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u << 32) >>> 48);
    u = w5 + 0xbebfbc70 + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u << 32) >>> 41);
    u = (w6 >>> 32) + 0x289b7ec6 + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u << 32) >>> 60);
    u = w0 + 0xeaa127fa + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u << 32) >>> 53);
    u = (w1 >>> 32) + 0xd4ef3085 + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u << 32) >>> 48);
    u = w3 + 0x04881d05 + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u << 32) >>> 41);
    u = (w4 >>> 32) + 0xd9d4d039 + a + (b ^ (c ^ d));
    a = b + (u << 4) + ((u << 32) >>> 60);
    u = w6 + 0xe6db99e5 + d + (a ^ (b ^ c));
    d = a + (u << 11) + ((u << 32) >>> 53);
    u = (w7 >>> 32) + 0x1fa27cf8 + c + (d ^ (a ^ b));
    c = d + (u << 16) + ((u << 32) >>> 48);
    u = w1 + 0xc4ac5665 + b + (c ^ (d ^ a));
    b = c + (u << 23) + ((u << 32) >>> 41);

    // Round 4: a = b + ((a + I(b, c, d) + K[i] + X[k]) <<< s)
    u = w0 + 0xf4292244 + a + (c ^ (b | ~d));
    a = b + (u << 6) + ((u << 32) >>> 58);
    u = (w3 >>> 32) + 0x432aff97 + d + (b ^ (a | ~c));
    d = a + (u << 10) + ((u << 32) >>> 54);
    u = w7 + 0xab9423a7 + c + (a ^ (d | ~b));
    c = d + (u << 15) + ((u << 32) >>> 49);
    u = (w2 >>> 32) + 0xfc93a039 + b + (d ^ (c | ~a));
    b = c + (u << 21) + ((u << 32) >>> 43);
    u = w6 + 0x655b59c3 + a + (c ^ (b | ~d));
    a = b + (u << 6) + ((u << 32) >>> 58);
    u = (w1 >>> 32) + 0x8f0ccc92 + d + (b ^ (a | ~c));
    d = a + (u << 10) + ((u << 32) >>> 54);
    u = w5 + 0xffeff47d + c + (a ^ (d | ~b));
    c = d + (u << 15) + ((u << 32) >>> 49);
    u = (w0 >>> 32) + 0x85845dd1 + b + (d ^ (c | ~a));
    b = c + (u << 21) + ((u << 32) >>> 43);
    u = w4 + 0x6fa87e4f + a + (c ^ (b | ~d));
    a = b + (u << 6) + ((u << 32) >>> 58);
    u = (w7 >>> 32) + 0xfe2ce6e0 + d + (b ^ (a | ~c));
    d = a + (u << 10) + ((u << 32) >>> 54);
    u = w3 + 0xa3014314 + c + (a ^ (d | ~b));
    c = d + (u << 15) + ((u << 32) >>> 49);
    u = (w6 >>> 32) + 0x4e0811a1 + b + (d ^ (c | ~a));
    b = c + (u << 21) + ((u << 32) >>> 43);
    u = w2 + 0xf7537e82 + a + (c ^ (b | ~d));
    a = b + (u << 6) + ((u << 32) >>> 58);
    u = (w5 >>> 32) + 0xbd3af235 + d + (b ^ (a | ~c));
    d = a + (u << 10) + ((u << 32) >>> 54);
    u = w1 + 0x2ad7d2bb + c + (a ^ (d | ~b));
    c = d + (u << 15) + ((u << 32) >>> 49);
    u = (w4 >>> 32) + 0xeb86d391 + b + (d ^ (c | ~a));
    b = c + (u << 21) + ((u << 32) >>> 43);

    // Add to the state, one 64-bit word per pair
    u = s[0];
    s[0] = (((u >>> 32) + b) << 32) | ((u + a) & _mask32);
    u = s[1];
    s[1] = (((u >>> 32) + d) << 32) | ((u + c) & _mask32);
  }

  @override
  Uint8List $finalize() {
    final buffer = this.buffer;
    int p = pos;

    // Adding the signature byte
    buffer[p++] = 0x80;

    // If no more space left in buffer for the message length
    if (p > 56) {
      buffer.fillRange(p, 64, 0);
      _compress(qbuffer, 0);
      p = 0;
    }

    // Fill remaining buffer to put the message length at the end
    buffer.fillRange(p, 56, 0);
    pos = 56;

    // The message length in bits, modulo 2^64, as one little-endian word
    qbuffer[7] = messageLength << 3;

    // Update with the final block
    _compress(qbuffer, 0);

    // Write the state as bytes (little-endian), one 64-bit word at a time
    final bytes = Uint8List(16);
    int n = qstate[0];
    bytes[0] = n;
    bytes[1] = n >>> 8;
    bytes[2] = n >>> 16;
    bytes[3] = n >>> 24;
    bytes[4] = n >>> 32;
    bytes[5] = n >>> 40;
    bytes[6] = n >>> 48;
    bytes[7] = n >>> 56;
    n = qstate[1];
    bytes[8] = n;
    bytes[9] = n >>> 8;
    bytes[10] = n >>> 16;
    bytes[11] = n >>> 24;
    bytes[12] = n >>> 32;
    bytes[13] = n >>> 40;
    bytes[14] = n >>> 48;
    bytes[15] = n >>> 56;
    return bytes;
  }
}
