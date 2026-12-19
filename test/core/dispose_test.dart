// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:collection';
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

    test('verify zeroes the computed tag when comparison throws', () {
      final mac = _RecordingMACHash();
      final tag = _UnreadableList(32);
      expect(() => mac.verify(_key, tag, _input), throwsA(same(tag.error)));
      _expectZero(mac.outputs.single, 'computed tag');
      mac.expectAllDisposed(1);
      mac.expectInstancesDisposed(1);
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
    test('verify zeroes the derived key when comparison throws', () {
      final kdf = _RecordingKDF();
      final key = _UnreadableList(kdf.derivedKeyLength);
      expect(() => kdf.verify(key, _input), throwsA(same(key.error)));
      _expectZero(kdf.output, 'derived key');
    });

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
        mac.expectInstancesDisposed(1);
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
      mac.macs.clear();
      final okm = hkdf.convert(ikm);
      // RFC 5869, test case 1
      expect(
        okm.hex(),
        '3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'
        '34007208d5b887185865',
      );
      mac.expectAllDisposed(2);
      mac.expectInstancesDisposed(2);
      for (final out in mac.outputs) {
        _expectZero(out, 'PRK or T(i)');
      }
    });
  });

  group('instances copy the key and dispose the copy', () {
    final keyDisposed = throwsA(isA<StateError>()
        .having((e) => e.message, 'message', 'The key is disposed'));

    final macs = <String, MACHashBase Function(List<int> key)>{
      'HMAC/SHA-256': (k) => sha256.hmac.by(k),
      'HMAC/SHA3-256': (k) => sha3_256.hmac.by(k),
      'BLAKE2b MAC': (k) => blake2b512.mac.by(k),
      'BLAKE2s MAC': (k) => blake2s256.mac.by(k),
      'BLAKE3 MAC': (k) => blake3.mac.by(k),
      'BLAKE3 MAC of(64)': (k) => (blake3.mac.by(k) as Blake3).of(64),
      'Poly1305': (k) => poly1305.by(k),
      'Poly1305 pair': (k) => poly1305.pair(k.sublist(0, 16), k.sublist(16)),
      'byString': (k) => sha256.hmac.byString(String.fromCharCodes(k)),
    };

    for (final entry in macs.entries) {
      test('${entry.key}: keeps its own copy and dispose zeroes it', () {
        final key = Uint8List.fromList(_key);
        final mac = entry.value(key);
        final expected = mac.convert(_input).bytes;
        key[0] ^= 0xFF; // the caller changes its own key
        final keyAfter = Uint8List.fromList(key);
        expect(mac.convert(_input).bytes, equals(expected));

        final sink = mac.createSink()..add(_input);
        mac.dispose();
        expect(key, equals(keyAfter), reason: "the caller's key changed");
        // A sink made before keeps working, through a reset too.
        expect(sink.digest().bytes, equals(expected));
        sink.reset();
        sink.add(_input);
        expect(sink.digest().bytes, equals(expected));
        sink.dispose();

        expect(() => mac.convert(_input), keyDisposed);
        expect(() => mac.sign(_input), keyDisposed);
        expect(() => mac.verify(expected, _input), keyDisposed);
        expect(() => mac.createSink(), keyDisposed);
        mac.dispose(); // again: no error
        expect(() => mac.createSink(), keyDisposed);
      });
    }

    test('Poly1305: dispose zeroes the keypair copy', () {
      final mac = poly1305.by(_key) as Poly1305;
      final copy = mac.keypair;
      expect(identical(copy, _key), isFalse);
      mac.dispose();
      _expectZero(copy, 'keypair copy');
      expect(_key, isNot(everyElement(0)));
    });

    test('BLAKE3: of() gets its own copy of the key', () {
      final mac = blake3.mac.by(_key) as Blake3;
      final longer = mac.of(64);
      final expected = longer.convert(_input).bytes;
      mac.dispose();
      expect(longer.convert(_input).bytes, equals(expected));
      expect(() => mac.of(64), keyDisposed);
    });

    test('an instance without a copy of a key is not changed', () {
      final key = Uint8List.fromList(_key);
      final poly = Poly1305(key);
      final tag = poly.convert(_input).bytes;
      poly.dispose();
      expect(key, equals(_key));
      expect(poly.convert(_input).bytes, equals(tag));

      final digest = blake2b512.convert(_input).bytes;
      blake2b512.dispose();
      blake3.dispose();
      expect(blake2b512.convert(_input).bytes, equals(digest));
      expect(blake3.convert(_input).bytes, isNotEmpty);
    });

    test('MACHash.sign and verify dispose the instance they make', () {
      final hash = _RecordingMACHash();
      final tag = hash.sign(_key, _input);
      expect(tag.bytes, equals(sha256.hmac.by(_key).convert(_input).bytes));
      expect(hash.verify(_key, tag.bytes, _input), isTrue);
      expect(hash.verify(_key, Uint8List(32), _input), isFalse);
      hash.expectInstancesDisposed(3);
    });

    test('byString zeroes the encoded key once it is copied', () {
      for (final encoding in [Codecs.utf8, Codecs.latin1, Codecs.utf16]) {
        final hash = _KeepingMACHash();
        final mac = hash.byString('pässword', encoding);
        expect(hash.seen, isNotEmpty, reason: '$encoding');
        expect(hash.seen, everyElement(0), reason: '$encoding');
        expect(
          mac.convert(_input).bytes,
          equals(sha256.hmac
              .by(encoding.encode('pässword'))
              .convert(_input)
              .bytes),
          reason: '$encoding',
        );
      }
    });

    test('HOTP: keeps its own copies and dispose zeroes them', () {
      // RFC 4226, appendix D: count 1 gives 287082.
      final secret = Uint8List.fromList('12345678901234567890'.codeUnits);
      final counter = Uint8List(8)..[7] = 1;
      final hotp = HOTP(secret, counter: counter);
      expect(hotp.value(), 287082);
      secret[0] ^= 0xFF;
      final secretAfter = Uint8List.fromList(secret);
      expect(hotp.value(), 287082);

      final copy = hotp.secret;
      hotp.dispose();
      _expectZero(copy, 'secret copy');
      expect(secret, equals(secretAfter), reason: "the caller's secret");
      expect(() => hotp.value(), keyDisposed);
      expect(() => hotp.secret, keyDisposed);
      expect(() => hotp.uri, keyDisposed);
      hotp.dispose(); // again: no error
    });

    test('TOTP: dispose zeroes the secret and closes the stream', () async {
      final secret = Uint8List.fromList('12345678901234567890'.codeUnits);
      final totp = TOTP(secret, period: const Duration(milliseconds: 1));
      final done = Completer<void>();
      totp.stream.listen((_) {}, onDone: done.complete);
      final copy = totp.secret;
      totp.dispose();
      await done.future;
      _expectZero(copy, 'secret copy');
      expect(secret, isNot(everyElement(0)));
      expect(() => totp.value(), keyDisposed);
      expect(() => totp.verify(0), keyDisposed);
      // A timer left running would call value() and fail this test.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      totp.dispose(); // again: no error
    });

    test('Argon2: keeps its own copy of the key and dispose zeroes it', () {
      final key = Uint8List.fromList('random key'.codeUnits);
      final argon2 = Argon2.fromSecurity(
        Argon2Security.test,
        hashLength: 16,
        salt: 'some salt'.codeUnits,
        key: key,
      );
      // The same known answer as argon2_test.dart's "with key".
      const matcher = '4ad0d2f98a6e7f6e3e99c520d1813c07';
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
      key[0] ^= 0xFF;
      final digest = argon2.convert('password'.codeUnits);
      expect(digest.hex(), matcher);

      final copy = argon2.key!;
      argon2.dispose();
      _expectZero(copy, 'key copy');
      expect(key[0], 'r'.codeUnitAt(0) ^ 0xFF, reason: "the caller's key");
      expect(digest.hex(), matcher);
      expect(digest.encoded(), startsWith(r'$argon2id$'));
      expect(() => argon2.convert('password'.codeUnits), keyDisposed);
      expect(
          () => argon2.verify(digest.bytes, 'password'.codeUnits), keyDisposed);
      expect(() => argon2.key, keyDisposed);
      argon2.dispose(); // again: no error
    });

    // A password read before the key throws is left in a hash buffer.
    test('Argon2 with a disposed key throws before reading the password', () {
      final argon2 = Argon2.fromSecurity(
        Argon2Security.test,
        hashLength: 16,
        salt: 'some salt'.codeUnits,
        key: 'random key'.codeUnits,
      );
      argon2.dispose();
      final password = _WatchedList('password'.codeUnits);
      expect(() => argon2.convert(password), keyDisposed);
      expect(password.read, isFalse);
    });

    test('Argon2 without a key is not changed by dispose', () {
      final argon2 = Argon2.fromSecurity(Argon2Security.test,
          hashLength: 16, salt: 'some salt'.codeUnits);
      final expected = argon2.convert('password'.codeUnits).hex();
      argon2.dispose();
      expect(argon2.key, isNull);
      expect(argon2.convert('password'.codeUnits).hex(), expected);
    });

    test('argon2id with a key disposes the instance it makes', () {
      final key = Uint8List.fromList('random key'.codeUnits);
      final digest = argon2id('password'.codeUnits, 'some salt'.codeUnits,
          key: key, hashLength: 16, security: Argon2Security.test);
      expect(digest.hex(), '4ad0d2f98a6e7f6e3e99c520d1813c07');
      expect(key, equals('random key'.codeUnits));
      expect(() => digest.ctx.key, keyDisposed);
      expect(digest.encoded(), startsWith(r'$argon2id$'));
    });
  });
}

/// Length checks succeed, but comparing bytes throws.
final class _UnreadableList extends UnmodifiableListView<int> {
  final error = StateError('read failed');

  _UnreadableList(int length) : super(List<int>.filled(length, 0));

  @override
  int operator [](int index) => throw error;
}

/// Keeps a reference to the temporary key so we can check its cleanup.
final class _RecordingKDF extends KeyDerivatorBase {
  late final Uint8List output;

  @override
  String get name => 'Recording';

  @override
  int get derivedKeyLength => 3;

  @override
  HashDigest convert(List<int> password) {
    output = Uint8List.fromList([1, 2, 3]);
    return HashDigest(output);
  }
}

/// A fixed list that records whether anything read its length or values.
final class _WatchedList extends ListBase<int> {
  final List<int> _values;
  bool read = false;

  _WatchedList(this._values);

  @override
  int get length {
    read = true;
    return _values.length;
  }

  @override
  set length(int value) => throw UnsupportedError('fixed length');

  @override
  int operator [](int index) {
    read = true;
    return _values[index];
  }

  @override
  void operator []=(int index, int value) => throw UnsupportedError('fixed');
}

/// HMAC/SHA-256 whose sinks record each tag they make and whether they
/// were disposed.
final class _RecordingMACHash extends MACHash<_RecordingSink> {
  final sinks = <_RecordingSink>[];
  final outputs = <Uint8List>[];
  final macs = <_RecordingMAC>[];

  @override
  String get name => 'Recording';

  @override
  MACHashBase<_RecordingSink> by(List<int> key) {
    final mac = _RecordingMAC(key, this);
    macs.add(mac);
    return mac;
  }

  void expectAllDisposed(int count) {
    expect(sinks, hasLength(count));
    for (final sink in sinks) {
      expect(sink.disposed, isTrue, reason: 'a sink was not disposed');
    }
  }

  void expectInstancesDisposed(int count) {
    expect(macs, hasLength(count));
    for (final mac in macs) {
      expect(mac.disposed, isTrue, reason: 'an instance was not disposed');
    }
  }
}

/// A [MACHash] over HMAC/SHA-256 that keeps the key list `by` was given.
final class _KeepingMACHash extends MACHash<HMACSink<BlockHashBase>> {
  List<int>? seen;

  @override
  String get name => 'Keeping';

  @override
  MACHashBase<HMACSink<BlockHashBase>> by(List<int> key) {
    seen = key;
    return sha256.hmac.by(key);
  }
}

final class _RecordingMAC extends HashBase<_RecordingSink>
    with MACHashBase<_RecordingSink> {
  final List<int> key;
  final _RecordingMACHash record;
  bool disposed = false;

  _RecordingMAC(this.key, [_RecordingMACHash? record])
      : record = record ?? _RecordingMACHash();

  List<Uint8List> get outputs => record.outputs;

  @override
  void dispose() => disposed = true;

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
