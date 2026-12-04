// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/md5/md5_loop.dart' as loop;
import 'package:hashlib/src/algorithms/md5/md5_unrolled.dart' as unrolled;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

// Only Dart 2.19's dart2js runs `md5_loop.dart`, so it is checked here on the
// VM against the RFC 1321 vectors and against `md5_unrolled.dart`.

// RFC 1321, appendix A.5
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
  group('MD5 loop and unrolled', () {
    test('match the RFC 1321 vectors', () {
      _vectors.forEach((input, expected) {
        expect(_hex(loop.MD5Hash(), input.codeUnits), expected, reason: input);
        expect(_hex(unrolled.MD5Hash(), input.codeUnits), expected,
            reason: input);
      });
    });

    test('agree on random input of length 0 to 299', () {
      final random = Random(1321);
      for (int n = 0; n < 300; n++) {
        final data = Uint8List.fromList(
            List<int>.generate(n, (_) => random.nextInt(256)));
        expect(_hex(loop.MD5Hash(), data), _hex(unrolled.MD5Hash(), data),
            reason: 'length $n');
      }
    });

    test('agree when fed in uneven chunks after a reset', () {
      final random = Random(5);
      final data = Uint8List.fromList(
          List<int>.generate(1000, (_) => random.nextInt(256)));
      final l = loop.MD5Hash();
      final u = unrolled.MD5Hash();
      l.add([1, 2, 3]);
      l.reset();
      for (int i = 0; i < data.length;) {
        final end = min(data.length, i + 1 + random.nextInt(40));
        l.add(data.sublist(i, end));
        u.add(data.sublist(i, end));
        i = end;
      }
      expect(l.digest().hex(), u.digest().hex());
    });
  });
}
