// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/adler32.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('Adler-32 properties', () {
    test("name", () {
      expect(adler32.name, 'ADLER-32');
    });
  });

  group('Adler-32 known answers', () {
    test('adler32code with empty string', () {
      expect(adler32code(""), 1);
    });

    test('adler32code with a string', () {
      expect(adler32code("Wikipedia"), 300286872);
    });

    test('code with a string', () {
      expect(adler32.code("Wikipedia"), 300286872);
      expect(adler32.code("Wikipedia", Codecs.utf8), 300286872);
    });

    test('code with another encoding hashes the bytes it gives', () {
      // 'é' is 0xE9 in Latin-1; the value is from Python's zlib.adler32.
      expect(adler32.code("Wikipédia", Codecs.latin1), 334890012);
    });

    test('codeBytes with bytes', () {
      expect(adler32.codeBytes(utf8.encode("Wikipedia")), 300286872);
      expect(adler32.codeBytes([]), 1);
    });

    // Expected values from CPython zlib.adler32:
    //   hex(zlib.adler32(bytes([0])))                  -> 0x10001
    //   hex(zlib.adler32(bytes([0, 255, 1, 128, 127]))) -> 0x5830200
    test("a string is UTF-8 by default: 'Ā' is C4 80", () {
      // Python: zlib.adler32('Ā'.encode())
      expect(adler32code('Ā'), 0x20a0145);
    });

    test('input values outside 0..255 are masked to 8 bits', () {
      final input = <int>[0x100, 0x1FF, 0x101, 0x180, -129];
      expect(adler32.convert(input).number(), 0x5830200);
    });

    test('adler32code matches string().number()', () {
      const text = 'héllo \u{1F600} wörld';
      expect(adler32code(text), adler32.string(text).number());
      expect(adler32code(text, Codecs.utf8),
          adler32.string(text, Codecs.utf8).number());
    });
  });

  group('Adler-32 paths agree', () {
    // Expected values from CPython zlib.adler32, around the 5552-byte block
    // after which the sums are reduced:
    //   zlib.adler32(b'\xff' * n)
    //   zlib.adler32(bytes((i * 7 + 3) & 255 for i in range(n)))
    test('long inputs across the 5552-byte reduction block', () {
      const expected = {
        5551: [1443076749, 1318177395],
        5552: [4052720524, 434096959],
        5553: [2385091723, 3857828882],
        11104: [4285478694, 1096783756],
        11105: [933443621, 3650000943],
        100000: [345649196, 771462159],
      };
      expected.forEach((n, values) {
        final ones = List<int>.filled(n, 0xFF);
        final pattern = List<int>.generate(n, (i) => (i * 7 + 3) & 0xFF);
        expect(adler32.convert(ones).number(), values[0], reason: 'n: $n');
        expect(adler32.convert(pattern).number(), values[1], reason: 'n: $n');
        // The same input in uneven pieces gives the same value.
        final sink = adler32.createSink();
        for (int i = 0; i < n; i += 1000) {
          sink.add(pattern.sublist(i, i + 1000 > n ? n : i + 1000));
        }
        expect(sink.digest().number(), values[1], reason: 'chunked n: $n');
      });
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
      expect(
          () => sink.add([10]),
          throwsWith<StateError>(
              'Bad state: The message-digest is already closed'));
      sink.reset();
      expect(sink.closed, isFalse);
      expect(sink.a, 1);
      expect(sink.b, 0);
      sink.add([10, 20]);
      expect(sink.digest().number(), (sink.b << 16) | sink.a);
      expect(sink.closed, isTrue);
    });

    test('matches number() of the digest', () {
      // the sums are reduced every 5552 bytes
      for (final n in [0, 1, 7, 8, 9, 100, 5551, 5552, 5553, 20000]) {
        final data = List<int>.generate(n, (i) => 0xFF - ((i * 7) & 0x0F));
        final expected = adler32.convert(data).number();
        expect(adler32Code(data), expected, reason: 'length: $n');
        expect(adler32Code(Uint8List.fromList(data)), expected,
            reason: 'length: $n');
      }
    });

    test('reads values above 255 by their low byte, like the digest', () {
      final data = [0x100, 0x1FF, 0xABCD, 65, 0x3F3F, 0xFFFF];
      expect(adler32Code(data), adler32.convert(data).number());
    });

    test('codeBytes matches number() of the digest', () {
      // the sums are reduced every 5552 bytes
      for (final n in [0, 1, 7, 8, 9, 100, 5551, 5552, 5553, 20000]) {
        final data = List<int>.generate(n, (i) => 0xFF - ((i * 7) & 0x0F));
        final expected = adler32.convert(data).number();
        expect(adler32.codeBytes(data), expected, reason: 'length: $n');
        expect(adler32.codeBytes(Uint8List.fromList(data)), expected,
            reason: 'length: $n');
      }
    });

    test('the sink still streams across calls', () {
      final sink = Adler32Hash();
      sink.add('Wiki'.codeUnits);
      sink.add(Uint8List.fromList('pedia'.codeUnits));
      expect(sink.digest().number(), 0x11E60398);
    });

    test('input types agree: adler32.convert(b).hex()', () {
      expectInputTypesAgree((b) => adler32.convert(b).hex());
    });
  });

  group('Adler-32 rejection', () {
    test('\$process rejects a range past the end of the chunk', () {
      expect(
          () => adler32.createSink().$process(Uint8List(4), 0, 5),
          throwsWith<RangeError>(
              'RangeError (end): Invalid value: Not in inclusive range 0..4: 5'));
    });
  });
}
