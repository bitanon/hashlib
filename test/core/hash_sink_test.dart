// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import '../utils.dart';

// Concrete implementation for testing purposes
class TestHashDigestSink extends HashDigestSink {
  final List<int> _data = [];

  @override
  int get hashLength => 16;

  @override
  void $process(List<int> data, int start, int end) {
    _data.addAll(data.sublist(start, end));
  }

  @override
  Uint8List $finalize() {
    int hash = _data.fold(0, (prev, elem) => prev ^ elem);
    final result = List.filled(hashLength, hash);
    return Uint8List.fromList(result);
  }
}

class TestHashBase extends HashBase {
  @override
  String get name => 'TestHash';

  @override
  HashDigestSink createSink() => TestHashDigestSink();
}

void main() {
  group('HashBase', () {
    test('convert method', () {
      final hashBase = TestHashBase();
      final digest = hashBase.convert([1, 2, 3, 4]);
      expect(digest.bytes, equals(List.filled(16, 1 ^ 2 ^ 3 ^ 4)));
    });
    test('string method with default encoding', () {
      final hash = TestHashBase();
      final digest = hash.string('test');
      expect(digest.bytes,
          equals(List.filled(16, 'test'.codeUnits.reduce((a, b) => a ^ b))));
    });

    test('string method with custom encoding', () {
      final hash = TestHashBase();
      final digest = hash.string('test', Codecs.utf8);
      expect(digest.bytes,
          equals(List.filled(16, utf8.encode('test').reduce((a, b) => a ^ b))));
    });

    test('bind method', () async {
      final hash = TestHashBase();
      final stream = Stream.fromIterable([
        [1, 2, 3],
        [4, 5, 6]
      ]);
      final digest = await hash.bind(stream).first;
      expect(digest.bytes, equals(List.filled(16, 1 ^ 2 ^ 3 ^ 4 ^ 5 ^ 6)));
    });

    test('byteStream method', () async {
      final hash = TestHashBase();
      final stream = Stream.fromIterable([1, 2, 3, 4, 5, 6]);
      final digest = await hash.byteStream(stream, 4);
      expect(digest.bytes, equals(List.filled(16, 1 ^ 2 ^ 3 ^ 4 ^ 5 ^ 6)));
    });

    test('stringStream method with default encoding', () async {
      final hash = TestHashBase();
      final stream = Stream.fromIterable(['hello', 'world']);
      final digest = await hash.stringStream(stream);
      expect(
          digest.bytes,
          equals(
              List.filled(16, 'helloworld'.codeUnits.reduce((a, b) => a ^ b))));
    });

    test('stringStream method with custom encoding', () async {
      final hash = TestHashBase();
      final stream = Stream.fromIterable(['hello', 'world']);
      final digest = await hash.stringStream(stream, Codecs.utf8);
      expect(
          digest.bytes,
          equals(List.filled(
              16, utf8.encode('helloworld').reduce((a, b) => a ^ b))));
    });

    test('stringStream with UTF-16 and UTF-32 matches the whole encoding', () {
      // One byte order mark, and a surrogate pair split between two strings.
      const text = 'hé\u{1F600}llo';
      for (final encoding in [Codecs.utf16, Codecs.utf16be, Codecs.utf32]) {
        final chunks = Stream.fromIterable(['hé\uD83D', '\uDE00llo']);
        expect(sha256.stringStream(chunks, encoding).then((d) => d.hex()),
            completion(sha256.convert(encoding.encode(text)).hex()),
            reason: encoding.name);
      }
    });

    test('cast throws error', () {
      final hashBase = TestHashBase();
      expect(
          () => hashBase.cast(),
          throwsWith<UnsupportedError>(
              'Unsupported operation: The transformer do not support casting'));
    });
  });

  group('HashDigestSink.add range', () {
    final data = List<int>.generate(100, (i) => i);
    final algos = <HashBase>[
      md5,
      sha256,
      sha512,
      sha3_256,
      blake2b512,
      blake2s256,
      blake3,
      crc32,
      adler32,
      xxh32,
      xxh64,
      xxh3,
      rapidhash,
    ];
    for (final algo in algos) {
      // An end before the start used to lower the message length, so the
      // digest came out wrong without an error.
      test('${algo.name}: an invalid range throws and changes nothing', () {
        final sink = algo.createSink()..add(data, 0, 10);
        for (final (start, end, message) in [
          (-1, 5, '(start): Invalid value: Not in inclusive range 0..100: -1'),
          (5, 4, '(end): Invalid value: Not in inclusive range 5..100: 4'),
          (0, 101, '(end): Invalid value: Not in inclusive range 0..100: 101'),
          (
            101,
            null,
            '(start): Invalid value: Not in inclusive range 0..100: 101'
          ),
        ]) {
          expect(() => sink.add(data, start, end),
              throwsWith<RangeError>('RangeError $message'),
              reason: '$start, $end');
        }
        sink
          ..add(data, 100)
          ..add(data, 5, 5)
          ..add(data, 10);
        expect(sink.digest().hex(), algo.convert(data).hex());
      });
    }
  });
}
