// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/key_copy.dart';
import 'package:test/test.dart';

final _disposed = throwsA(isA<StateError>()
    .having((e) => e.message, 'message', 'The key is disposed'));

void main() {
  group('KeyCopy', () {
    test('copies the key, each value clipped to a byte', () {
      final key = [1, 2, 0x1FF];
      final copy = KeyCopy(key);
      key[0] = 9;
      expect(copy.bytes, equals([1, 2, 0xFF]));
    });

    test('owned takes the list without copying it', () {
      final bytes = Uint8List.fromList([1, 2, 3]);
      expect(identical(KeyCopy.owned(bytes).bytes, bytes), isTrue);
    });

    test('dispose zeroes the copy, never the key, and bytes then throws', () {
      final key = Uint8List.fromList([1, 2, 3, 4]);
      final copy = KeyCopy(key);
      final bytes = copy.bytes;
      copy.dispose();
      expect(bytes, equals([0, 0, 0, 0]));
      expect(key, equals([1, 2, 3, 4]));
      expect(() => copy.bytes, _disposed);
      copy.dispose(); // again: no error
      expect(() => copy.bytes, _disposed);
    });
  });
}
