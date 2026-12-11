// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';
import 'package:test/test.dart';

import '../utils.dart';
import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

// Concrete implementation for testing purposes
class TestBlockHashSink extends BlockHashSink {
  TestBlockHashSink(super.blockLength, [int? bufferLength])
      : super(bufferLength: bufferLength);

  @override
  int hashLength = 8;

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    //
  }

  @override
  Uint8List $finalize() {
    return buffer;
  }
}

void main() {
  group('BlockHashSink', () {
    test('Invalid block size', () {
      expect(
        () => TestBlockHashSink(0),
        throwsWith<AssertionError>(
            contains('The block length must be at least 1')),
      );
      expect(
        () => TestBlockHashSink(-1),
        throwsWith<AssertionError>(
            contains('The block length must be at least 1')),
      );
      expect(
        () => TestBlockHashSink(-10),
        throwsWith<AssertionError>(
            contains('The block length must be at least 1')),
      );
    });

    test('Invalid buffer size', () {
      TestBlockHashSink(1, 0);
      expect(
        () => TestBlockHashSink(10, -1),
        throwsWith<AssertionError>(
            contains('The buffer length must not be negative')),
      );
      expect(
        () => TestBlockHashSink(10, -100),
        throwsWith<AssertionError>(
            contains('The buffer length must not be negative')),
      );
    });

    test('Initial state', () {
      final sink = TestBlockHashSink(16);
      expect(sink.closed, isFalse);
      expect(sink.messageLength, equals(0));
      expect(sink.pos, equals(0));
    });

    test('Reset method', () {
      final sink = TestBlockHashSink(16);
      sink.add([1, 2, 3]);
      sink.reset();
      expect(sink.closed, isFalse);
      expect(sink.messageLength, equals(0));
      expect(sink.pos, equals(0));
    });

    test('Add and process data', () {
      final sink = TestBlockHashSink(16);
      sink.add([1, 2, 3, 4, 5]);
      expect(sink.messageLength, equals(5));
      expect(sink.pos, equals(5));
    });

    test('Digest after close', () {
      final sink = TestBlockHashSink(16);
      sink.add([1, 2, 3, 4, 5]);
      final digest = sink.digest();
      expect(sink.closed, isTrue);
      expect(digest.bytes.isNotEmpty, isTrue);
    });

    test('Throws error if adding data after close', () {
      final sink = TestBlockHashSink(16);
      sink.add([1, 2, 3, 4, 5]);
      sink.close();
      expect(
          () => sink.add([6, 7, 8]),
          throwsWith<StateError>(
              'Bad state: The message-digest is already closed'));
    });

    test('Buffer processing', () {
      final sink = TestBlockHashSink(16);
      final data = List<int>.filled(32, 1); // Two full blocks
      sink.add(data);
      expect(sink.messageLength, equals(32));
      expect(sink.pos, equals(0)); // Should be 0 after processing full blocks
    });
  });

  // The final block ends with the message length in bits, as a 64-bit number
  // (MD4 and MD5: RFC 1320, RFC 1321; RIPEMD; SHA: FIPS 180-4 section 5.1),
  // or a 128-bit one for SHA-384 and SHA-512. Lengths from 2^29 bytes have
  // more than 32 bits, which dart2js once dropped. The sink only reads
  // `messageLength`, so a large one is set instead of hashed. SM3 swaps its
  // buffer in place, so its test is a digest in sm3_test.dart.
  group('the message length is exact on every platform', () {
    // message length in bytes => the bits as 64-bit big-endian hex
    const lengths = {
      0x20000003: '0000000100000018', // 2^29 + 3
      0x10000000003: '0000080000000018', // 2^40 + 3
      0x1FFFFFFFFFFFFF: '00fffffffffffff8', // 2^53 - 1
    };
    String le(String be) => [
          for (int i = be.length - 2; i >= 0; i -= 2) be.substring(i, i + 2)
        ].join();

    // name => (algorithm, offset of the length field, big-endian, field bytes)
    final algorithms = {
      'MD4': (md4, 56, false, 8),
      'MD5': (md5, 56, false, 8),
      'RIPEMD-128': (ripemd128, 56, false, 8),
      'RIPEMD-160': (ripemd160, 56, false, 8),
      'RIPEMD-256': (ripemd256, 56, false, 8),
      'RIPEMD-320': (ripemd320, 56, false, 8),
      'SHA-1': (sha1, 56, true, 8),
      'SHA-224': (sha224, 56, true, 8),
      'SHA-256': (sha256, 56, true, 8),
      'SHA-384': (sha384, 112, true, 16),
      'SHA-512': (sha512, 112, true, 16),
      'SHA-512/224': (sha512t224, 112, true, 16),
      'SHA-512/256': (sha512t256, 112, true, 16),
    };

    algorithms.forEach((name, a) {
      final (algo, offset, bigEndian, size) = a;
      test(name, () {
        lengths.forEach((length, bits) {
          final sink = algo.createSink();
          sink.add([0x61, 0x62, 0x63]);
          sink.messageLength = length;
          sink.digest();
          final field = bigEndian
              ? bits.padLeft(size * 2, '0')
              : le(bits).padRight(size * 2, '0');
          expect(toHex(sink.buffer.sublist(offset, offset + size)), field,
              reason: '$length');
        });
      });
    });
  });
}
