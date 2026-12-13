// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/src/algorithms/crc/crc16.dart' show crc16Code;
import 'package:test/test.dart';

import 'utils.dart';

/// CRC-16 code for "123456789"
var known = {
  CRC16Params.ibm: 0xBB3D,
  CRC16Params.ccitt: 0x2189,
  CRC16Params.arinc: 0xEBA4,
  CRC16Params.cms: 0xAEE7,
  CRC16Params.dds110: 0x9ECF,
  CRC16Params.maximDow: 0x44C2,
  CRC16Params.modbus: 0x4B37,
  CRC16Params.umts: 0xFEE8,
  CRC16Params.usb: 0xB4C8,
  CRC16Params.genibus: 0xD64E,
  CRC16Params.gsm: 0xCE3C,
  CRC16Params.ibm3740: 0x29B1,
  CRC16Params.ccittFalse: 0x29B1,
  CRC16Params.ibmSdlc: 0x906E,
  CRC16Params.x25: 0x906E,
  CRC16Params.iso: 0xBF05,
  CRC16Params.mcrf4xx: 0x6F91,
  CRC16Params.riello: 0x63D0,
  CRC16Params.augCcitt: 0xE5CC,
  CRC16Params.spiFujitsu: 0xE5CC,
  CRC16Params.tms37157: 0x26B1,
  CRC16Params.xmodem: 0x31C3,
  CRC16Params.cdma2000: 0x4C06,
  CRC16Params.dectR: 0x007E,
  CRC16Params.dectX: 0x007F,
  CRC16Params.dnp: 0xEA82,
  CRC16Params.en13757: 0xC2B7,
  CRC16Params.lj1200: 0xBDF4,
  CRC16Params.nrsc5: 0xA066,
  CRC16Params.m17: 0x772B,
  CRC16Params.opensafetyA: 0x5D38,
  CRC16Params.opensafetyB: 0x20FE,
  CRC16Params.profibus: 0xA819,
  CRC16Params.t10Dif: 0xD0DB,
  CRC16Params.teledisk: 0x0FB3,
};

void main() {
  for (var e in known.entries) {
    test('check "${e.key.name}"', () {
      expect(crc16code("123456789", params: e.key), e.value);
    });
  }

  // the lengths cross the slicing-by-4 and Chorba thresholds
  final lengths = [0, 1, 3, 4, 5, 9, 72, 73, 80, 1000, 4099];
  final presets = [
    ...known.keys,
    CRC16Params(0x1021, seed: 0x1D0F, xorOut: 0xFFFF),
    CRC16Params(0x3D65, seed: 0x1234, reversed: true)
  ];
  group('CRC-16 properties', () {
    test("name", () {
      expect(crc16.name, 'CRC-16/ARC');
    });

    test('a built-in polynomial still has its byte-wise table', () {
      // entries of the reflected 0x8005 table in Linux's lib/crc16.c
      final table = crc16.createSink().table;
      expect(table[1], 0xC0C1);
      expect(table[0x80], 0xA001);
      expect(table[0xFF], 0x4040);
      // a copy: changing it does not change the code
      table.fillRange(0, 256, 0);
      expect(crc16.string('123456789').number(), 0xBB3D);
    });
  });

  group('CRC-16 known answers', () {
    test("name for defined polynomial", () {
      expect(CRC16(CRC16Params.arinc).name, 'CRC-16/ARINC');
    });

    test("name for custom polynomial", () {
      expect(CRC16(CRC16Params(0x1919)).name, 'CRC-16/1919');
    });

    test('code with an empty string', () {
      expect(crc16code(""), 0);
    });

    test('with a string', () {
      expect(crc16.string("Wikipedia").hex(), "ee3e");
    });

    test('code with a string', () {
      expect(crc16.code("Wikipedia", Codecs.utf8), 0xee3e);
    });

    test('code with another encoding hashes the bytes it gives', () {
      // 'é' is 0xE9 in Latin-1; the value is from a bitwise CRC-16/ARC.
      expect(crc16.code("Wikipédia", Codecs.latin1), 0x7e14);
    });

    test('codeBytes with bytes', () {
      expect(crc16.codeBytes(utf8.encode("Wikipedia")), 0xee3e);
      expect(crc16.codeBytes([]), 0);
    });

    test('codeBytes gives the check value of every known preset', () {
      final bytes = utf8.encode("123456789");
      for (final e in known.entries) {
        expect(CRC16(e.key).codeBytes(bytes), e.value, reason: e.key.name);
      }
    });
  });

  group('CRC-16 paths agree', () {
    test('createSink produces same result for same input', () {
      final sink1 = crc16.createSink();
      sink1.add(utf8.encode("TestString"));
      final result1 = sink1.digest().hex();

      final sink2 = crc16.createSink();
      sink2.add(utf8.encode("TestString"));
      final result2 = sink2.digest().hex();

      expect(result1, equals(result2));
    });

    test('sink test', () {
      final sink = crc16.createSink();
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
      expect(sink.digest().length, 2);
      expect(sink.closed, isTrue);
    });

    test('matches number() of the digest for every preset', () {
      for (final params in presets) {
        for (final n in lengths) {
          final data = List<int>.generate(n, (i) => (i * 131 + n) & 0xFF);
          final expected = CRC16(params).convert(data).number();
          final reason = '${params.name}, length: $n';
          expect(crc16Code(params, data), expected, reason: reason);
          expect(crc16Code(params, Uint8List.fromList(data)), expected,
              reason: reason);
        }
      }
    });

    test('reads values above 255 by their low byte, like the digest', () {
      final data = [0x100, 0x1FF, 0xABCD, 65, 0x3F3F, 0xFFFF];
      for (final params in presets) {
        expect(crc16Code(params, data), CRC16(params).convert(data).number(),
            reason: params.name);
      }
    });

    test('codeBytes matches number() of the digest for every preset', () {
      for (final params in presets) {
        final algo = CRC16(params);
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

    test('code and crc16code match string().number()', () {
      const text = 'héllo \u{1F600} wörld';
      for (final params in presets) {
        final algo = CRC16(params);
        expect(algo.code(text), algo.string(text).number(),
            reason: params.name);
        expect(algo.code(text, Codecs.utf8),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
        expect(crc16code(text, encoding: Codecs.utf8, params: params),
            algo.string(text, Codecs.utf8).number(),
            reason: params.name);
      }
    });

    test('input types agree: crc16.convert(b).hex()', () {
      expectInputTypesAgree((b) => crc16.convert(b).hex());
    });
  });

  group('CRC-16 rejection', () {
    test('\$process rejects a range past the end of the chunk', () {
      expect(
          () => crc16.createSink().$process(Uint8List(4), 0, 5),
          throwsWith<RangeError>(
              'RangeError (end): Invalid value: Not in inclusive range 0..4: 5'));
    });
  });
}
