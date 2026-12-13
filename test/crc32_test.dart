// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/src/algorithms/crc/crc32.dart' show crc32Code;
import 'package:test/test.dart';

import 'utils.dart';

/// CRC-32 code for "123456789"
var known = {
  CRC32Params.ieee: 0xCBF43926,
  CRC32Params.bzip2: 0xFC891918,
  CRC32Params.cksum: 0x765E7680,
  CRC32Params.jamcrc: 0x340BC6D9,
  CRC32Params.mpeg2: 0x0376E6E7,
  CRC32Params.aixm: 0x3010BF7F,
  CRC32Params.autosar: 0x1697D06A,
  CRC32Params.base91D: 0x87315576,
  CRC32Params.cdRomEdc: 0x6EC2EDC4,
  CRC32Params.castagnoli: 0xE3069283,
  CRC32Params.koopman: 0xD2C22F51,
  CRC32Params.xfer: 0xBD0BE338,
};

void main() {
  for (var e in known.entries) {
    test('check "${e.key.name}"', () {
      expect(crc32code("123456789", params: e.key), e.value);
    });
  }

  // the lengths cross the slicing-by-4 and Chorba thresholds
  final lengths = [0, 1, 3, 4, 5, 9, 72, 73, 80, 1000, 4099];
  final presets = [
    ...known.keys,
    CRC32Params(0x814141AB, seed: 0x12345678),
    CRC32Params(0x1EDC6F41,
        seed: 0x9ABCDEF0, xorOut: 0xFFFFFFFF, reversed: true)
  ];
  group('CRC-32 properties', () {
    test("name", () {
      expect(crc32.name, 'CRC-32/IEEE');
    });

    test('a built-in polynomial still has its byte-wise table', () {
      // entries of the reflected 0x04C11DB7 table in zlib's crc32.h
      final table = crc32.createSink().table;
      expect(table[1], 0x77073096);
      expect(table[0x80], 0xEDB88320);
      expect(table[0xFF], 0x2D02EF8D);
      // a copy: changing it does not change the code
      table.fillRange(0, 256, 0);
      expect(crc32.string('123456789').number(), 0xCBF43926);
    });
  });

  group('CRC-32 known answers', () {
    test('a string is UTF-8 by default', () {
      // Python: zlib.crc32('ł'.encode())
      expect(crc32code('ł'), 0xf4e2d3f8);
    });

    test("name for defined polynomial", () {
      expect(CRC32(CRC32Params.aixm).name, 'CRC-32/AIXM');
    });

    test("name for custom polynomial", () {
      expect(CRC32(CRC32Params(0x1919)).name, 'CRC-32/1919');
    });

    test('code with an empty string', () {
      expect(crc32code(""), 0);
    });

    test('with a string', () {
      expect(crc32.string("Wikipedia").hex(), "adaac02e");
    });

    test('code with a string', () {
      expect(crc32.code("Wikipedia", Codecs.utf8), 0xadaac02e);
    });

    test('code with another encoding hashes the bytes it gives', () {
      // 'é' is 0xE9 in Latin-1; the value is from Python's zlib.crc32.
      expect(crc32.code("Wikipédia", Codecs.latin1), 0x0a25c9ad);
    });

    test('codeBytes with bytes', () {
      expect(crc32.codeBytes(utf8.encode("Wikipedia")), 0xadaac02e);
      expect(crc32.codeBytes([]), 0);
    });

    test('codeBytes gives the check value of every known preset', () {
      final bytes = utf8.encode("123456789");
      for (final e in known.entries) {
        expect(CRC32(e.key).codeBytes(bytes), e.value, reason: e.key.name);
      }
    });
  });

  group('CRC-32 paths agree', () {
    test('createSink produces same result for same input', () {
      final sink1 = crc32.createSink();
      sink1.add(utf8.encode("TestString"));
      final result1 = sink1.digest().hex();

      final sink2 = crc32.createSink();
      sink2.add(utf8.encode("TestString"));
      final result2 = sink2.digest().hex();

      expect(result1, equals(result2));
    });

    test('sink test', () {
      final sink = crc32.createSink();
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
      expect(sink.digest().length, 4);
      expect(sink.closed, isTrue);
    });

    // A long Uint8List takes a faster path than a List<int> (Chorba for the
    // reflected 0x04C11DB7 presets on the VM); both must give the same CRC.
    test('Uint8List and List<int> input agree for every preset', () {
      // A long Uint8List is read as aligned words after up to 7 bytes, so
      // every byte offset is tried.
      for (var params in known.keys) {
        for (var n in [73, 74, 80, 104, 105, 1000, 4099]) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          final expected = CRC32(params).convert(data).number();
          for (var offset = 0; offset < 8; offset++) {
            final backing = Uint8List(n + 8)..setAll(offset, data);
            expect(
              CRC32(params)
                  .convert(Uint8List.sublistView(backing, offset, offset + n))
                  .number(),
              expected,
              reason: '${params.name}, length: $n, offset: $offset',
            );
          }
        }
      }
    });

    test('matches number() of the digest for every preset', () {
      for (final params in presets) {
        for (final n in lengths) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          final expected = CRC32(params).convert(data).number();
          final reason = '${params.name}, length: $n';
          expect(crc32Code(params, data), expected, reason: reason);
          expect(crc32Code(params, Uint8List.fromList(data)), expected,
              reason: reason);
        }
      }
    });

    test('reads values above 255 by their low byte, like the digest', () {
      final data = [0x100, 0x1FF, 0xABCD, 65, 0x3F3F, 0xFFFF];
      for (final params in presets) {
        expect(crc32Code(params, data), CRC32(params).convert(data).number(),
            reason: params.name);
      }
    });

    test('codeBytes matches number() of the digest for every preset', () {
      for (final params in presets) {
        final algo = CRC32(params);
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

    test('code and crc32code match string().number()', () {
      const text = 'héllo \u{1F600} wörld';
      for (final params in presets) {
        final algo = CRC32(params);
        expect(algo.code(text), algo.string(text).number(),
            reason: params.name);
        expect(algo.code(text, Codecs.utf8),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
        expect(crc32code(text, encoding: Codecs.utf8, params: params),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
      }
    });

    test('input types agree: crc32.convert(b).hex()', () {
      expectInputTypesAgree((b) => crc32.convert(b).hex());
    });
  });

  group('CRC-32 rejection', () {
    test('\$process rejects a range past the end of the chunk', () {
      expect(
          () => crc32.createSink().$process(Uint8List(4), 0, 5),
          throwsWith<RangeError>(
              'RangeError (end): Invalid value: Not in inclusive range 0..4: 5'));
    });
  });
}
