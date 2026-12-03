// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/adler32.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

void main() {
  group('Adler-32 test', () {
    test("name", () {
      expect(adler32.name, 'ADLER-32');
    });
    test('adler32code with empty string', () {
      expect(adler32code(""), 1);
    });
    test('adler32code with a string', () {
      expect(adler32code("Wikipedia"), 300286872);
    });
    // Expected values from CPython zlib.adler32:
    //   hex(zlib.adler32(bytes([0])))                  -> 0x10001
    //   hex(zlib.adler32(bytes([0, 255, 1, 128, 127]))) -> 0x5830200
    test("code unit 256 ('Ā') is read as byte 0", () {
      expect(adler32code('Ā'), 0x10001);
    });
    test('input values outside 0..255 are masked to 8 bits', () {
      final input = <int>[0x100, 0x1FF, 0x101, 0x180, -129];
      expect(adler32.convert(input).number(), 0x5830200);
    });
    test('sink test', () {
      final sink = Adler32Hash();
      expect(sink.closed, isFalse);
      expect(sink.a, 1);
      expect(sink.b, 0);
      sink.add([10, 20]);
      expect(sink.closed, isFalse);
      sink.close();
      expect(sink.closed, isTrue);
      expect(() => sink.add([10]), throwsStateError);
      sink.reset();
      expect(sink.closed, isFalse);
      expect(sink.a, 1);
      expect(sink.b, 0);
      sink.add([10, 20]);
      expect(sink.digest().number(), (sink.b << 16) | sink.a);
      expect(sink.closed, isTrue);
    });
  });
}
