// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/core/mac_base.dart';

// true only on dart2js, where a byte loop copies faster than setRange
const bool _isJS = identical(1, 1.0);

/*
              | BLAKE2s          |
--------------+------------------+
 Bits in word | w = 32           |
 Rounds in F  | r = 10           |
 Block bytes  | bb = 64          |
 Hash bytes   | 1 <= nn <= 32    |
 Key bytes    | 0 <= kk <= 32    |
 Input bytes  | 0 <= ll < 2**64  |
--------------+------------------+
 G Rotation   | (R1, R2, R3, R4) |
  constants = | (16, 12,  8,  7) |
--------------+------------------+
*/

const int _mask32 = 0xFFFFFFFF;

const int _r1 = 16;
const int _r2 = 12;
const int _r3 = 8;
const int _r4 = 7;

// Same as SHA-256
const _seed = [
  0x6A09E667, // a
  0xBB67AE85, // b
  0x3C6EF372, // c
  0xA54FF53A, // d
  0x510E527F, // e
  0x9B05688C, // f
  0x1F83D9AB, // g
  0x5BE0CD19, // h
];

const _sigma = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15], // round 0
  [14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3], // round 1
  [11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4], // round 2
  [7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8], // round 3
  [9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13], // round 4
  [2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9], // round 5
  [12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11], // round 6
  [13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10], // round 7
  [6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5], // round 8
  [10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0], // round 9
];

/// Implementation is derived from [RFC-7693][rfc] document for
/// "The BLAKE2 Cryptographic Hash and Message Authentication Code (MAC)".
///
/// For reference, the official [blake2][blake2] implementation was followed.
///
/// Note that blake2s uses only 32-bit operations.
///
/// [rfc]: https://www.ietf.org/rfc/rfc7693.html
/// [blake2]: https://github.com/BLAKE2/BLAKE2/blob/master/ref/blake2b-ref.c
///
/// {@category Hash functions}
final class Blake2sHash extends BlockHashSink implements MACSinkBase {
  /// The optional secret key used for keyed hashing (MAC): the sink's own
  /// copy, which [dispose] zeroes.
  final List<int>? key;
  late int _s0, _s1, _s2, _s3, _s4, _s5, _s6, _s7;

  /// The internal hash state vector.
  final Uint32List state = Uint32List(_seed.length);

  @override
  final int hashLength;

  @override
  final int derivedKeyLength;

  /// For internal use only.
  Blake2sHash(
    int digestSize, {
    List<int>? key,
    List<int>? salt,
    List<int>? aad,
  })  : key = key == null ? null : Uint8List.fromList(key),
        hashLength = digestSize,
        derivedKeyLength = digestSize,
        super(64) {
    if (digestSize < 1 || digestSize > 32) {
      throw ArgumentError('The digest size must be between 1 and 32');
    }

    // Parameter block from the seed
    _s0 = _seed[0] ^ 0x01010000 ^ hashLength;
    _s1 = _seed[1];
    _s2 = _seed[2];
    _s3 = _seed[3];
    _s4 = _seed[4];
    _s5 = _seed[5];
    _s6 = _seed[6];
    _s7 = _seed[7];

    // Add key length to parameter
    if (key != null && key.isNotEmpty) {
      if (key.length > 32) {
        wipe(this.key as Uint8List); // our copy, never the caller's
        throw ArgumentError('The key should not be greater than 32 bytes');
      }
      _s0 ^= key.length << 8;
    }

    if (salt != null && salt.isNotEmpty) {
      if (salt.length != 8) {
        throw ArgumentError('The valid length of salt is 8 bytes');
      }
      for (int i = 0, p = 0; i < 4; i++, p += 8) {
        _s4 ^= (salt[i] & 0xFF) << p;
      }
      for (int i = 4, p = 0; i < 8; i++, p += 8) {
        _s5 ^= (salt[i] & 0xFF) << p;
      }
    }

    if (aad != null && aad.isNotEmpty) {
      if (aad.length != 8) {
        throw ArgumentError('The valid length of personalization is 8 bytes');
      }
      for (int i = 0, p = 0; i < 4; i++, p += 8) {
        _s6 ^= (aad[i] & 0xFF) << p;
      }
      for (int i = 4, p = 0; i < 8; i++, p += 8) {
        _s7 ^= (aad[i] & 0xFF) << p;
      }
    }

    reset();
  }

  @override
  void reset() {
    super.reset();
    state[0] = _s0;
    state[1] = _s1;
    state[2] = _s2;
    state[3] = _s3;
    state[4] = _s4;
    state[5] = _s5;
    state[6] = _s6;
    state[7] = _s7;
    // If the key is present, the first block is the key padded with zeroes.
    // An empty key (kk = 0) adds no block, as in RFC 7693.
    if (key != null && key!.isNotEmpty) {
      int i;
      for (i = 0; i < key!.length; ++i) {
        buffer[i] = key![i];
      }
      for (; i < blockLength; ++i) {
        buffer[i] = 0;
      }
      messageLength = pos = blockLength;
    }
  }

  @override
  void dispose() {
    wipe(state);
    final key = this.key;
    if (key is Uint8List) wipe(key);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    int p = pos, n = messageLength, k;
    while (start < end) {
      // A full block is compressed only once more input follows it: the last
      // block must be compressed by [$finalize] with the final-block flag.
      if (p == 64) {
        messageLength = n; // [$update] reads the length up to this block
        $update();
        p = 0;
      }
      k = p + end - start;
      if (k > 64) k = 64;
      n += k - p;
      if (!_isJS && chunk is Uint8List) {
        // a memmove between typed lists (on dart2js the loop is faster)
        buffer.setRange(p, k, chunk, start);
        start += k - p;
        p = k;
      } else {
        for (; p < k; p++, start++) {
          buffer[p] = chunk[start];
        }
      }
    }
    pos = p;
    messageLength = n;
  }

  /// Rotates x right by n bits.
  @pragma('vm:prefer-inline')
  static int _rotr(int x, int n) => ((x & _mask32) >>> n) | ((x << (32 - n)));

  // static void _G(Uint32List v, int a, int b, int c, int d, int x, int y) {
  //   v[a] = (v[a] + v[b] + x);
  //   v[d] = _rotr(v[d] ^ v[a], _r1);
  //   v[c] = (v[c] + v[d]);
  //   v[b] = _rotr(v[b] ^ v[c], _r2);
  //   v[a] = (v[a] + v[b] + y);
  //   v[d] = _rotr(v[d] ^ v[a], _r3);
  //   v[c] = (v[c] + v[d]);
  //   v[b] = _rotr(v[b] ^ v[c], _r4);
  // }

  @override
  @pragma('vm:unsafe:no-bounds-checks')
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    // In range: [sbuffer] views the 64-byte [buffer] as 16 words, and every
    // index into it comes from a row of [_sigma]: 10 rows of 16 entries,
    // each below 16; [state] and [_seed] have 8.
    var m = sbuffer;
    int w0, w1, w2, w3, w4, w5, w6, w7;
    int w8, w9, w10, w11, w12, w13, w14, w15;

    // first half from state
    w0 = state[0];
    w1 = state[1];
    w2 = state[2];
    w3 = state[3];
    w4 = state[4];
    w5 = state[5];
    w6 = state[6];
    w7 = state[7];

    // second half from IV
    w8 = _seed[0];
    w9 = _seed[1];
    w10 = _seed[2];
    w11 = _seed[3];
    w12 = _seed[4] ^ (messageLength & _mask32);
    w13 = _seed[5] ^ (messageLength ~/ 0x100000000);
    w14 = _seed[6];
    w15 = _seed[7];

    if (last) {
      w14 ^= _mask32; // invert bits
    }

    // Cryptographic mixing
    for (int i = 0; i < 10; i++) {
      var s = _sigma[i];

      // _G(v, 0, 4, 8, 12, m[s[0]], m[s[1]]);
      w0 += w4 + m[s[0]];
      w12 = _rotr(w12 ^ w0, _r1);
      w8 += w12;
      w4 = _rotr(w4 ^ w8, _r2);
      w0 += w4 + m[s[1]];
      w12 = _rotr(w12 ^ w0, _r3);
      w8 += w12;
      w4 = _rotr(w4 ^ w8, _r4);

      // _G(v, 1, 5, 9, 13, m[s[2]], m[s[3]]);
      w1 += w5 + m[s[2]];
      w13 = _rotr(w13 ^ w1, _r1);
      w9 += w13;
      w5 = _rotr(w5 ^ w9, _r2);
      w1 += w5 + m[s[3]];
      w13 = _rotr(w13 ^ w1, _r3);
      w9 += w13;
      w5 = _rotr(w5 ^ w9, _r4);

      // _G(v, 2, 6, 10, 14, m[s[4]], m[s[5]]);
      w2 += w6 + m[s[4]];
      w14 = _rotr(w14 ^ w2, _r1);
      w10 += w14;
      w6 = _rotr(w6 ^ w10, _r2);
      w2 += w6 + m[s[5]];
      w14 = _rotr(w14 ^ w2, _r3);
      w10 += w14;
      w6 = _rotr(w6 ^ w10, _r4);

      // _G(v, 3, 7, 11, 15, m[s[6]], m[s[7]]);
      w3 += w7 + m[s[6]];
      w15 = _rotr(w15 ^ w3, _r1);
      w11 += w15;
      w7 = _rotr(w7 ^ w11, _r2);
      w3 += w7 + m[s[7]];
      w15 = _rotr(w15 ^ w3, _r3);
      w11 += w15;
      w7 = _rotr(w7 ^ w11, _r4);

      // _G(v, 0, 5, 10, 15, m[s[8]], m[s[9]]);
      w0 += w5 + m[s[8]];
      w15 = _rotr(w15 ^ w0, _r1);
      w10 += w15;
      w5 = _rotr(w5 ^ w10, _r2);
      w0 += w5 + m[s[9]];
      w15 = _rotr(w15 ^ w0, _r3);
      w10 += w15;
      w5 = _rotr(w5 ^ w10, _r4);

      // _G(v, 1, 6, 11, 12, m[s[10]], m[s[11]]);
      w1 += w6 + m[s[10]];
      w12 = _rotr(w12 ^ w1, _r1);
      w11 += w12;
      w6 = _rotr(w6 ^ w11, _r2);
      w1 += w6 + m[s[11]];
      w12 = _rotr(w12 ^ w1, _r3);
      w11 += w12;
      w6 = _rotr(w6 ^ w11, _r4);

      // _G(v, 2, 7, 8, 13, m[s[12]], m[s[13]]);
      w2 += w7 + m[s[12]];
      w13 = _rotr(w13 ^ w2, _r1);
      w8 += w13;
      w7 = _rotr(w7 ^ w8, _r2);
      w2 += w7 + m[s[13]];
      w13 = _rotr(w13 ^ w2, _r3);
      w8 += w13;
      w7 = _rotr(w7 ^ w8, _r4);

      // _G(v, 3, 4, 9, 14, m[s[14]], m[s[15]]);
      w3 += w4 + m[s[14]];
      w14 = _rotr(w14 ^ w3, _r1);
      w9 += w14;
      w4 = _rotr(w4 ^ w9, _r2);
      w3 += w4 + m[s[15]];
      w14 = _rotr(w14 ^ w3, _r3);
      w9 += w14;
      w4 = _rotr(w4 ^ w9, _r4);
    }

    // XOR the two halves for new state
    state[0] ^= w0 ^ w8;
    state[1] ^= w1 ^ w9;
    state[2] ^= w2 ^ w10;
    state[3] ^= w3 ^ w11;
    state[4] ^= w4 ^ w12;
    state[5] ^= w5 ^ w13;
    state[6] ^= w6 ^ w14;
    state[7] ^= w7 ^ w15;
  }

  @override
  Uint8List $finalize() {
    // Fill remaining buffer to put the message length at the end
    for (; pos < blockLength; pos++) {
      buffer[pos] = 0;
    }

    // Update with the final block
    $update(buffer, 0, true);

    // Convert the state to 8-bit byte array
    return Uint8List.view(state.buffer).sublist(0, hashLength);
  }
}
