// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:collection';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import '../utils.dart';

class TestKDF extends KeyDerivatorBase {
  @override
  String get name => 'TestKDF';

  @override
  final int derivedKeyLength = 3;

  @override
  HashDigest convert(List<int> password) {
    password = List.filled(derivedKeyLength, password.length);
    return HashDigest(Uint8List.fromList(password));
  }
}

/// A [TestKDF] that keeps the password bytes it was given.
class KeepingKDF extends TestKDF {
  List<int>? seen;

  @override
  HashDigest convert(List<int> password) {
    seen = password;
    return super.convert(password);
  }
}

/// A list that counts how many elements were read.
class CountingList extends ListBase<int> {
  final List<int> inner;
  int reads = 0;

  CountingList(this.inner);

  @override
  int get length => inner.length;

  @override
  set length(int value) => inner.length = value;

  @override
  int operator [](int index) {
    reads++;
    return inner[index];
  }

  @override
  void operator []=(int index, int value) => inner[index] = value;
}

void main() {
  group('KeyDerivatorBase', () {
    test('TestKDF is defined properly', () {
      final algo = TestKDF();
      expect(algo.name, 'TestKDF');
      expect(algo.derivedKeyLength, 3);
      expect(algo.convert([1, 2]).bytes, equals([2, 2, 2]));
    });

    test('hex method works correctly', () {
      expect(TestKDF().hex([]), equals('000000'));
      expect(TestKDF().hex([1, 2, 3, 4, 5]), equals('050505'));
    });

    test('string method works correctly', () {
      expect(TestKDF().string('').bytes, equals([0, 0, 0]));
      expect(TestKDF().string('abcd').bytes, equals([4, 4, 4]));
      expect(TestKDF().string('ł').bytes, equals([2, 2, 2]), reason: 'UTF-8');
    });

    test('string method works correctly with encoding', () {
      expect(TestKDF().string('', Codecs.utf8).bytes, equals([0, 0, 0]));
      expect(TestKDF().string('abcd', Codecs.utf8).bytes, equals([4, 4, 4]));
      expect(TestKDF().string('é', Codecs.latin1).bytes, equals([1, 1, 1]));
      expect(TestKDF().string('é', Codecs.utf16le).bytes, equals([2, 2, 2]));
    });

    test('an encoding error names the position, not the password', () {
      expect(
          () => TestKDF().string('pässword', Codecs.ascii),
          throwsWith<FormatException>(
              'FormatException: Invalid character at 1'));
    });

    test('string zeroes the encoded password after use', () {
      for (final encoding in [Codecs.utf8, Codecs.latin1, Codecs.utf16]) {
        final kdf = KeepingKDF();
        expect(kdf.string('pässword', encoding).bytes[0], greaterThan(0));
        expect(kdf.seen, isNotEmpty, reason: '$encoding');
        expect(kdf.seen, everyElement(0), reason: '$encoding');
      }
    });

    test('verify method works correctly', () {
      expect(TestKDF().verify([2, 2, 2], [8, 4]), isTrue);
    });

    test('verify rejects a mismatch at any byte or a wrong length', () {
      expect(TestKDF().verify([9, 2, 2], [8, 4]), isFalse);
      expect(TestKDF().verify([2, 9, 2], [8, 4]), isFalse);
      expect(TestKDF().verify([2, 2, 9], [8, 4]), isFalse);
      expect(TestKDF().verify([2, 2], [8, 4]), isFalse);
      expect(TestKDF().verify([2, 2, 2, 2], [8, 4]), isFalse);
    });

    test('verify rejects a value outside 0..255 whose low bits match', () {
      // The derived key is [2, 2, 2]. On the web `^` keeps only the low 32
      // bits, so 2^32 + 2 compared with `^` read as 2.
      expect(TestKDF().verify([0x100000002, 2, 2], [8, 4]), isFalse);
      expect(TestKDF().verify([2, 2, 0x100000002], [8, 4]), isFalse);
      expect(TestKDF().verify([0x102, 2, 2], [8, 4]), isFalse);
      expect(TestKDF().verify([-254, 2, 2], [8, 4]), isFalse);
    });

    test('verify reads every byte when the first byte differs', () {
      // Constant time: an early exit would read only the first byte.
      final key = CountingList([9, 2, 2]);
      expect(TestKDF().verify(key, [8, 4]), isFalse);
      expect(key.reads, 3);
    });
  });
}
