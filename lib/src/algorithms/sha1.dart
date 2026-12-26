// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

const int _mask32 = 0xFFFFFFFF;

const bool _isJS = identical(1, 1.0);

// Masks of a byte swap, written as products: dart2js refuses a literal
// above 2^53, even in code that it never runs.
const int _m8 = 0x00FF00FF * 0x100000001;
const int _m16 = 0x0000FFFF * 0x100000001;

const _iv = <int>[
  0x67452301, // a
  0xEFCDAB89, // b
  0x98BADCFE, // c
  0x10325476, // d
  0xC3D2E1F0, // e
];

/// This implementation is derived from The Internet Society
/// [US Secure Hash Algorithm 1 (SHA1)][rfc3174].
///
/// [rfc3174]: https://www.ietf.org/rfc/rfc3174.html
final class SHA1Hash extends BlockHashSink implements ChainingStateSink {
  @override
  final Uint32List state;

  /// The 80-word message schedule.
  final Uint32List chunk;

  @override
  final int hashLength;

  /// Creates a sink in its initial state.
  SHA1Hash()
      : chunk = Uint32List(80),
        hashLength = 160 >>> 3,
        state = Uint32List.fromList(_iv),
        super(512 >>> 3);

  @override
  void reset() {
    state.setAll(0, _iv);
    super.reset();
  }

  @override
  void dispose() {
    wipe(state);
    wipe(chunk);
    super.dispose();
  }

  // On the VM the input never reaches [$update]: a read of `block[j]` there
  // is a call once the compiler cannot prove that every list a program
  // hashes is of one class, and hashing a typed-data view anywhere is
  // enough (1.4x slower at 1 KiB, 1.6x at 55 bytes). A [ByteData] has one
  // class, so whole blocks are read through one, in place, and the rest is
  // copied to [buffer], which is read as the class its constructor made.
  @override
  void $process(List<int> chunk, int start, int end) =>
      _isJS ? super.$process(chunk, start, end) : _read(chunk, start, end);

  /// [$process] on the VM.
  @pragma('vm:prefer-inline')
  void _read(List<int> chunk, int start, int end) {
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
      _own();
      p = 0;
    }

    // Whole blocks
    final n = (end - start) & ~63;
    if (n > 0) {
      if (chunk is Uint8List) {
        if (n >= 128) {
          // The view costs an allocation, so only from 2 blocks.
          final v = chunk.buffer.asByteData(chunk.offsetInBytes + start, n);
          for (k = 0; k < n; k += 64) {
            _load(v, k);
            _compress();
          }
          start += n;
        } else {
          buffer.setRange(0, 64, chunk, start);
          _own();
          start += 64;
        }
      } else {
        for (k = start + n; start < k;) {
          for (p = 0; p < 64; p++, start++) {
            buffer[p] = chunk[start];
          }
          _own();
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

  /// Hashes the block in [buffer].
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  void _own() {
    // In range: [buffer] has the 64 bytes and [chunk] the 80 words that the
    // constructor made.
    final b = buffer;
    final w = chunk;
    for (int i = 0, j = 0; i < 16; i++, j += 4) {
      w[i] = (b[j] << 24) | (b[j + 1] << 16) | (b[j + 2] << 8) | b[j + 3];
    }
    _compress();
  }

  /// Reads the 16 big-endian words of the block at [o] of [v].
  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  void _load(ByteData v, int o) {
    // In range: [_read] makes [v] of a multiple of 64 bytes and passes the
    // start of one of its blocks, and [chunk] has 80 words.
    //
    // Two words a read: 8 bytes in host order, then the bytes of each half
    // swapped in two steps.
    final w = chunk;
    int x;
    x = v.getUint64(o, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[0] = x & _mask32;
    w[1] = x >>> 32;
    x = v.getUint64(o + 8, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[2] = x & _mask32;
    w[3] = x >>> 32;
    x = v.getUint64(o + 16, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[4] = x & _mask32;
    w[5] = x >>> 32;
    x = v.getUint64(o + 24, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[6] = x & _mask32;
    w[7] = x >>> 32;
    x = v.getUint64(o + 32, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[8] = x & _mask32;
    w[9] = x >>> 32;
    x = v.getUint64(o + 40, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[10] = x & _mask32;
    w[11] = x >>> 32;
    x = v.getUint64(o + 48, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[12] = x & _mask32;
    w[13] = x >>> 32;
    x = v.getUint64(o + 56, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[14] = x & _mask32;
    w[15] = x >>> 32;
  }

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // In range: the check leaves [offset] to [offset] + 63 inside [block],
    // and [chunk] has the 80 words that the constructor made.
    if (offset < 0 || offset > block.length - 64) {
      throw RangeError.range(offset, 0, block.length - 64, 'offset');
    }
    final w = chunk;
    int i, j;

    // Convert the block to chunk
    if (block is Uint8List) {
      // bytes need no mask, and the reads are not interface calls
      j = offset;
      for (i = 0; i < 16; i++, j += 4) {
        w[i] = (block[j] << 24) |
            (block[j + 1] << 16) |
            (block[j + 2] << 8) |
            block[j + 3];
      }
    } else {
      j = offset;
      for (i = 0; i < 16; i++, j += 4) {
        w[i] = ((block[j] & 0xFF) << 24) |
            ((block[j + 1] & 0xFF) << 16) |
            ((block[j + 2] & 0xFF) << 8) |
            (block[j + 3] & 0xFF);
      }
    }
    _compress();
  }

  /// Hashes the block whose 16 words are in [chunk].
  @pragma('vm:unsafe:no-bounds-checks')
  void _compress() {
    // In range: [chunk] has 80 words and [state] 5, both made in the
    // constructor.
    final w = chunk;
    final state = this.state;
    int a, b, c, d, e;
    int t, x, ch, i;
    a = state[0];
    b = state[1];
    c = state[2];
    d = state[3];
    e = state[4];

    // Extend the first 16 words into the remaining 64 words
    for (i = 16; i < 80; i++) {
      x = w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16];
      w[i] = (x << 1) | ((x & _mask32) >>> 31);
    }

    for (i = 0; i < 20; i++) {
      ch = (b & c) | ((~b) & d);
      t = ((a << 5) & _mask32) | (a >>> 27);
      x = t + ch + e + w[i] + 0x5A827999;
      e = d;
      d = c;
      c = ((b << 30) & _mask32) | (b >>> 2);
      b = a;
      a = x & _mask32;
    }

    for (; i < 40; i++) {
      ch = (b ^ c ^ d);
      t = ((a << 5) & _mask32) | (a >>> 27);
      x = t + ch + e + w[i] + 0x6ED9EBA1;
      e = d;
      d = c;
      c = ((b << 30) & _mask32) | (b >>> 2);
      b = a;
      a = x & _mask32;
    }

    for (; i < 60; i++) {
      ch = ((b & c) | (b & d) | (c & d));
      t = ((a << 5) & _mask32) | (a >>> 27);
      x = t + ch + e + w[i] + 0x8F1BBCDC;
      e = d;
      d = c;
      c = ((b << 30) & _mask32) | (b >>> 2);
      b = a;
      a = x & _mask32;
    }

    for (; i < 80; i++) {
      ch = (b ^ c ^ d);
      t = ((a << 5) & _mask32) | (a >>> 27);
      x = t + ch + e + w[i] + 0xCA62C1D6;
      e = d;
      d = c;
      c = ((b << 30) & _mask32) | (b >>> 2);
      b = a;
      a = x & _mask32;
    }

    state[0] += a;
    state[1] += b;
    state[2] += c;
    state[3] += d;
    state[4] += e;
  }

  @override
  Uint8List $finalize() {
    // Adding the signature byte
    buffer[pos++] = 0x80;

    // If no more space left in buffer for the message length
    if (pos > 56) {
      for (; pos < 64; pos++) {
        buffer[pos] = 0;
      }
      _own();
      pos = 0;
    }

    // Fill remaining buffer to put the message length at the end
    for (; pos < 56; pos++) {
      buffer[pos] = 0;
    }

    // Append original message length in bits to message
    int hi = messageLength ~/ 0x20000000;
    int lo = (messageLength & 0x1FFFFFFF) << 3;
    buffer[56] = hi >>> 24;
    buffer[57] = hi >>> 16;
    buffer[58] = hi >>> 8;
    buffer[59] = hi;
    buffer[60] = lo >>> 24;
    buffer[61] = lo >>> 16;
    buffer[62] = lo >>> 8;
    buffer[63] = lo;

    // Update with the final block
    _own();

    // Convert the state to 8-bit byte array
    var bytes = Uint8List(hashLength);
    for (int j = 0, i = 0; j < hashLength; i++, j += 4) {
      bytes[j] = state[i] >>> 24;
      bytes[j + 1] = state[i] >>> 16;
      bytes[j + 2] = state[i] >>> 8;
      bytes[j + 3] = state[i];
    }
    return bytes;
  }
}
