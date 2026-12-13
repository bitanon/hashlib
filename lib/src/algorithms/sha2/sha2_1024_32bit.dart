// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/core/uint64.dart';

// Initialize array of round 64-bit constants
const List<int> _k = [
  0x428A2F98, 0xD728AE22, 0x71374491, 0x23EF65CD, 0xB5C0FBCF, 0xEC4D3B2F, //
  0xE9B5DBA5, 0x8189DBBC, 0x3956C25B, 0xF348B538, 0x59F111F1, 0xB605D019,
  0x923F82A4, 0xAF194F9B, 0xAB1C5ED5, 0xDA6D8118, 0xD807AA98, 0xA3030242,
  0x12835B01, 0x45706FBE, 0x243185BE, 0x4EE4B28C, 0x550C7DC3, 0xD5FFB4E2,
  0x72BE5D74, 0xF27B896F, 0x80DEB1FE, 0x3B1696B1, 0x9BDC06A7, 0x25C71235,
  0xC19BF174, 0xCF692694, 0xE49B69C1, 0x9EF14AD2, 0xEFBE4786, 0x384F25E3,
  0x0FC19DC6, 0x8B8CD5B5, 0x240CA1CC, 0x77AC9C65, 0x2DE92C6F, 0x592B0275,
  0x4A7484AA, 0x6EA6E483, 0x5CB0A9DC, 0xBD41FBD4, 0x76F988DA, 0x831153B5,
  0x983E5152, 0xEE66DFAB, 0xA831C66D, 0x2DB43210, 0xB00327C8, 0x98FB213F,
  0xBF597FC7, 0xBEEF0EE4, 0xC6E00BF3, 0x3DA88FC2, 0xD5A79147, 0x930AA725,
  0x06CA6351, 0xE003826F, 0x14292967, 0x0A0E6E70, 0x27B70A85, 0x46D22FFC,
  0x2E1B2138, 0x5C26C926, 0x4D2C6DFC, 0x5AC42AED, 0x53380D13, 0x9D95B3DF,
  0x650A7354, 0x8BAF63DE, 0x766A0ABB, 0x3C77B2A8, 0x81C2C92E, 0x47EDAEE6,
  0x92722C85, 0x1482353B, 0xA2BFE8A1, 0x4CF10364, 0xA81A664B, 0xBC423001,
  0xC24B8B70, 0xD0F89791, 0xC76C51A3, 0x0654BE30, 0xD192E819, 0xD6EF5218,
  0xD6990624, 0x5565A910, 0xF40E3585, 0x5771202A, 0x106AA070, 0x32BBD1B8,
  0x19A4C116, 0xB8D2D0C8, 0x1E376C08, 0x5141AB53, 0x2748774C, 0xDF8EEB99,
  0x34B0BCB5, 0xE19B48A8, 0x391C0CB3, 0xC5C95A63, 0x4ED8AA4A, 0xE3418ACB,
  0x5B9CCA4F, 0x7763E373, 0x682E6FF3, 0xD6B2B8A3, 0x748F82EE, 0x5DEFB2FC,
  0x78A5636F, 0x43172F60, 0x84C87814, 0xA1F0AB72, 0x8CC70208, 0x1A6439EC,
  0x90BEFFFA, 0x23631E28, 0xA4506CEB, 0xDE82BDE9, 0xBEF9A3F7, 0xB2C67915,
  0xC67178F2, 0xE372532B, 0xCA273ECE, 0xEA26619C, 0xD186B8C7, 0x21C0C207,
  0xEADA7DD6, 0xCDE0EB1E, 0xF57D4F7F, 0xEE6ED178, 0x06F067AA, 0x72176FBA,
  0x0A637DC5, 0xA2C898A6, 0x113F9804, 0xBEF90DAE, 0x1B710B35, 0x131C471B,
  0x28DB77F5, 0x23047D84, 0x32CAAB7B, 0x40C72493, 0x3C9EBE0A, 0x15C9BEBC,
  0x431D67C4, 0x9C100D4C, 0x4CC5D4BE, 0xCB3E42B6, 0x597F299C, 0xFC657E2A,
  0x5FCB6FAB, 0x3AD6FAEC, 0x6C44198C, 0x4A475817,
];

/// Implementation is derived from [RFC6234][rfc6234] which follows the
/// [FIPS 180-4][fips180] standard for SHA and SHA-based HMAC and HKDF.
///
/// It uses 32-bit integers to accommodate 64-bit integer operations, designed
/// specially to be supported by Web VM. It is albeit slower than the native
/// implementation. Every 64-bit word is held in a [Uint64] register.
///
/// [rfc6234]: https://www.ietf.org/rfc/rfc6234.html
/// [fips180]: https://csrc.nist.gov/publications/detail/fips/180/4/final
class SHA2of1024 extends BlockHashSink implements ChainingStateSink {
  /// The initial hash value.
  final List<int> seed;
  @override
  final Uint32List state;

  @override
  final int hashLength;

  final List<Uint64> _w = List<Uint64>.generate(80, (_) => Uint64());
  final List<Uint64> _k64 = List<Uint64>.generate(
    80,
    (i) => Uint64(_k[i << 1], _k[(i << 1) + 1]),
    growable: false,
  );
  final Uint64 _a = Uint64();
  final Uint64 _b = Uint64();
  final Uint64 _c = Uint64();
  final Uint64 _d = Uint64();
  final Uint64 _e = Uint64();
  final Uint64 _f = Uint64();
  final Uint64 _g = Uint64();
  final Uint64 _h = Uint64();
  final Uint64 _t1 = Uint64();
  final Uint64 _t2 = Uint64();
  final Uint64 _x = Uint64();

  /// For internal use only.
  SHA2of1024({
    required this.seed,
    required this.hashLength,
  })  : state = Uint32List.fromList(seed),
        super(1024 >>> 3);

  @override
  void reset() {
    state.setAll(0, seed);
    super.reset();
  }

  @override
  void dispose() {
    wipe(state);
    for (final x in _w) {
      x.set(0, 0);
    }
    _a.set(0, 0);
    _b.set(0, 0);
    _c.set(0, 0);
    _d.set(0, 0);
    _e.set(0, 0);
    _f.set(0, 0);
    _g.set(0, 0);
    _h.set(0, 0);
    _t1.set(0, 0);
    _t2.set(0, 0);
    _x.set(0, 0);
    super.dispose();
  }

  /// `out = rotr(v, n1) ^ rotr(v, n2) ^ rotr(v, n3)`
  @pragma('vm:prefer-inline')
  void _bsig(Uint64 v, int n1, int n2, int n3, Uint64 out) {
    out
      ..copy(v)
      ..rotr(n1);
    _x
      ..copy(v)
      ..rotr(n2);
    out.xor(_x);
    _x
      ..copy(v)
      ..rotr(n3);
    out.xor(_x);
  }

  /// `out = rotr(v, n1) ^ rotr(v, n2) ^ (v >>> n3)`
  @pragma('vm:prefer-inline')
  void _ssig(Uint64 v, int n1, int n2, int n3, Uint64 out) {
    out
      ..copy(v)
      ..rotr(n1);
    _x
      ..copy(v)
      ..rotr(n2);
    out.xor(_x);
    _x
      ..copy(v)
      ..shr(n3);
    out.xor(_x);
  }

  /// `state[i..i+1] += v`
  @pragma('vm:prefer-inline')
  void _addToState(int i, Uint64 v) {
    _x
      ..set(state[i], state[i + 1])
      ..add(v);
    state[i] = _x.hi;
    state[i + 1] = _x.lo;
  }

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    // the same check as the VM copy, which reads [block] without bounds
    // checks
    if (offset < 0 || offset > block.length - 128) {
      throw RangeError.range(offset, 0, block.length - 128, 'offset');
    }
    int i, j;
    Uint64 w;
    final a = _a, b = _b, c = _c, d = _d;
    final e = _e, f = _f, g = _g, h = _h;
    final t1 = _t1, t2 = _t2;

    // Convert the block to the first 16 words (big-endian)
    j = offset;
    for (i = 0; i < 16; i++, j += 8) {
      _w[i].set(
        ((block[j] & 0xFF) << 24) |
            ((block[j + 1] & 0xFF) << 16) |
            ((block[j + 2] & 0xFF) << 8) |
            (block[j + 3] & 0xFF),
        ((block[j + 4] & 0xFF) << 24) |
            ((block[j + 5] & 0xFF) << 16) |
            ((block[j + 6] & 0xFF) << 8) |
            (block[j + 7] & 0xFF),
      );
    }

    // Extend the first 16 words into the remaining 64 words
    for (i = 16; i < 80; i++) {
      // w[i] = ssig1(w[i - 2]) + w[i - 7] + ssig0(w[i - 15]) + w[i - 16]
      w = _w[i];
      _ssig(_w[i - 2], 19, 61, 6, w);
      w.add(_w[i - 7]);
      _ssig(_w[i - 15], 1, 8, 7, t1);
      w
        ..add(t1)
        ..add(_w[i - 16]);
    }

    a.set(state[0], state[1]);
    b.set(state[2], state[3]);
    c.set(state[4], state[5]);
    d.set(state[6], state[7]);
    e.set(state[8], state[9]);
    f.set(state[10], state[11]);
    g.set(state[12], state[13]);
    h.set(state[14], state[15]);

    for (i = 0; i < 80; i++) {
      // t1 = h + bsig1(e) + ch(e, f, g) + k[i] + w[i]
      _bsig(e, 14, 18, 41, t1);
      t1
        ..add(h)
        ..addParts(
          (e.hi & (f.hi ^ g.hi)) ^ g.hi,
          (e.lo & (f.lo ^ g.lo)) ^ g.lo,
        )
        ..add(_k64[i])
        ..add(_w[i]);

      // t2 = bsig0(a) + maj(a, b, c)
      _bsig(a, 28, 34, 39, t2);
      t2.addParts(
        (a.hi & (b.hi | c.hi)) | (b.hi & c.hi),
        (a.lo & (b.lo | c.lo)) | (b.lo & c.lo),
      );

      h.copy(g);
      g.copy(f);
      f.copy(e);
      e
        ..copy(d)
        ..add(t1);
      d.copy(c);
      c.copy(b);
      b.copy(a);
      a
        ..copy(t1)
        ..add(t2);
    }

    _addToState(0, a);
    _addToState(2, b);
    _addToState(4, c);
    _addToState(6, d);
    _addToState(8, e);
    _addToState(10, f);
    _addToState(12, g);
    _addToState(14, h);
  }

  @override
  Uint8List $finalize() {
    // Adding the signature byte
    buffer[pos++] = 0x80;

    // If no more space left in buffer for the message length
    if (pos > 112) {
      for (; pos < 128; pos++) {
        buffer[pos] = 0;
      }
      $update(buffer);
      pos = 0;
    }

    // Fill remaining buffer to put the message length at the end
    for (; pos < 120; pos++) {
      buffer[pos] = 0;
    }

    // Append original message length in bits to message
    int hi = messageLength ~/ 0x20000000;
    int lo = (messageLength & 0x1FFFFFFF) << 3;
    buffer[120] = hi >>> 24;
    buffer[121] = hi >>> 16;
    buffer[122] = hi >>> 8;
    buffer[123] = hi;
    buffer[124] = lo >>> 24;
    buffer[125] = lo >>> 16;
    buffer[126] = lo >>> 8;
    buffer[127] = lo;

    // Update with the final block
    $update(buffer);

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
