// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

const int _mask16 = 0xFFFF;
const int _mask32 = 0xFFFFFFFF;
const int _pow32 = 0x100000000;

/// `true` when compiled with dart2js, where an `int` is an IEEE-754 double.
const bool _isJS = identical(1, 1.0);

/// `(a * b) mod 2^32` of the unsigned 32-bit [a] and [b].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
int _mulLow32(int a, int b) {
  int a0 = a & _mask16, b0 = b & _mask16;
  int m1 = a0 * (b >>> 16) + (a >>> 16) * b0;
  return ((m1 & _mask16) * 0x10000 + a0 * b0) & _mask32;
}

/// A mutable unsigned 64-bit integer stored as two unsigned 32-bit halves.
///
/// Used by the `_32bit` implementations of 64-bit algorithms on platforms
/// without 64-bit integers (the web). Every operation wraps modulo `2^64`,
/// matching the `int` arithmetic of the `_64bit` implementations, and keeps
/// [hi] and [lo] within `[0, 2^32)`. All intermediate values stay below
/// `2^53`, so results are exact on the web.
///
/// Instances are mutable registers: allocate them once (e.g. as fields) and
/// reuse them in hot loops instead of creating new ones.
final class Uint64 {
  /// The high 32 bits.
  int hi;

  /// The low 32 bits.
  int lo;

  /// Creates a new value from its high and low 32-bit halves.
  Uint64([this.hi = 0, this.lo = 0]);

  /// Creates a new value from a Dart [int] (two's complement).
  Uint64.of(int value)
      : hi = 0,
        lo = 0 {
    setInt(value);
  }

  /// Sets both halves.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void set(int h, int l) {
    hi = h;
    lo = l;
  }

  /// Copies the value of [other].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void copy(Uint64 other) {
    hi = other.hi;
    lo = other.lo;
  }

  /// Sets the value from a Dart [int], interpreted as two's complement.
  ///
  /// On the web an `int` is exact only up to `2^53` in magnitude, so larger
  /// values cannot be represented there in the first place.
  void setInt(int value) {
    lo = value & _mask32;
    hi = _isJS ? highWordOfDouble(value) : (value >> 32) & _mask32;
  }

  /// The high 32 bits of [value] in two's complement, computed without
  /// 64-bit shifts. This is how [setInt] splits a value on dart2js, where
  /// an `int` is a double; it is exact for `|value| <= 2^53`.
  static int highWordOfDouble(int value) => (value / _pow32).floor() & _mask32;

  /// Reads a little-endian value from [data] at byte [offset].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void read(ByteData data, int offset) {
    lo = data.getUint32(offset, Endian.little);
    hi = data.getUint32(offset + 4, Endian.little);
  }

  /// `this += other`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void add(Uint64 other) => addParts(other.hi, other.lo);

  /// `this += (h << 32) | l`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void addParts(int h, int l) {
    int s = lo + l;
    lo = s & _mask32;
    hi = (hi + h + (s >= _pow32 ? 1 : 0)) & _mask32;
  }

  /// `this -= other`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void sub(Uint64 other) => subParts(other.hi, other.lo);

  /// `this -= (h << 32) | l`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void subParts(int h, int l) {
    int d = lo - l;
    hi = (hi - h - (d < 0 ? 1 : 0)) & _mask32;
    lo = d & _mask32;
  }

  /// `this = ~this`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void not() {
    hi = ~hi & _mask32;
    lo = ~lo & _mask32;
  }

  /// `this = -this`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void negate() {
    not();
    addParts(0, 1);
  }

  /// `this ^= other`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void xor(Uint64 other) {
    hi ^= other.hi;
    lo ^= other.lo;
  }

  /// `this ^= (h << 32) | l`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void xorParts(int h, int l) {
    hi ^= h;
    lo ^= l;
  }

  /// `this *= (h << 32) | l` (mod `2^64`)
  ///
  /// The product of the low halves is built from 16-bit limbs, as in
  /// [mul32].
  void mulParts(int h, int l) {
    int al = lo, ah = hi;
    int a0 = al & _mask16, a1 = al >>> 16;
    int b0 = l & _mask16, b1 = l >>> 16;
    int m1 = a0 * b1 + a1 * b0;
    int low = a0 * b0 + (m1 & _mask16) * 0x10000;
    int high = (a1 * b1 + m1 ~/ 0x10000 + low ~/ _pow32) & _mask32;
    lo = low & _mask32;
    hi = (high + _mulLow32(ah, l) + _mulLow32(al, h)) & _mask32;
  }

  /// `this = rotr(this, n)` for `0 < n < 64`
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void rotr(int n) => rotl(64 - n);

  /// `this = rotl(this, n)` for `0 < n < 64`
  void rotl(int n) {
    int h = hi, l = lo, t;
    if (n >= 32) {
      t = h;
      h = l;
      l = t;
      n -= 32;
    }
    if (n == 0) {
      hi = h;
      lo = l;
    } else {
      hi = ((h << n) | (l >>> (32 - n))) & _mask32;
      lo = ((l << n) | (h >>> (32 - n))) & _mask32;
    }
  }

  /// `this <<= n` for `0 < n < 64`
  void shl(int n) {
    if (n >= 32) {
      hi = (lo << (n - 32)) & _mask32;
      lo = 0;
    } else {
      hi = ((hi << n) | (lo >>> (32 - n))) & _mask32;
      lo = (lo << n) & _mask32;
    }
  }

  /// `this >>>= n` for `0 < n < 64`
  void shr(int n) {
    if (n >= 32) {
      lo = hi >>> (n - 32);
      hi = 0;
    } else {
      lo = ((lo >>> n) | (hi << (32 - n))) & _mask32;
      hi = hi >>> n;
    }
  }

  /// `this ^= this >>> n` for `0 < n < 64`
  void xorShr(int n) {
    if (n >= 32) {
      lo ^= hi >>> (n - 32);
    } else {
      lo ^= ((lo >>> n) | (hi << (32 - n))) & _mask32;
      hi ^= hi >>> n;
    }
  }

  /// Reverses the byte order.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void swap() {
    int t = hi;
    hi = swap32(lo);
    lo = swap32(t);
  }

  /// Writes the value in big-endian order into [out] at [offset].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  void writeBE(Uint8List out, int offset) {
    out[offset] = hi >>> 24;
    out[offset + 1] = hi >>> 16;
    out[offset + 2] = hi >>> 8;
    out[offset + 3] = hi;
    out[offset + 4] = lo >>> 24;
    out[offset + 5] = lo >>> 16;
    out[offset + 6] = lo >>> 8;
    out[offset + 7] = lo;
  }

  /// Full 64x64 -> 128 bit product: `outLow`/`outHigh` receive the low and
  /// high 64 bits of `a * b`. The outputs may alias the inputs.
  static void mul128(Uint64 a, Uint64 b, Uint64 outLow, Uint64 outHigh) {
    int w0, w1, w2, w3, x, y, m, p;
    // Each 32x32-bit product is built from 16-bit limbs, as in [mul32].
    final a0 = a.lo & _mask16, a1 = a.lo >>> 16;
    final a2 = a.hi & _mask16, a3 = a.hi >>> 16;
    final b0 = b.lo & _mask16, b1 = b.lo >>> 16;
    final b2 = b.hi & _mask16, b3 = b.hi >>> 16;
    // a.lo * b.lo
    m = a0 * b1 + a1 * b0;
    p = a0 * b0 + (m & _mask16) * 0x10000;
    w0 = p & _mask32;
    w1 = (a1 * b1 + m ~/ 0x10000 + p ~/ _pow32) & _mask32;
    // a.lo * b.hi
    m = a0 * b3 + a1 * b2;
    p = a0 * b2 + (m & _mask16) * 0x10000;
    x = p & _mask32;
    w2 = (a1 * b3 + m ~/ 0x10000 + p ~/ _pow32) & _mask32;
    w1 += x;
    // a.hi * b.lo
    m = a2 * b1 + a3 * b0;
    p = a2 * b0 + (m & _mask16) * 0x10000;
    x = p & _mask32;
    w2 += (a3 * b1 + m ~/ 0x10000 + p ~/ _pow32) & _mask32;
    w1 += x;
    // a.hi * b.hi
    m = a2 * b3 + a3 * b2;
    p = a2 * b2 + (m & _mask16) * 0x10000;
    x = p & _mask32;
    w3 = (a3 * b3 + m ~/ 0x10000 + p ~/ _pow32) & _mask32;
    // w1 < 3 * 2^32 and w2 < 2^34: both remain exact on the web.
    y = w1 ~/ _pow32;
    w2 += x + y;
    w3 = (w3 + w2 ~/ _pow32) & _mask32;
    outLow.set(w1 & _mask32, w0);
    outHigh.set(w3, w2 & _mask32);
  }

  /// `out = low64(a * b) ^ high64(a * b)`. The output may alias the inputs.
  static void mul128fold64(Uint64 a, Uint64 b, Uint64 out, Uint64 tmp) {
    mul128(a, b, out, tmp);
    out.xor(tmp);
  }

  /// Full 32x32 -> 64 bit product of the unsigned 32-bit [a] and [b] into
  /// [out].
  ///
  /// The product is built from 16-bit limbs so that every intermediate value
  /// stays below `2^53`, which keeps it exact on the web.
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  static void mul32(int a, int b, Uint64 out) {
    int a0 = a & _mask16, a1 = a >>> 16;
    int b0 = b & _mask16, b1 = b >>> 16;
    int m1 = a0 * b1 + a1 * b0;
    int low = a0 * b0 + (m1 & _mask16) * 0x10000;
    out.lo = low & _mask32;
    out.hi = (a1 * b1 + m1 ~/ 0x10000 + low ~/ _pow32) & _mask32;
  }

  /// Reverses the byte order of the unsigned 32-bit [x].
  @pragma('vm:prefer-inline')
  @pragma('dart2js:prefer-inline')
  static int swap32(int x) =>
      ((x << 24) & 0xff000000) |
      ((x << 8) & 0x00ff0000) |
      ((x >>> 8) & 0x0000ff00) |
      ((x >>> 24) & 0x000000ff);
}
