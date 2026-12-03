// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';

import 'package:hashlib/src/algorithms/md2/md2_32bit.dart' as web;
import 'package:hashlib/src/algorithms/md2/md2_64bit.dart' as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import 'md2_test.dart' as md2_vectors;

// The web implementation (`md2_32bit.dart`) also runs on the VM, so both
// implementations can be checked against the RFC 1319 vectors and each other.

String _hex(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

void main() {
  group('MD2 web and native', () {
    test('match the RFC 1319 vectors', () {
      md2_vectors.tests.forEach((input, expected) {
        expect(_hex(web.MD2Hash(), input.codeUnits), expected, reason: input);
        expect(_hex(native.MD2Hash(), input.codeUnits), expected,
            reason: input);
      });
    });

    test('agree on random input of length 0 to 299', () {
      final random = Random(1319);
      for (int n = 0; n < 300; n++) {
        final data = List<int>.generate(n, (_) => random.nextInt(256));
        expect(_hex(web.MD2Hash(), data), _hex(native.MD2Hash(), data),
            reason: 'length $n');
      }
    });

    test('agree when fed in uneven chunks', () {
      final random = Random(16);
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final w = web.MD2Hash();
      final v = native.MD2Hash();
      for (int i = 0; i < data.length;) {
        final end = min(data.length, i + 1 + random.nextInt(40));
        w.add(data.sublist(i, end));
        v.add(data.sublist(i, end));
        i = end;
      }
      expect(w.digest().hex(), v.digest().hex());
    });
  });
}
