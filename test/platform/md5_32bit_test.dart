// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/md5_32bit.dart' as web;
import 'package:hashlib/src/algorithms/md5_64bit.dart' as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

// The web implementation (`md5_32bit.dart`) also runs on the VM, so both
// implementations can be checked against the RFC 1321 vectors and each other.

const _vectors = {
  '': 'd41d8cd98f00b204e9800998ecf8427e',
  'a': '0cc175b9c0f1b6a831c399e269772661',
  'abc': '900150983cd24fb0d6963f7d28e17f72',
  'message digest': 'f96b697d7cb7938d525a2f31aaf161d0',
  'abcdefghijklmnopqrstuvwxyz': 'c3fcd3d76192e4007dfb496cca67e13b',
  'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789':
      'd174ab98d277d9f5a5611c2c9f419d9f',
  '1234567890123456789012345678901234567890'
          '1234567890123456789012345678901234567890':
      '57edf4a22be3c955ac49da2e2107b67a',
};

String _hex(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

void main() {
  group('MD5 web and native', () {
    test('match the RFC 1321 vectors', () {
      _vectors.forEach((input, expected) {
        expect(_hex(web.MD5Hash(), input.codeUnits), expected, reason: input);
        expect(_hex(native.MD5Hash(), input.codeUnits), expected,
            reason: input);
      });
    });

    test('agree on random input of length 0 to 299', () {
      final random = Random(1321);
      for (int n = 0; n < 300; n++) {
        final data = Uint8List.fromList(
            List<int>.generate(n, (_) => random.nextInt(256)));
        expect(_hex(web.MD5Hash(), data), _hex(native.MD5Hash(), data),
            reason: 'length $n');
      }
    });

    test('agree on words with every bit set', () {
      // 0xFF bytes make every sum carry out of bit 31
      for (final n in [55, 56, 63, 64, 65, 1000]) {
        final data = Uint8List(n)..fillRange(0, n, 0xFF);
        expect(_hex(web.MD5Hash(), data), _hex(native.MD5Hash(), data),
            reason: 'length $n');
      }
    });

    test('agree on Uint8List views at byte offsets 0 to 8', () {
      // offsets that are not a multiple of 8 copy each block; the others
      // read 4 blocks or more in place
      final random = Random(64);
      final data = Uint8List.fromList(
          List<int>.generate(1100, (_) => random.nextInt(256)));
      for (int o = 0; o <= 8; o++) {
        for (final n in [63, 64, 255, 256, 257, 1000]) {
          final view = Uint8List.sublistView(data, o, o + n);
          expect(_hex(web.MD5Hash(), view), _hex(native.MD5Hash(), view),
              reason: 'offset $o, length $n');
        }
      }
    });

    test('agree when fed Uint8List chunks', () {
      // a partly filled buffer is topped up before the whole blocks
      final random = Random(512);
      final data = Uint8List.fromList(
          List<int>.generate(4000, (_) => random.nextInt(256)));
      final w = web.MD5Hash();
      final v = native.MD5Hash();
      for (int i = 0; i < data.length;) {
        final end = min(data.length, i + 1 + random.nextInt(700));
        final chunk = Uint8List.sublistView(data, i, end);
        w.add(chunk);
        v.add(chunk);
        i = end;
      }
      expect(w.digest().hex(), v.digest().hex());
    });

    test('agree when fed in uneven chunks', () {
      final random = Random(16);
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final w = web.MD5Hash();
      final v = native.MD5Hash();
      for (int i = 0; i < data.length;) {
        final end = min(data.length, i + 1 + random.nextInt(100));
        w.add(data.sublist(i, end));
        v.add(data.sublist(i, end));
        i = end;
      }
      expect(w.digest().hex(), v.digest().hex());
    });
  });
}
