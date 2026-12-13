// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/src/algorithms/hmac.dart' show HMACSink;
import 'package:test/test.dart';

// No byte is zero, so every buffer and state word a hash touches is non-zero
// before dispose. 300 bytes leave a partial block for every block length.
final _input = Uint8List.fromList(List.generate(300, (i) => 1 + i % 251));
final _key = Uint8List.fromList(List.generate(32, (i) => 0x80 | i));

final _sinks = <String, HashDigestSink Function()>{
  'MD2': md2.createSink,
  'MD4': md4.createSink,
  'MD5': md5.createSink,
  'SHA-1': sha1.createSink,
  'SHA-224': sha224.createSink,
  'SHA-256': sha256.createSink,
  'SHA-384': sha384.createSink,
  'SHA-512': sha512.createSink,
  'SHA-512/224': sha512t224.createSink,
  'SHA3-256': sha3_256.createSink,
  'Keccak-512': keccak512.createSink,
  'SHAKE-128': shake128_256.createSink,
  'BLAKE2b': blake2b512.createSink,
  'BLAKE2s': blake2s256.createSink,
  'BLAKE3': blake3.createSink,
  'RIPEMD-128': ripemd128.createSink,
  'RIPEMD-160': ripemd160.createSink,
  'RIPEMD-256': ripemd256.createSink,
  'RIPEMD-320': ripemd320.createSink,
  'SM3': sm3.createSink,
  'Streebog-256': streebog256.createSink,
  'Streebog-512': streebog512.createSink,
  'Whirlpool': whirlpool.createSink,
  'XXH32': xxh32.createSink,
  'XXH64': xxh64.createSink,
  'XXH3': xxh3.createSink,
  'XXH128': xxh128.createSink,
  'Rapidhash': rapidhash.createSink,
  'CRC16': crc16.createSink,
  'CRC32': crc32.createSink,
  'CRC64': crc64.createSink,
  'Adler-32': adler32.createSink,
  'HMAC/SHA-256': () => sha256.hmac.by(_key).createSink(),
  'HMAC/SHA3-256': () => sha3_256.hmac.by(_key).createSink(),
  'BLAKE2b MAC': () => blake2b512.mac.by(_key).createSink(),
  'BLAKE2s MAC': () => blake2s256.mac.by(_key).createSink(),
  'BLAKE3 MAC': () => blake3.mac.by(_key).createSink(),
  'Poly1305': () => poly1305.by(_key).createSink(),
};

void _expectZero(List<int> list, String what) {
  expect(list.every((x) => x == 0), isTrue, reason: '$what is not zeroed');
}

void _expectUnusable(HashDigestSink sink) {
  final disposed = throwsA(isA<StateError>()
      .having((e) => e.message, 'message', 'The sink is disposed'));
  expect(() => sink.add([1]), disposed);
  expect(() => sink.digest(), disposed);
  expect(() => sink.close(), disposed);
  expect(() => sink.reset(), disposed);
  expect(sink.closed, isTrue);
}

void main() {
  group('dispose', () {
    for (final entry in _sinks.entries) {
      test('${entry.key}: zeroes the sink and makes it unusable', () {
        final expected = (entry.value()..add(_input)).digest().bytes;
        final sink = entry.value()..add(_input);
        final digest = sink.digest();
        sink.reset();
        sink.add(_input);
        sink.dispose();

        expect(digest.bytes, equals(expected), reason: 'digest changed');
        if (sink is BlockHashSink) {
          _expectZero(sink.buffer, 'buffer');
          expect(sink.pos, 0);
          expect(sink.messageLength, 0);
        }
        if (sink is ChainingStateSink) {
          _expectZero((sink as ChainingStateSink).state, 'state');
        }
        if (sink is HMACSink) {
          _expectZero(sink.innerKey, 'innerKey');
          _expectZero(sink.outerKey, 'outerKey');
        }
        _expectUnusable(sink);
        sink.dispose(); // again: no error
        _expectUnusable(sink);
      });
    }

    test('an open sink that never made a digest', () {
      final sink = sha256.createSink()..add(_input);
      sink.dispose();
      _expectZero(sink.buffer, 'buffer');
      _expectZero((sink as ChainingStateSink).state, 'state');
      _expectUnusable(sink);
    });

    test('HMAC with a key longer than a block', () {
      final key = Uint8List.fromList(List.generate(131, (i) => 0xAA));
      // RFC 4231, test case 6
      final sink = sha256.hmac.by(key).createSink()
        ..add(
            'Test Using Larger Than Block-Size Key - Hash Key First'.codeUnits);
      expect(
        sink.digest().hex(),
        '60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54',
      );
      sink.dispose();
      _expectZero(sink.innerKey, 'innerKey');
      _expectZero(sink.outerKey, 'outerKey');
      _expectUnusable(sink);
    });
  });

  group('MAC one-shot calls dispose their sink', () {
    test('convert, sign, string', () {
      final mac = _RecordingMAC(_key);
      final tag = mac.convert(_input);
      expect(mac.sign(_input).bytes, equals(tag.bytes));
      expect(mac.string('abc').bytes,
          equals(sha256.hmac.by(_key).convert('abc'.codeUnits).bytes));
      expect(tag.bytes, equals(sha256.hmac.by(_key).convert(_input).bytes));
      mac.expectAllDisposed(3);
    });

    test('verify zeroes the tag it computed', () {
      final mac = _RecordingMAC(_key);
      final tag = sha256.hmac.by(_key).convert(_input).bytes;
      expect(mac.verify(tag, _input), isTrue);
      expect(mac.verify(Uint8List(32), _input), isFalse);
      mac.expectAllDisposed(2);
      for (final out in mac.outputs) {
        _expectZero(out, 'computed tag');
      }
    });

    test('bind, stringStream and byteStream', () async {
      final mac = _RecordingMAC(_key);
      final expected = sha256.hmac.by(_key).convert(_input).bytes;
      final chunks = [_input.sublist(0, 100), _input.sublist(100)];
      expect((await mac.bind(Stream.fromIterable(chunks)).single).bytes,
          equals(expected));
      expect((await mac.byteStream(Stream.fromIterable(_input), 64)).bytes,
          equals(expected));
      expect((await mac.byteStream(Stream.fromIterable(_input))).bytes,
          equals(expected));
      expect((await mac.stringStream(Stream.fromIterable(['a', 'bc']))).bytes,
          equals(sha256.hmac.by(_key).convert('abc'.codeUnits).bytes));
      mac.expectAllDisposed(4);
    });

    test('a stream error still disposes the sink', () async {
      final mac = _RecordingMAC(_key);
      final failing = Stream<List<int>>.error(StateError('read failed'));
      await expectLater(mac.bind(failing).single, throwsStateError);
      await expectLater(
          mac.byteStream(Stream<int>.error(StateError('read failed'))),
          throwsStateError);
      mac.expectAllDisposed(2);
    });
  });

  group('KDFs zero what they leave behind', () {
    test('PBKDF2: every U_j and the HMAC sink', () {
      // RFC 6070, test case 2, with HMAC/SHA-1 replaced by a recording MAC
      // over HMAC/SHA-256: compared with plain PBKDF2/HMAC/SHA-256.
      for (final iterations in [1, 2, 3]) {
        final mac = _RecordingMACHash();
        final password = 'password'.codeUnits;
        final salt = 'salt'.codeUnits;
        final result = PBKDF2(mac, iterations, salt: salt, keyLength: 40)
            .convert(password);
        expect(
          result.bytes,
          equals(PBKDF2(sha256.hmac, iterations, salt: salt, keyLength: 40)
              .convert(password)
              .bytes),
        );
        mac.expectAllDisposed(1);
        for (final out in mac.outputs) {
          _expectZero(out, 'U_j');
        }
      }
    });

    test('HKDF: the PRK, every T(i) and every sink', () {
      final mac = _RecordingMACHash();
      final ikm = List.filled(22, 0x0b);
      final salt = List.generate(13, (i) => i);
      final info = List.generate(10, (i) => 0xf0 + i);
      final hkdf = HKDF(mac, salt: salt, info: info, keyLength: 42);
      mac.sinks.clear(); // the factory's, keyed by nothing, to read a length
      final okm = hkdf.convert(ikm);
      // RFC 5869, test case 1
      expect(
        okm.hex(),
        '3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
        '34007208d5b887185865',
      );
      mac.expectAllDisposed(2);
      for (final out in mac.outputs) {
        _expectZero(out, 'PRK or T(i)');
      }
    });
  });
}

/// HMAC/SHA-256 whose sinks record each tag they make and whether they
/// were disposed.
final class _RecordingMACHash extends MACHash<_RecordingSink> {
  final sinks = <_RecordingSink>[];
  final outputs = <Uint8List>[];

  @override
  String get name => 'Recording';

  @override
  MACHashBase<_RecordingSink> by(List<int> key) => _RecordingMAC(key, this);

  void expectAllDisposed(int count) {
    expect(sinks, hasLength(count));
    for (final sink in sinks) {
      expect(sink.disposed, isTrue, reason: 'a sink was not disposed');
    }
  }
}

final class _RecordingMAC extends HashBase<_RecordingSink>
    with MACHashBase<_RecordingSink> {
  final List<int> key;
  final _RecordingMACHash record;

  _RecordingMAC(this.key, [_RecordingMACHash? record])
      : record = record ?? _RecordingMACHash();

  List<Uint8List> get outputs => record.outputs;

  void expectAllDisposed(int count) => record.expectAllDisposed(count);

  @override
  String get name => 'Recording';

  @override
  _RecordingSink createSink() {
    final sink = _RecordingSink(sha256.hmac.by(key).createSink(), record);
    record.sinks.add(sink);
    return sink;
  }
}

final class _RecordingSink extends MACSinkBase {
  final HashDigestSink inner;
  final _RecordingMACHash record;
  bool disposed = false;

  _RecordingSink(this.inner, this.record);

  @override
  int get hashLength => inner.hashLength;

  @override
  void reset() {
    super.reset();
    inner.reset();
  }

  @override
  void $process(List<int> chunk, int start, int end) =>
      inner.$process(chunk, start, end);

  @override
  Uint8List $finalize() {
    final out = inner.$finalize();
    record.outputs.add(out);
    return out;
  }

  @override
  void dispose() {
    disposed = true;
    inner.dispose();
    super.dispose();
  }
}
