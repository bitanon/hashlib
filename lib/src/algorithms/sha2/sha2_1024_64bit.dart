// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

// The low byte of each pair of bytes, and the low pair of each four
const int _m8 = 0x00FF00FF00FF00FF;
const int _m16 = 0x0000FFFF0000FFFF;

// Initialize array of round 64-bit constants
const List<int> _k = [
  0x428A2F98D728AE22, 0x7137449123EF65CD, 0xB5C0FBCFEC4D3B2F, //
  0xE9B5DBA58189DBBC, 0x3956C25BF348B538, 0x59F111F1B605D019,
  0x923F82A4AF194F9B, 0xAB1C5ED5DA6D8118, 0xD807AA98A3030242,
  0x12835B0145706FBE, 0x243185BE4EE4B28C, 0x550C7DC3D5FFB4E2,
  0x72BE5D74F27B896F, 0x80DEB1FE3B1696B1, 0x9BDC06A725C71235,
  0xC19BF174CF692694, 0xE49B69C19EF14AD2, 0xEFBE4786384F25E3,
  0x0FC19DC68B8CD5B5, 0x240CA1CC77AC9C65, 0x2DE92C6F592B0275,
  0x4A7484AA6EA6E483, 0x5CB0A9DCBD41FBD4, 0x76F988DA831153B5,
  0x983E5152EE66DFAB, 0xA831C66D2DB43210, 0xB00327C898FB213F,
  0xBF597FC7BEEF0EE4, 0xC6E00BF33DA88FC2, 0xD5A79147930AA725,
  0x06CA6351E003826F, 0x142929670A0E6E70, 0x27B70A8546D22FFC,
  0x2E1B21385C26C926, 0x4D2C6DFC5AC42AED, 0x53380D139D95B3DF,
  0x650A73548BAF63DE, 0x766A0ABB3C77B2A8, 0x81C2C92E47EDAEE6,
  0x92722C851482353B, 0xA2BFE8A14CF10364, 0xA81A664BBC423001,
  0xC24B8B70D0F89791, 0xC76C51A30654BE30, 0xD192E819D6EF5218,
  0xD69906245565A910, 0xF40E35855771202A, 0x106AA07032BBD1B8,
  0x19A4C116B8D2D0C8, 0x1E376C085141AB53, 0x2748774CDF8EEB99,
  0x34B0BCB5E19B48A8, 0x391C0CB3C5C95A63, 0x4ED8AA4AE3418ACB,
  0x5B9CCA4F7763E373, 0x682E6FF3D6B2B8A3, 0x748F82EE5DEFB2FC,
  0x78A5636F43172F60, 0x84C87814A1F0AB72, 0x8CC702081A6439EC,
  0x90BEFFFA23631E28, 0xA4506CEBDE82BDE9, 0xBEF9A3F7B2C67915,
  0xC67178F2E372532B, 0xCA273ECEEA26619C, 0xD186B8C721C0C207,
  0xEADA7DD6CDE0EB1E, 0xF57D4F7FEE6ED178, 0x06F067AA72176FBA,
  0x0A637DC5A2C898A6, 0x113F9804BEF90DAE, 0x1B710B35131C471B,
  0x28DB77F523047D84, 0x32CAAB7B40C72493, 0x3C9EBE0A15C9BEBC,
  0x431D67C49C100D4C, 0x4CC5D4BECB3E42B6, 0x597F299CFC657E2A,
  0x5FCB6FAB3AD6FAEC, 0x6C44198C4A475817,
];

/// Implementation is derived from [RFC6234][rfc6234] which follows the
/// [FIPS 180-4][fips180] standard for SHA and SHA-based HMAC and HKDF.
///
/// It uses 64-bit integer operations internally which is not supported by
/// Web VM, but a lot faster.
///
/// [rfc6234]: https://www.ietf.org/rfc/rfc6234.html
/// [fips180]: https://csrc.nist.gov/publications/detail/fips/180/4/final
class SHA2of1024 extends BlockHashSink implements ChainingStateSink {
  /// The initial hash value.
  final List<int> seed;
  @override
  final Uint32List state;

  /// The 80-word message schedule.
  final Uint64List chunk;

  @override
  final int hashLength;

  /// For internal use only.
  SHA2of1024({
    required this.seed,
    required this.hashLength,
  })  : chunk = Uint64List(80),
        state = Uint32List.fromList(seed),
        super(1024 >>> 3);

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

  // The input never reaches [$update]: a read of `block[j]` there is a call
  // once the compiler cannot prove that every list a program hashes is of
  // one class, and a typed-data view anywhere, or input taken out of a
  // list, is enough. A [ByteData] has one class, so whole blocks are read
  // through one, in place, and the rest is copied to [buffer], which is
  // read as the class its constructor made.
  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    int p = pos, k;
    messageLength += end - start;

    // Top up a partly filled buffer
    if (p > 0) {
      k = p + end - start;
      if (k > 128) k = 128;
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
      if (p < 128) {
        pos = p;
        return;
      }
      _own();
      p = 0;
    }

    // Whole blocks
    final n = (end - start) & ~127;
    if (n > 0) {
      if (chunk is Uint8List) {
        if (n >= 256) {
          // The view costs an allocation, so only from 2 blocks.
          final v = chunk.buffer.asByteData(chunk.offsetInBytes + start, n);
          for (k = 0; k < n; k += 128) {
            _load(v, k);
            _compress();
          }
          start += n;
        } else {
          buffer.setRange(0, 128, chunk, start);
          _own();
          start += 128;
        }
      } else {
        for (k = start + n; start < k;) {
          for (p = 0; p < 128; p++, start++) {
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
    // In range: [buffer] has the 128 bytes and [chunk] the 80 words that
    // the constructor made.
    final b = buffer;
    final w = chunk;
    for (int i = 0, j = 0; i < 16; i++, j += 8) {
      w[i] = (b[j] << 56) |
          (b[j + 1] << 48) |
          (b[j + 2] << 40) |
          (b[j + 3] << 32) |
          (b[j + 4] << 24) |
          (b[j + 5] << 16) |
          (b[j + 6] << 8) |
          b[j + 7];
    }
    _compress();
  }

  /// Reads the 16 big-endian words of the block at [o] of [v].
  ///
  /// Each is read as the host has it and its bytes are swapped in three
  /// steps (bytes, then pairs, then halves), about half the operations of
  /// a big-endian read.
  @pragma('vm:prefer-inline')
  void _load(ByteData v, int o) {
    final w = chunk;
    int x;
    x = v.getUint64(o, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[0] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 8, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[1] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 16, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[2] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 24, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[3] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 32, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[4] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 40, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[5] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 48, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[6] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 56, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[7] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 64, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[8] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 72, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[9] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 80, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[10] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 88, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[11] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 96, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[12] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 104, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[13] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 112, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[14] = (x << 32) | (x >>> 32);
    x = v.getUint64(o + 120, Endian.little);
    x = ((x & _m8) << 8) | ((x >>> 8) & _m8);
    x = ((x & _m16) << 16) | ((x >>> 16) & _m16);
    w[15] = (x << 32) | (x >>> 32);
  }

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // In range: the check leaves [offset] to [offset] + 127 inside [block],
    // and [chunk] has the 80 words that the constructor made.
    if (offset < 0 || offset > block.length - 128) {
      throw RangeError.range(offset, 0, block.length - 128, 'offset');
    }
    final w = chunk;

    // Convert the block to big-endian words. A [Uint8List] (the buffer, and
    // most input) is read through its own type: through [List] every read
    // is an interface call once a program passes more than one list type.
    if (block is Uint8List) {
      for (int i = 0, j = offset; i < 16; i++, j += 8) {
        w[i] = (block[j] << 56) |
            (block[j + 1] << 48) |
            (block[j + 2] << 40) |
            (block[j + 3] << 32) |
            (block[j + 4] << 24) |
            (block[j + 5] << 16) |
            (block[j + 6] << 8) |
            block[j + 7];
      }
    } else {
      for (int i = 0, j = offset; i < 16; i++, j += 8) {
        w[i] = ((block[j] & 0xFF) << 56) |
            ((block[j + 1] & 0xFF) << 48) |
            ((block[j + 2] & 0xFF) << 40) |
            ((block[j + 3] & 0xFF) << 32) |
            ((block[j + 4] & 0xFF) << 24) |
            ((block[j + 5] & 0xFF) << 16) |
            ((block[j + 6] & 0xFF) << 8) |
            (block[j + 7] & 0xFF);
      }
    }
    _compress();
  }

  /// Hashes the block whose 16 words are in [chunk].
  @pragma('vm:unsafe:no-bounds-checks')
  void _compress() {
    // In range: [chunk] has 80 words and [state] the 16 of [seed] (every
    // subclass passes 16), both made in the constructor; [_k] has 80.
    final w = chunk;
    final state = this.state;
    int a, b, c, d, e, f, g, h, t, x, y;

    // Extend the first 16 words into the 80 words (64-bit)
    for (int i = 16; i < 80; i++) {
      x = w[i - 2];
      y = w[i - 15];
      w[i] = (((x >>> 19) | (x << 45)) ^ ((x >>> 61) | (x << 3)) ^ (x >>> 6)) +
          (((y >>> 1) | (y << 63)) ^ ((y >>> 8) | (y << 56)) ^ (y >>> 7)) +
          w[i - 7] +
          w[i - 16];
    }

    a = (state[0] << 32) | state[1];
    b = (state[2] << 32) | state[3];
    c = (state[4] << 32) | state[5];
    d = (state[6] << 32) | state[7];
    e = (state[8] << 32) | state[9];
    f = (state[10] << 32) | state[11];
    g = (state[12] << 32) | state[13];
    h = (state[14] << 32) | state[15];

    // Eight rounds per pass. Instead of shifting the working variables after
    // every round (h = g, g = f, ..., a = t1 + t2), each round adds t1 to the
    // variable that holds d and writes t1 + t2 into the one that holds h, so
    // the roles rotate by one per round and are back in place after eight.
    // Ch(e, f, g) = g ^ (e & (f ^ g)); Maj(a, b, c) = (a & b) | (c & (a | b)).
    // `i < 73` (not 80) tells the VM that `i + 7` is in range.
    for (int i = 0; i < 73; i += 8) {
      // round i: (a b c d e f g h)
      t = h +
          (((e >>> 14) | (e << 50)) ^
              ((e >>> 18) | (e << 46)) ^
              ((e >>> 41) | (e << 23))) +
          (g ^ (e & (f ^ g))) +
          _k[i] +
          w[i];
      d += t;
      h = t +
          (((a >>> 28) | (a << 36)) ^
              ((a >>> 34) | (a << 30)) ^
              ((a >>> 39) | (a << 25))) +
          ((a & b) | (c & (a | b)));
      // round i + 1: (h a b c d e f g)
      t = g +
          (((d >>> 14) | (d << 50)) ^
              ((d >>> 18) | (d << 46)) ^
              ((d >>> 41) | (d << 23))) +
          (f ^ (d & (e ^ f))) +
          _k[i + 1] +
          w[i + 1];
      c += t;
      g = t +
          (((h >>> 28) | (h << 36)) ^
              ((h >>> 34) | (h << 30)) ^
              ((h >>> 39) | (h << 25))) +
          ((h & a) | (b & (h | a)));
      // round i + 2: (g h a b c d e f)
      t = f +
          (((c >>> 14) | (c << 50)) ^
              ((c >>> 18) | (c << 46)) ^
              ((c >>> 41) | (c << 23))) +
          (e ^ (c & (d ^ e))) +
          _k[i + 2] +
          w[i + 2];
      b += t;
      f = t +
          (((g >>> 28) | (g << 36)) ^
              ((g >>> 34) | (g << 30)) ^
              ((g >>> 39) | (g << 25))) +
          ((g & h) | (a & (g | h)));
      // round i + 3: (f g h a b c d e)
      t = e +
          (((b >>> 14) | (b << 50)) ^
              ((b >>> 18) | (b << 46)) ^
              ((b >>> 41) | (b << 23))) +
          (d ^ (b & (c ^ d))) +
          _k[i + 3] +
          w[i + 3];
      a += t;
      e = t +
          (((f >>> 28) | (f << 36)) ^
              ((f >>> 34) | (f << 30)) ^
              ((f >>> 39) | (f << 25))) +
          ((f & g) | (h & (f | g)));
      // round i + 4: (e f g h a b c d)
      t = d +
          (((a >>> 14) | (a << 50)) ^
              ((a >>> 18) | (a << 46)) ^
              ((a >>> 41) | (a << 23))) +
          (c ^ (a & (b ^ c))) +
          _k[i + 4] +
          w[i + 4];
      h += t;
      d = t +
          (((e >>> 28) | (e << 36)) ^
              ((e >>> 34) | (e << 30)) ^
              ((e >>> 39) | (e << 25))) +
          ((e & f) | (g & (e | f)));
      // round i + 5: (d e f g h a b c)
      t = c +
          (((h >>> 14) | (h << 50)) ^
              ((h >>> 18) | (h << 46)) ^
              ((h >>> 41) | (h << 23))) +
          (b ^ (h & (a ^ b))) +
          _k[i + 5] +
          w[i + 5];
      g += t;
      c = t +
          (((d >>> 28) | (d << 36)) ^
              ((d >>> 34) | (d << 30)) ^
              ((d >>> 39) | (d << 25))) +
          ((d & e) | (f & (d | e)));
      // round i + 6: (c d e f g h a b)
      t = b +
          (((g >>> 14) | (g << 50)) ^
              ((g >>> 18) | (g << 46)) ^
              ((g >>> 41) | (g << 23))) +
          (a ^ (g & (h ^ a))) +
          _k[i + 6] +
          w[i + 6];
      f += t;
      b = t +
          (((c >>> 28) | (c << 36)) ^
              ((c >>> 34) | (c << 30)) ^
              ((c >>> 39) | (c << 25))) +
          ((c & d) | (e & (c | d)));
      // round i + 7: (b c d e f g h a)
      t = a +
          (((f >>> 14) | (f << 50)) ^
              ((f >>> 18) | (f << 46)) ^
              ((f >>> 41) | (f << 23))) +
          (h ^ (f & (g ^ h))) +
          _k[i + 7] +
          w[i + 7];
      e += t;
      a = t +
          (((b >>> 28) | (b << 36)) ^
              ((b >>> 34) | (b << 30)) ^
              ((b >>> 39) | (b << 25))) +
          ((b & c) | (d & (b | c)));
    }

    a += (state[0] << 32) | state[1];
    b += (state[2] << 32) | state[3];
    c += (state[4] << 32) | state[5];
    d += (state[6] << 32) | state[7];
    e += (state[8] << 32) | state[9];
    f += (state[10] << 32) | state[11];
    g += (state[12] << 32) | state[13];
    h += (state[14] << 32) | state[15];
    state[0] = a >>> 32;
    state[1] = a;
    state[2] = b >>> 32;
    state[3] = b;
    state[4] = c >>> 32;
    state[5] = c;
    state[6] = d >>> 32;
    state[7] = d;
    state[8] = e >>> 32;
    state[9] = e;
    state[10] = f >>> 32;
    state[11] = f;
    state[12] = g >>> 32;
    state[13] = g;
    state[14] = h >>> 32;
    state[15] = h;
  }

  @override
  Uint8List $finalize() {
    final buffer = this.buffer;
    int n = messageLength << 3;
    int p = pos;

    // Adding the signature byte
    buffer[p++] = 0x80;

    // If no more space left in buffer for the message length
    if (p > 112) {
      buffer.fillRange(p, 128, 0);
      _own();
      p = 0;
    }

    // Fill remaining buffer to put the message length at the end
    buffer.fillRange(p, 120, 0);
    pos = 120;

    // Append original message length in bits to message
    buffer[120] = n >>> 56;
    buffer[121] = n >>> 48;
    buffer[122] = n >>> 40;
    buffer[123] = n >>> 32;
    buffer[124] = n >>> 24;
    buffer[125] = n >>> 16;
    buffer[126] = n >>> 8;
    buffer[127] = n;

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
