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

// Initialize array of round constants
const List<int> _k = [
  0x428A2F98, 0x71374491, 0xB5C0FBCF, 0xE9B5DBA5, //
  0x3956C25B, 0x59F111F1, 0x923F82A4, 0xAB1C5ED5,
  0xD807AA98, 0x12835B01, 0x243185BE, 0x550C7DC3,
  0x72BE5D74, 0x80DEB1FE, 0x9BDC06A7, 0xC19BF174,
  0xE49B69C1, 0xEFBE4786, 0x0FC19DC6, 0x240CA1CC,
  0x2DE92C6F, 0x4A7484AA, 0x5CB0A9DC, 0x76F988DA,
  0x983E5152, 0xA831C66D, 0xB00327C8, 0xBF597FC7,
  0xC6E00BF3, 0xD5A79147, 0x06CA6351, 0x14292967,
  0x27B70A85, 0x2E1B2138, 0x4D2C6DFC, 0x53380D13,
  0x650A7354, 0x766A0ABB, 0x81C2C92E, 0x92722C85,
  0xA2BFE8A1, 0xA81A664B, 0xC24B8B70, 0xC76C51A3,
  0xD192E819, 0xD6990624, 0xF40E3585, 0x106AA070,
  0x19A4C116, 0x1E376C08, 0x2748774C, 0x34B0BCB5,
  0x391C0CB3, 0x4ED8AA4A, 0x5B9CCA4F, 0x682E6FF3,
  0x748F82EE, 0x78A5636F, 0x84C87814, 0x8CC70208,
  0x90BEFFFA, 0xA4506CEB, 0xBEF9A3F7, 0xC67178F2,
];

/// Implementation is derived from [RFC6234][rfc6234] which follows the
/// [FIPS 180-4][fips180] standard for SHA and SHA-based HMAC and HKDF.
///
/// [rfc6234]: https://www.ietf.org/rfc/rfc6234.html
/// [fips180]: https://csrc.nist.gov/publications/detail/fips/180/4/final
class SHA2of512 extends BlockHashSink implements ChainingStateSink {
  /// The initial hash value.
  final List<int> seed;
  @override
  final Uint32List state;

  /// The 64-word message schedule.
  final Uint32List chunk;

  @override
  final int hashLength;

  /// For internal use only.
  SHA2of512({
    required this.seed,
    required this.hashLength,
  })  : chunk = Uint32List(64),
        state = Uint32List.fromList(seed),
        super(64);

  @override
  void reset() {
    state.setAll(0, seed);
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
  // hashes is of one class, and a typed-data view anywhere, or input taken
  // out of a list, is enough (SHA-256 1.3x slower at 1 KiB, 1.5x at 55
  // bytes). A [ByteData] has one class, so whole blocks are read through
  // one, in place, and the rest is copied to [buffer], which is read as the
  // class its constructor made.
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
    // In range: [buffer] has the 64 bytes and [chunk] the 64 words that the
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
    // start of one of its blocks, and [chunk] has 64 words.
    //
    // Two words a read: 8 bytes in host order, then the bytes of each half
    // swapped in two steps. A big-endian `getUint32` a word was 6% slower
    // at 1 KiB.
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
    // and [chunk] has the 64 words that the constructor made.
    if (offset < 0 || offset > block.length - 64) {
      throw RangeError.range(offset, 0, block.length - 64, 'offset');
    }
    final w = chunk;

    // Convert the block to big-endian words. A [Uint8List] (the buffer, and
    // most input) is read through its own type: through [List] every read
    // is an interface call once a program passes more than one list type.
    if (block is Uint8List) {
      for (int i = 0, j = offset; i < 16; i++, j += 4) {
        w[i] = (block[j] << 24) |
            (block[j + 1] << 16) |
            (block[j + 2] << 8) |
            block[j + 3];
      }
    } else {
      for (int i = 0, j = offset; i < 16; i++, j += 4) {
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
    // In range: [chunk] has 64 words and [state] the 8 of [seed] (every
    // subclass passes 8), both made in the constructor; [_k] has 64.
    final w = chunk;
    final state = this.state;
    int a, b, c, d, e, f, g, h, t, x, y;

    // Extend the first 16 words into the 64 words. Every word is below 2^32,
    // so a rotation needs no mask on its input. Nor does the sum: the bits
    // the left shifts push past bit 31 cannot reach the low 32 bits, and the
    // store into the Uint32List (not a view, so on dart2wasm too) cuts them.
    for (int i = 16; i < 64; i++) {
      x = w[i - 2];
      y = w[i - 15];
      w[i] = ((x >>> 17) ^ (x << 15) ^ (x >>> 19) ^ (x << 13) ^ (x >>> 10)) +
          ((y >>> 7) ^ (y << 25) ^ (y >>> 18) ^ (y << 14) ^ (y >>> 3)) +
          w[i - 7] +
          w[i - 16];
    }

    a = state[0];
    b = state[1];
    c = state[2];
    d = state[3];
    e = state[4];
    f = state[5];
    g = state[6];
    h = state[7];

    // Eight rounds per pass. Instead of shifting the working variables after
    // every round (h = g, g = f, ..., a = t1 + t2), each round adds t1 to the
    // variable that holds d and writes t1 + t2 into the one that holds h, so
    // the roles rotate by one per round and are back in place after eight.
    // Ch(e, f, g) = g ^ (e & (f ^ g)); Maj(a, b, c) = (a & b) | (c & (a | b)).
    // Σ0 and Σ1 keep their masks although the sums are masked anyway:
    // without them SHA-256 measured ~2% slower on the VM (AOT, x64).
    // `i < 57` (not 64) tells the VM that `i + 7` is in range.
    for (int i = 0; i < 57; i += 8) {
      // round i: (a b c d e f g h)
      t = h +
          (((e >>> 6) ^
                  (e << 26) ^
                  (e >>> 11) ^
                  (e << 21) ^
                  (e >>> 25) ^
                  (e << 7)) &
              _mask32) +
          (g ^ (e & (f ^ g))) +
          _k[i] +
          w[i];
      d = (d + t) & _mask32;
      h = (t +
              (((a >>> 2) ^
                      (a << 30) ^
                      (a >>> 13) ^
                      (a << 19) ^
                      (a >>> 22) ^
                      (a << 10)) &
                  _mask32) +
              ((a & b) | (c & (a | b)))) &
          _mask32;
      // round i + 1: (h a b c d e f g)
      t = g +
          (((d >>> 6) ^
                  (d << 26) ^
                  (d >>> 11) ^
                  (d << 21) ^
                  (d >>> 25) ^
                  (d << 7)) &
              _mask32) +
          (f ^ (d & (e ^ f))) +
          _k[i + 1] +
          w[i + 1];
      c = (c + t) & _mask32;
      g = (t +
              (((h >>> 2) ^
                      (h << 30) ^
                      (h >>> 13) ^
                      (h << 19) ^
                      (h >>> 22) ^
                      (h << 10)) &
                  _mask32) +
              ((h & a) | (b & (h | a)))) &
          _mask32;
      // round i + 2: (g h a b c d e f)
      t = f +
          (((c >>> 6) ^
                  (c << 26) ^
                  (c >>> 11) ^
                  (c << 21) ^
                  (c >>> 25) ^
                  (c << 7)) &
              _mask32) +
          (e ^ (c & (d ^ e))) +
          _k[i + 2] +
          w[i + 2];
      b = (b + t) & _mask32;
      f = (t +
              (((g >>> 2) ^
                      (g << 30) ^
                      (g >>> 13) ^
                      (g << 19) ^
                      (g >>> 22) ^
                      (g << 10)) &
                  _mask32) +
              ((g & h) | (a & (g | h)))) &
          _mask32;
      // round i + 3: (f g h a b c d e)
      t = e +
          (((b >>> 6) ^
                  (b << 26) ^
                  (b >>> 11) ^
                  (b << 21) ^
                  (b >>> 25) ^
                  (b << 7)) &
              _mask32) +
          (d ^ (b & (c ^ d))) +
          _k[i + 3] +
          w[i + 3];
      a = (a + t) & _mask32;
      e = (t +
              (((f >>> 2) ^
                      (f << 30) ^
                      (f >>> 13) ^
                      (f << 19) ^
                      (f >>> 22) ^
                      (f << 10)) &
                  _mask32) +
              ((f & g) | (h & (f | g)))) &
          _mask32;
      // round i + 4: (e f g h a b c d)
      t = d +
          (((a >>> 6) ^
                  (a << 26) ^
                  (a >>> 11) ^
                  (a << 21) ^
                  (a >>> 25) ^
                  (a << 7)) &
              _mask32) +
          (c ^ (a & (b ^ c))) +
          _k[i + 4] +
          w[i + 4];
      h = (h + t) & _mask32;
      d = (t +
              (((e >>> 2) ^
                      (e << 30) ^
                      (e >>> 13) ^
                      (e << 19) ^
                      (e >>> 22) ^
                      (e << 10)) &
                  _mask32) +
              ((e & f) | (g & (e | f)))) &
          _mask32;
      // round i + 5: (d e f g h a b c)
      t = c +
          (((h >>> 6) ^
                  (h << 26) ^
                  (h >>> 11) ^
                  (h << 21) ^
                  (h >>> 25) ^
                  (h << 7)) &
              _mask32) +
          (b ^ (h & (a ^ b))) +
          _k[i + 5] +
          w[i + 5];
      g = (g + t) & _mask32;
      c = (t +
              (((d >>> 2) ^
                      (d << 30) ^
                      (d >>> 13) ^
                      (d << 19) ^
                      (d >>> 22) ^
                      (d << 10)) &
                  _mask32) +
              ((d & e) | (f & (d | e)))) &
          _mask32;
      // round i + 6: (c d e f g h a b)
      t = b +
          (((g >>> 6) ^
                  (g << 26) ^
                  (g >>> 11) ^
                  (g << 21) ^
                  (g >>> 25) ^
                  (g << 7)) &
              _mask32) +
          (a ^ (g & (h ^ a))) +
          _k[i + 6] +
          w[i + 6];
      f = (f + t) & _mask32;
      b = (t +
              (((c >>> 2) ^
                      (c << 30) ^
                      (c >>> 13) ^
                      (c << 19) ^
                      (c >>> 22) ^
                      (c << 10)) &
                  _mask32) +
              ((c & d) | (e & (c | d)))) &
          _mask32;
      // round i + 7: (b c d e f g h a)
      t = a +
          (((f >>> 6) ^
                  (f << 26) ^
                  (f >>> 11) ^
                  (f << 21) ^
                  (f >>> 25) ^
                  (f << 7)) &
              _mask32) +
          (h ^ (f & (g ^ h))) +
          _k[i + 7] +
          w[i + 7];
      e = (e + t) & _mask32;
      a = (t +
              (((b >>> 2) ^
                      (b << 30) ^
                      (b >>> 13) ^
                      (b << 19) ^
                      (b >>> 22) ^
                      (b << 10)) &
                  _mask32) +
              ((b & c) | (d & (b | c)))) &
          _mask32;
    }

    state[0] += a;
    state[1] += b;
    state[2] += c;
    state[3] += d;
    state[4] += e;
    state[5] += f;
    state[6] += g;
    state[7] += h;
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
      _own();
      p = 0;
    }

    // Fill remaining buffer to put the message length at the end
    buffer.fillRange(p, 56, 0);
    pos = 56;

    // Append original message length in bits to message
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
    final bytes = Uint8List(hashLength);
    for (int j = 0, i = 0; j < bytes.length; i++, j += 4) {
      n = state[i];
      bytes[j] = n >>> 24;
      bytes[j + 1] = n >>> 16;
      bytes[j + 2] = n >>> 8;
      bytes[j + 3] = n;
    }
    return bytes;
  }
}
