// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/hmac.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  group('HMAC properties', () {
    test("name", () {
      final key = "key";
      expect(md5.hmac.byString(key).name, 'MD5/HMAC');
      expect(sha1.hmac.byString(key).name, 'SHA1/HMAC');
      expect(sha256.hmac.byString(key).name, 'SHA-256/HMAC');
    });

    // HMAC, PBKDF2 and HKDF take only a BlockHashBase, so a hash outside it
    // has no `.hmac`, `.pbkdf2` or `.hkdf`, and `HMAC(xxh64)` does not compile.
    test("a non-cryptographic hash is not a BlockHashBase", () {
      final fast = <HashBase>[xxh32, xxh64, xxh3, xxh128, rapidhash];
      for (final algo in fast) {
        expect(algo, isNot(isA<BlockHashBase>()), reason: algo.name);
      }
    });
  });

  group('HMAC known answers', () {
    test('a string key and message are UTF-8 by default', () {
      // Python: hmac.new('ł'.encode(), 'ł'.encode(), sha256).hexdigest()
      expect(sha256.hmac.byString('ł').string('ł').hex(),
          'fbbb75a9170d1e52e32bda03363a95b63625508d4279d16169dd3151a558d8d5');
    });

    test("with MD5", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected = "80070713463e7749b90c2dc24911e275";
      final actual = md5.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
      expect(md5.hmac.byString(key, Codecs.utf8).string(msg).hex(), expected);
    });

    test('string with another encoding hashes the bytes it gives', () {
      // 'ö' is 0xF6 in Latin-1; the value is from Python's hmac module.
      final mac = md5.hmac.byString('key');
      expect(
          mac
              .string(
                  'The quick brown fox jumps over the lazy dög', Codecs.latin1)
              .hex(),
          '60b6f57dac3dd9e323f9809d32304c21');
    });

    test('byString with an encoding uses the bytes it gives', () {
      final msg = 'The quick brown fox jumps over the lazy dog'.codeUnits;
      expect(md5.hmac.byString('kéy', Codecs.latin1).convert(msg).hex(),
          md5.hmac.by([0x6B, 0xE9, 0x79]).convert(msg).hex());
      expect(md5.hmac.byString('kéy', Codecs.utf16le).convert(msg).hex(),
          md5.hmac.by([0x6B, 0, 0xE9, 0, 0x79, 0]).convert(msg).hex());
    });

    test('an encoding error names the position, not the key', () {
      expect(
          () => md5.hmac.byString('kłey', Codecs.latin1),
          throwsWith<FormatException>(
              'FormatException: Invalid character at 1'));
    });

    test("with SHA-1", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected = "de7c9b85b8b78aa6bc8a7a36f70a90701c9db4d9";
      final actual = sha1.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-224", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "88ff8b54675d39b8f72322e65ff945c52d96379988ada25639747e69";
      final actual = sha224.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-256", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8";
      final actual = sha256.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-384", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected = "d7f4727e2c0b39ae0f1e40cc96f60242d5b7801841cea6"
          "fc592c5d3e1ae50700582a96cf35e1e554995fe4e03381c237";
      final actual = sha384.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-512", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "b42af09057bac1e2d41708e48a902e09b5ff7f12ab428a4fe86653c73dd248fb"
          "82f948a549f7b791a5b41915ee4d1ec3935357e4e2317250d0372afa2ebeeb3a";
      final actual = sha512.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-512/224", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "a1afb4f708cb63570639195121785ada3dc615989cc3c73f38e306a3";
      final actual = sha512t224.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA-512/256", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "7fb65e03577da9151a1016e9c2e514d4d48842857f13927f348588173dca6d89";
      final actual = sha512t256.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA3-224", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "ff6fa8447ce10fb1efdccfe62caf8b640fe46c4fb1007912bf85100f";
      final actual = sha3_224.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA3-256", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "8c6e0683409427f8931711b10ca92a506eb1fafa48fadd66d76126f47ac2c333";
      final actual = sha3_256.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA3-384", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected = "aa739ad9fcdf9be4a04f06680ade7a1bd1e01a0af6"
          "4accb04366234cf9f6934a0f8589772f857681fcde8acc256091a2";
      final actual = sha3_384.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });

    test("with SHA3-512", () {
      final key = "key";
      final msg = "The quick brown fox jumps over the lazy dog";
      final expected =
          "237a35049c40b3ef5ddd960b3dc893d8284953b9a4756611b1b61bffcf53edd979"
          "f93547db714b06ef0a692062c609b70208ab8d4a280ceee40ed8100f293063";
      final actual = sha3_512.hmac.byString(key).string(msg).hex();
      expect(actual, expected);
    });
  });

  // Expected values from Python `hmac.new(key, msg, name).hexdigest()`;
  // the inputs are test cases 2 and 6 of RFC 2202 and RFC 4231.
  group('HMAC a sink keeps its key across resets', () {
    final keys = [
      utf8.encode('Jefe'),
      List<int>.filled(131, 0xAA),
    ];
    final messages = [
      utf8.encode('what do ya want for nothing?'),
      utf8.encode('Test Using Larger Than Block-Size Key - Hash Key First'),
    ];
    final expected = <BlockHashBase, List<String>>{
      md4: [
        'be192c588a8e914d8a59b474a828128f',
        '9b425b17dca842189afa6d9a95b00a18',
      ],
      md5: [
        '750c783e6ab0b503eaa86e310a5db738',
        'bfecaf4efff90a3a668f3922fec3762d',
      ],
      sha1: [
        'effcdf6ae5eb2fa2d27416d5f184df9c259a7c79',
        '90d0dace1c1bdc957339307803160335bde6df2b',
      ],
      sha224: [
        'a30e01098bc6dbbf45690f3a7e9e6d0f8bbea2a39e6148008fd05e44',
        '95e9a0db962095adaebe9b2d6f0dbce2d499f112f2d2b7273fa6870e',
      ],
      sha256: [
        '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
        '60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54',
      ],
      sha384: [
        'af45d2e376484031617f78d2b58a6b1b9c7ef464f5a01b47e42ec3736322445e'
            '8e2240ca5e69e2c78b3239ecfab21649',
        '4ece084485813e9088d2c63a041bc5b44f9ef1012a2b588f3cd11f05033ac4c6'
            '0c2ef6ab4030fe8296248df163f44952',
      ],
      sha512: [
        '164b7a7bfcf819e2e395fbe73b56e0a387bd64222e831fd610270cd7ea250554'
            '9758bf75c05a994a6d034f65f8f0e6fdcaeab1a34d4a6b4b636e070a38bce737',
        '80b24263c7c1a3ebb71493c1dd7be8b49b46d1f41b4aeec1121b013783f8f352'
            '6b56d037e05f2598bd0fd2215d6a1e5295e64f73f63f0aec8b915a985d786598',
      ],
      sha512t224: [
        '4a530b31a79ebcce36916546317c45f247d83241dfb818fd37254bde',
        '29bef8ce88b54d4226c3c7718ea9e32ace2429026f089e38cea9aeda',
      ],
      sha512t256: [
        '6df7b24630d5ccb2ee335407081a87188c221489768fa2020513b2d593359456',
        '87123c45f7c537a404f8f47cdbedda1fc9bec60eeb971982ce7ef10e774e6539',
      ],
      ripemd160: [
        'dda6c0213a485a9e24f4742064a7f033b43c4069',
        '71bb52d26408e5a221393d5811b03cc7f94bcd3a',
      ],
      sm3: [
        '2e87f1d16862e6d964b50a5200bf2b10b764faa9680a296a2405f24bec39f882',
        'b4fd844e13342002f0b2e0690ea7741f1497d993a70494cea601e657bedf67a0',
      ],
      // SHA3 is no `ChainingStateSink`, so the sink hashes the padded keys again.
      sha3_256: [
        'c7d4072e788877ae3596bbb0da73b887c9171f93095b294ae857fbe2645e1ba5',
        'ed73a374b96c005235f948032f09674a58c0ce555cfc1f223b02356560312c3b',
      ],
    };
    expected.forEach((algo, outputs) {
      test(algo.name, () {
        for (int k = 0; k < 2; ++k) {
          final msg = messages[k];
          final sink = HMACSink(algo, Uint8List.fromList(keys[k]));
          for (int round = 0; round < 3; ++round) {
            if (round > 0) sink.reset();
            // Uneven pieces, so a later round does not just repeat the first.
            for (int i = 0; i < msg.length; i += round + 3) {
              final end = i + round + 3;
              sink.add(msg.sublist(i, end > msg.length ? msg.length : end));
            }
            expect(sink.digest().hex(), outputs[k], reason: 'k: $k #$round');
          }
          expect(algo.hmac.by(keys[k]).convert(msg).hex(), outputs[k]);
        }
      });
    });

    // A reset of a sink that took no input hashes no key again, and one
    // after input drops that input, whichever of them saves the states.
    expected.forEach((algo, outputs) {
      test('${algo.name} reset before input, twice, and over input', () {
        for (int k = 0; k < 2; ++k) {
          final msg = messages[k];
          final key = Uint8List.fromList(keys[k]);
          final sink = HMACSink(algo, key);
          sink.reset();
          sink.add(msg);
          expect(sink.digest().hex(), outputs[k], reason: 'k: $k before');
          sink.reset();
          sink.reset();
          sink.add(msg);
          expect(sink.digest().hex(), outputs[k], reason: 'k: $k twice');
          sink.reset();
          sink.add(key);
          sink.reset();
          sink.add(msg);
          expect(sink.digest().hex(), outputs[k], reason: 'k: $k over');

          final other = HMACSink(algo, key);
          other.add(key);
          other.reset();
          other.add(msg);
          expect(other.digest().hex(), outputs[k], reason: 'k: $k first');
        }
      });
    });

    // No reference library has these, so the expected value is built from
    // the plain hash as RFC 2104 defines HMAC: H(K^opad || H(K^ipad || m)).
    for (final algo in [ripemd128, ripemd256, ripemd320]) {
      test('${algo.name} against RFC 2104', () {
        final key = Uint8List.fromList(utf8.encode('Jefe'));
        final msg = messages[0];
        final block = algo.createSink().blockLength;
        final ipad = List<int>.filled(block, 0x36);
        final opad = List<int>.filled(block, 0x5c);
        for (int i = 0; i < key.length; ++i) {
          ipad[i] ^= key[i];
          opad[i] ^= key[i];
        }
        final inner = algo.convert([...ipad, ...msg]).bytes;
        final output = algo.convert([...opad, ...inner]).hex();
        final sink = HMACSink(algo, key);
        for (int round = 0; round < 3; ++round) {
          if (round > 0) sink.reset();
          sink.add(msg);
          expect(sink.digest().hex(), output, reason: '#$round');
        }
      });
    }
  });

  group('HMAC paths agree', () {
    test('sink test', () {
      final key = "key".codeUnits;
      final msg = "The quick brown fox jumps over the lazy dog".codeUnits;
      final output = "de7c9b85b8b78aa6bc8a7a36f70a90701c9db4d9";
      final sink = HMACSink(sha1, Uint8List.fromList(key));
      expect(sink.closed, isFalse);
      for (int i = 0; i < msg.length; i += 7) {
        sink.add(msg.skip(i).take(7).toList());
      }
      expect(sink.digest().hex(), equals(output));
      expect(sink.closed, isTrue);
      expect(
          () => sink.add(msg),
          throwsWith<StateError>(
              'Bad state: The message-digest is already closed'));
      expect(sink.digest().hex(), equals(output));
      sink.reset();
      expect(sink.closed, isFalse);
      sink.add(msg);
      sink.close();
      expect(sink.closed, isTrue);
      expect(sink.digest().hex(), equals(output));
    });

    // RFC 4231 test cases 2 and 6 (HMAC-SHA-256), with every key value moved
    // out of 0..255 by +-0x100: `by` copies a List<int> key into bytes once.
    test('a List<int> key reads the low 8 bits of each value', () {
      List<int> widen(List<int> key) => [
            for (int i = 0; i < key.length; i++)
              key[i] + (i.isEven ? 0x100 : -0x100),
          ];
      expect(
        sha256.hmac
            .by(widen(utf8.encode('Jefe')))
            .convert(utf8.encode('what do ya want for nothing?'))
            .hex(),
        '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
      );
      expect(
        sha256.hmac
            .by(widen(List<int>.filled(131, 0xAA)))
            .convert(utf8.encode(
                'Test Using Larger Than Block-Size Key - Hash Key First'))
            .hex(),
        '60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54',
      );
    });

    test('input types agree: sha256.hmac.by([1, 2, 3]).convert(b).hex()', () {
      expectInputTypesAgree((b) => sha256.hmac.by([1, 2, 3]).convert(b).hex());
    });

    test('input types agree: md5.hmac.by(b).convert([1, 2, 3]).hex()', () {
      expectInputTypesAgree((b) => md5.hmac.by(b).convert([1, 2, 3]).hex());
    });
  });
}
