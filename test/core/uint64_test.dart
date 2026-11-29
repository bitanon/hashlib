// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/core/uint64.dart';
import 'package:test/test.dart';

// Uint64 emulates 64-bit arithmetic with two 32-bit halves for the web. On the
// VM, every operation is checked against native 64-bit `int` arithmetic, and
// the 128-bit products against `BigInt`.

const int _mask32 = 0xFFFFFFFF;
final BigInt _mask64 = (BigInt.one << 64) - BigInt.one;

Uint64 _of(int x) => Uint64.of(x);
int _val(Uint64 v) => (v.hi << 32) | v.lo;
BigInt _big(int x) => BigInt.from(x).toUnsigned(64);

void main() {
  final random = Random(42);
  int next64() => (random.nextInt(1 << 32) << 32) | random.nextInt(1 << 32);
  final values = <int>[
    0, 1, -1, 0x7FFFFFFFFFFFFFFF, -0x8000000000000000, //
    0xFFFFFFFF, 0x100000000, 0x80000000, 0x9E3779B185EBCA87,
    for (int i = 0; i < 200; i++) next64(),
  ];

  group('Uint64', () {
    test('constructors, set and copy', () {
      expect(_val(Uint64()), 0);
      expect(_val(Uint64(0x12345678, 0x9ABCDEF0)), 0x123456789ABCDEF0);
      final v = Uint64()..set(0xDEADBEEF, 0xCAFEBABE);
      expect(_val(v), 0xDEADBEEFCAFEBABE);
      final w = Uint64()..copy(v);
      expect(_val(w), _val(v));
    });

    test('setInt splits two\'s complement values', () {
      for (final x in values) {
        final v = _of(x);
        expect(v.hi, (x >> 32) & _mask32, reason: '$x');
        expect(v.lo, x & _mask32, reason: '$x');
        expect(_val(v), x, reason: '$x');
      }
    });

    test('highWordOfDouble matches a 64-bit shift within 2^53', () {
      const limit = 1 << 53;
      final samples = <int>[
        0,
        1,
        -1,
        limit,
        -limit,
        limit - 1,
        -limit + 1,
        0xFFFFFFFF,
        0x100000000,
        -0x100000000,
        -0x123456789,
        for (int i = 0; i < 500; i++) next64() % limit,
        for (int i = 0; i < 500; i++) -(next64() % limit),
      ];
      for (final x in samples) {
        expect(Uint64.highWordOfDouble(x), (x >> 32) & _mask32, reason: '$x');
      }
    });

    test('read and writeBE', () {
      final bytes = Uint8List.fromList(List.generate(16, (i) => i * 17));
      final data = bytes.buffer.asByteData();
      for (int offset = 0; offset <= 8; offset++) {
        final v = Uint64()..read(data, offset);
        expect(_val(v), data.getUint64(offset, Endian.little));
        final out = Uint8List(10);
        v.writeBE(out, 1);
        expect(out.buffer.asByteData().getUint64(1, Endian.big), _val(v));
      }
    });

    test('add, sub, xor, not and negate', () {
      for (final a in values) {
        for (final b in values.take(20)) {
          expect(_val(_of(a)..add(_of(b))), a + b, reason: '$a + $b');
          expect(_val(_of(a)..addParts(b >>> 32, b & _mask32)), a + b);
          expect(_val(_of(a)..sub(_of(b))), a - b, reason: '$a - $b');
          expect(_val(_of(a)..subParts(b >>> 32, b & _mask32)), a - b);
          expect(_val(_of(a)..xor(_of(b))), a ^ b, reason: '$a ^ $b');
          expect(_val(_of(a)..xorParts(b >>> 32, b & _mask32)), a ^ b);
        }
        expect(_val(_of(a)..not()), ~a, reason: '~$a');
        expect(_val(_of(a)..negate()), -a, reason: '-$a');
      }
    });

    test('mulParts', () {
      for (final a in values) {
        for (final b in values.take(20)) {
          expect(_val(_of(a)..mulParts(b >>> 32, b & _mask32)), a * b,
              reason: '$a * $b');
        }
      }
    });

    test('rotations and shifts for every amount', () {
      for (final a in values.take(40)) {
        for (int n = 1; n < 64; n++) {
          final rotl = (a << n) | (a >>> (64 - n));
          expect(_val(_of(a)..rotl(n)), rotl, reason: 'rotl($a, $n)');
          expect(_val(_of(a)..rotr(64 - n)), rotl, reason: 'rotr($a)');
          expect(_val(_of(a)..shl(n)), a << n, reason: '$a << $n');
          expect(_val(_of(a)..shr(n)), a >>> n, reason: '$a >>> $n');
          expect(_val(_of(a)..xorShr(n)), a ^ (a >>> n), reason: 'xs $n');
        }
      }
    });

    test('swap and swap32', () {
      for (final a in values) {
        final expected = Uint8List(8)
          ..buffer.asByteData().setUint64(0, a, Endian.little);
        expect(
          _val(_of(a)..swap()),
          expected.buffer.asByteData().getUint64(0, Endian.big),
        );
        final w = a & _mask32;
        expect(Uint64.swap32(w), _of(a).swap32Low(), reason: '$a');
      }
    });

    test('mul32, mul128 and mul128fold64 match BigInt', () {
      final low = Uint64(), high = Uint64(), out = Uint64(), tmp = Uint64();
      for (final a in values) {
        for (final b in values.take(20)) {
          final product = _big(a) * _big(b);
          Uint64.mul128(_of(a), _of(b), low, high);
          expect(_big(_val(low)), product & _mask64, reason: '$a * $b');
          expect(_big(_val(high)), product >> 64, reason: '$a * $b');

          Uint64.mul128fold64(_of(a), _of(b), out, tmp);
          expect(_big(_val(out)), (product & _mask64) ^ (product >> 64));

          Uint64.mul32(a & _mask32, b & _mask32, out);
          expect(_val(out), (a & _mask32) * (b & _mask32));
        }
      }
    });

    test('mul128 allows the outputs to alias the inputs', () {
      for (final a in values.take(20)) {
        for (final b in values.take(20)) {
          final product = _big(a) * _big(b);
          final x = _of(a), y = _of(b);
          Uint64.mul128(x, y, x, y);
          expect(_big(_val(x)), product & _mask64);
          expect(_big(_val(y)), product >> 64);
        }
      }
    });
  });
}

extension on Uint64 {
  /// Byte-reversed low 32 bits, computed through a byte buffer.
  int swap32Low() {
    final b = Uint8List(4)..buffer.asByteData().setUint32(0, lo, Endian.big);
    return b.buffer.asByteData().getUint32(0, Endian.little);
  }
}
