// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/src/algorithms/crc/crc64.dart' show crc64Code;
import 'package:test/test.dart';

import 'utils.dart';

/// CRC-64 code for "123456789"
var known = {
  CRC64Params.iso: '46a5a9388a5beffe',
  CRC64Params.ecma: '6c40df5f0b497347',
  CRC64Params.goIso: 'b90956c775a41001',
  CRC64Params.ms: '75d4b74f024eceea',
  CRC64Params.we: '62ec59e3f1a4f00a',
  CRC64Params.jones: 'caa717168609f281',
  CRC64Params.goEcma: '995dc9bbdf1939fa',
  CRC64Params.xz: '995dc9bbdf1939fa',
  CRC64Params.redis: 'e9c6d914c4b8d9ca',
  CRC64Params.nvme: 'ae8b14860a799888',
};

void main() {
  for (var e in known.entries) {
    test('check "${e.key.name}"', () {
      expect(crc64sum("123456789", params: e.key), e.value);
    });
  }

  // the lengths cross the slicing-by-4 and Chorba thresholds
  final lengths = [0, 1, 3, 4, 5, 9, 72, 73, 80, 1000, 4099];
  final presets = [
    ...known.keys,
    CRC64Params(0x1B, seed: 5, xorOut: 7),
    CRC64Params(0x1B, seed: 9, reversed: true)
  ];
  group('CRC-64 properties', () {
    test("name", () {
      expect(crc64.name, 'CRC-64/ISO-HDLC');
    });

    test('a built-in polynomial still has its byte-wise table', () {
      // (high, low) words per entry: entry 0x80 is the reflected polynomial,
      // and entry 1 is the one in Go's hash/crc64 and archive's tables
      final iso = crc64.createSink().table;
      expect(iso.sublist(2, 4), [0x01B00000, 0x00000000]);
      expect(iso.sublist(0x100, 0x102), [0xD8000000, 0x00000000]);
      final xz = CRC64(CRC64Params.xz).createSink().table;
      expect(xz.sublist(2, 4), [0xB32E4CBE, 0x03A75F6F]);
      expect(xz.sublist(0x100, 0x102), [0xC96C5795, 0xD7870F42]);
    });
  });

  group('CRC-64 known answers', () {
    test("name for defined polynomial", () {
      expect(CRC64(CRC64Params.ecma).name, 'CRC-64/ECMA-182');
    });

    test("name for custom polynomial", () {
      expect(CRC64(CRC64Params(0x1919)).name, 'CRC-64/1919');
    });

    test('code with an empty string', () {
      expect(crc64code(""), 0);
    });

    test('with a string', () {
      expect(crc64.string("Wikipedia").hex(), "352d6c9d31566506");
    });

    test('code with a string', () {
      expect(crc64code("Wikipedia"), (0x352d6c9d << 32) | 0x31566506);
    }, tags: ['vm-only']);

    test('code with another encoding hashes the bytes it gives', () {
      // 'é' is 0xE9 in Latin-1; the value is from a bitwise CRC-64/ISO-HDLC.
      expect(crc64.code("Wikipédia", Codecs.latin1),
          (0x352d6c4e << 32) | 0x71566506);
    }, tags: ['vm-only']);

    test('codeBytes with bytes', () {
      expect(crc64.codeBytes(utf8.encode("Wikipedia")),
          (0x352d6c9d << 32) | 0x31566506);
      expect(crc64.codeBytes([]), 0);
    }, tags: ['vm-only']);

    test('codeBytes gives the check value of every known preset', () {
      final bytes = utf8.encode("123456789");
      for (final e in known.entries) {
        // the same 64 bits as a signed int, as `number()` returns them
        final expected = BigInt.parse(e.value, radix: 16).toSigned(64).toInt();
        expect(CRC64(e.key).codeBytes(bytes), expected, reason: e.key.name);
      }
    }, tags: ['vm-only']);

    test('hex output', () {
      expect(crc64sum("Wikipedia"), "352d6c9d31566506");
    });

    test('custom int polynomial on small values', () {
      final params = CRC64Params(0x1B, reversed: true);
      expect(params.high, 0);
      expect(params.low, 0x1B);
      expect(crc64sum("123456789", params: params), known[CRC64Params.iso]);
    });

    test('custom int polynomial matches predefined ECMA-182', () {
      final params = CRC64Params((0x42F0E1EB << 32) | 0xA9EA3693);
      expect(params.high, 0x42F0E1EB);
      expect(params.low, 0xA9EA3693);
      expect(crc64sum("123456789", params: params), known[CRC64Params.ecma]);
    }, tags: ['vm-only']);

    test('custom int polynomial with seed and xorOut matches XZ', () {
      final ones = (0xFFFFFFFF << 32) | 0xFFFFFFFF;
      final params = CRC64Params(
        (0x42F0E1EB << 32) | 0xA9EA3693,
        reversed: true,
        seed: ones,
        xorOut: ones,
      );
      expect(params.seedHigh, 0xFFFFFFFF);
      expect(params.seedLow, 0xFFFFFFFF);
      expect(params.xorOutHigh, 0xFFFFFFFF);
      expect(params.xorOutLow, 0xFFFFFFFF);
      expect(crc64sum("123456789", params: params), known[CRC64Params.xz]);
    }, tags: ['vm-only']);

    test('CRC64Params.hex', () {
      var params = CRC64Params.hex(
        poly: '42F0E1EBA9EA3693',
        seed: 'FFFFFFFFFFFFFFFF',
        xorOut: 'FFFFFFFFFFFFFFFF',
      );
      expect(params.high, 0x42F0E1EB);
      expect(params.low, 0xA9EA3693);
      expect(params.seedHigh, 0xFFFFFFFF);
      expect(params.seedLow, 0xFFFFFFFF);
      expect(params.xorOutHigh, 0xFFFFFFFF);
      expect(params.xorOutLow, 0xFFFFFFFF);
    });
  });

  group('CRC-64 paths agree', () {
    test('createSink produces same result for same input', () {
      final sink1 = crc64.createSink();
      sink1.add(utf8.encode("TestString"));
      final result1 = sink1.digest().hex();

      final sink2 = crc64.createSink();
      sink2.add(utf8.encode("TestString"));
      final result2 = sink2.digest().hex();

      expect(result1, equals(result2));
    });

    test('sink test', () {
      final sink = crc64.createSink();
      expect(sink.closed, isFalse);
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
      sink.add([10, 20, 30]);
      expect(sink.digest().length, 8);
      expect(sink.closed, isTrue);
    });

    // Long inputs of both list types must give the same CRC: the built-in
    // tables run slicing-by-4, the others one byte at a time.
    test('Uint8List and List<int> input agree for every preset', () {
      for (var params in known.keys) {
        for (var n in [31, 32, 33, 40, 1000, 4099]) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          expect(
            CRC64(params).convert(Uint8List.fromList(data)).hex(),
            CRC64(params).convert(data).hex(),
            reason: '${params.name}, length: $n',
          );
        }
      }
    });

    test('matches number() of the digest for every preset', () {
      for (final params in presets) {
        for (final n in lengths) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          final expected = CRC64(params).convert(data).number();
          final reason = '${params.name}, length: $n';
          expect(crc64Code(params, data), expected, reason: reason);
          expect(crc64Code(params, Uint8List.fromList(data)), expected,
              reason: reason);
        }
      }
    });

    test('reads values above 255 by their low byte, like the digest', () {
      final data = [0x100, 0x1FF, 0xABCD, 65, 0x3F3F, 0xFFFF];
      for (final params in presets) {
        expect(crc64Code(params, data), CRC64(params).convert(data).number(),
            reason: params.name);
      }
    });

    test('codeBytes matches number() of the digest for every preset', () {
      for (final params in presets) {
        final algo = CRC64(params);
        for (final n in lengths) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          final expected = algo.convert(data).number();
          final reason = '${params.name}, length: $n';
          expect(algo.codeBytes(data), expected, reason: reason);
          expect(algo.codeBytes(Uint8List.fromList(data)), expected,
              reason: reason);
        }
      }
    });

    test('code and crc64code match string().number()', () {
      const text = 'héllo \u{1F600} wörld';
      for (final params in presets) {
        final algo = CRC64(params);
        expect(algo.code(text), algo.string(text).number(),
            reason: params.name);
        expect(algo.code(text, Codecs.utf8),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
        expect(crc64code(text, encoding: Codecs.utf8, params: params),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
      }
    });

    test('input types agree: crc64.convert(b).hex()', () {
      expectInputTypesAgree((b) => crc64.convert(b).hex());
    });
  });

  group('CRC-64 rejection', () {
    test('\$process rejects a range past the end of the chunk', () {
      expect(
          () => crc64.createSink().$process(Uint8List(4), 0, 5),
          throwsWith<RangeError>(
              'RangeError (end): Invalid value: Not in inclusive range 0..4: 5'));
    });
  });
}
