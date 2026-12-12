// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/wipe.dart';
import 'package:test/test.dart';

/// A buffer of [n] bytes, every one 0xAA.
Uint8List _filled(int n) => Uint8List(n)..fillRange(0, n, 0xAA);

void main() {
  group('wipe zeroes', () {
    // around the 4096-byte block it copies from
    for (final n in [0, 1, 7, 64, 4095, 4096, 4097, 8192, 10000]) {
      test('a Uint8List of $n bytes', () {
        final data = _filled(n);
        wipe(data);
        expect(data, everyElement(0));
      });
    }

    for (final n in [1, 16, 17, 1042]) {
      test('a Uint32List of $n words, every word', () {
        final data = Uint32List(n)..fillRange(0, n, 0xFFFFFFFF);
        wipe(data);
        expect(data, everyElement(0));
      });
    }

    test('a Uint16List, every half-word', () {
      final data = Uint16List(5000)..fillRange(0, 5000, 0xFFFF);
      wipe(data);
      expect(data, everyElement(0));
    });

    // dart2js has no Uint64List
    test('a Uint64List, every word', () {
      final data = Uint64List(600);
      Uint8List.view(data.buffer).fillRange(0, 4800, 0xAA);
      wipe(data);
      expect(data, everyElement(0));
    }, testOn: 'vm');
  });

  group('wipe leaves the rest of the buffer', () {
    for (int offset = 1; offset < 8; offset++) {
      test('a Uint8List view at offset $offset', () {
        final whole = _filled(5000);
        wipe(Uint8List.view(whole.buffer, offset, 4100));
        expect(whole.sublist(0, offset), everyElement(0xAA));
        expect(whole.sublist(offset, offset + 4100), everyElement(0));
        expect(whole.sublist(offset + 4100), everyElement(0xAA));
      });
    }

    test('a Uint32List view of words 3 to 9', () {
      final whole = _filled(64);
      wipe(Uint32List.view(whole.buffer, 12, 7));
      expect(whole.sublist(0, 12), everyElement(0xAA));
      expect(whole.sublist(12, 40), everyElement(0));
      expect(whole.sublist(40), everyElement(0xAA));
    });
  });
}
