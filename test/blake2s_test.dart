// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  final salt = List<int>.generate(8, (i) => 0x10 + i);
  final person = 'hashlib!'.codeUnits;
  List<int> msg(int n) => List<int>.generate(n, (i) => (i * 31 + n) & 0xFF);

  HashBase algo(String mode, int d) {
    switch (mode) {
      case 'plain':
        return Blake2s(d);
      case 'salt+person':
        return Blake2s(d, salt: salt, aad: person);
      case 'key32':
        return Blake2s(d).mac.by(List<int>.generate(32, (i) => i)) as HashBase;
      default: // key1+salt+person
        return Blake2s(d).mac.by([0x80], salt: salt, aad: person) as HashBase;
    }
  }

  const sweeps = {
    'plain': 'ed856e91234e6b95304009beca470e26b929bc2a710e054f1b83b01119adf37e',
    'salt+person':
        '9cd688c4de40dae517472d259528027351494ce9151f01d5841ceb6344c4256b',
    'key32': '29541da6f15a6fdfd3df926eca70fca0c51bae48180c4314a13cecb9c1045b2e',
    'key1+salt+person':
        '0ac35c0423d7653d7ef670840d154d98d2d148cc436208de8885360224a62d51',
  };
  sweeps.forEach((mode, expected) {
    test('$mode: digest sizes 1..32 x lengths 0..99', () {
      final all = <int>[];
      for (int d = 1; d <= 32; ++d) {
        final h = algo(mode, d);
        for (int n = 0; n < 100; ++n) {
          all.addAll(h.convert(msg(n)).bytes);
        }
      }
      expect(sha256.convert(all).hex(), expected);
    });
  });

  const singles = [
    [
      'plain',
      32,
      63,
      '2c8dd033bfd8ce1b9ecdd73c6ccab230441b1c15803e8b3461c4d0efc82d662a'
    ],
    [
      'plain',
      32,
      64,
      '8ed421a420abf8fdd0add26128bc6ac5116776728b6f9b251746f5ec706f632c'
    ],
    [
      'plain',
      32,
      65,
      '2cb21fe8c110fe957be7d2117649b9901a4cf8843bff3c85d99575ace0d2a1c1'
    ],
    ['plain', 16, 128, '0b97791399a06bda446dba2dcbf11620'],
    ['plain', 20, 129, '3a6c65eb9208170ecc70bab404a5ce34b733d2f6'],
    [
      'plain',
      28,
      0,
      '1fa1291e65248b37b3433475b2a0dd63d54a11ecc4e3e034e7bc1ef4'
    ],
    [
      'salt+person',
      32,
      63,
      '9c6884b841147f93dac87a8d24d78fa076cf9e40d574ae803920ca4201b77570'
    ],
    [
      'salt+person',
      32,
      64,
      '1498cd026f38da388b52290e8fbff39d56a4d5bf5e8a5ea2e3eb63cd2f3337fa'
    ],
    [
      'salt+person',
      32,
      65,
      '7362d3a1f18902a49836b4bcdfc63f1dfcd4d59757fcf49305d41053c208eedd'
    ],
    ['salt+person', 16, 128, 'f83e05d20db548877a7d58b7f8d1a59b'],
    ['salt+person', 20, 129, 'cd3b74db2be9c7d74169195f67d8890f1a20a4f1'],
    [
      'salt+person',
      28,
      0,
      'cdfa234cf8a2093d9cb0e7aa67913663279cbd8035776abeb2191eb2'
    ],
    [
      'key32',
      32,
      63,
      '4d3be486942e8338a6e38dc531f666ddfac194ecfaaa57171fa9c48ba7c55dc2'
    ],
    [
      'key32',
      32,
      64,
      'bc73080da7e2b12e204311809d02299f7e2d2525cf3e69eee3c9535f898008f4'
    ],
    [
      'key32',
      32,
      65,
      '3855498eba2a91b539498268b8fa33e88190783e7f61f89dc9126194910504b6'
    ],
    ['key32', 16, 128, '30bb0fae9d3dd75f2d32e29e09f53644'],
    ['key32', 20, 129, 'ff6f43f0f8615546735c80d71adea00dba596f8c'],
    [
      'key32',
      28,
      0,
      '07b3d87f6867837673308ca7fa4d27aba7405a924b5a3881dc5d48e1'
    ],
    [
      'key1+salt+person',
      32,
      63,
      'bd5b58d12147ff07c4ece72b5f3233cd11d6d80b837e2ff080f95109ba3c3b50'
    ],
    [
      'key1+salt+person',
      32,
      64,
      'b02c9401f4df4087b74e563274f9c5cc663f62a8740f32a98ed198bb91cba051'
    ],
    [
      'key1+salt+person',
      32,
      65,
      '95a500290d43733ea80402d49bfa14e6212c1313ec727b20cbd1064f524426e6'
    ],
    ['key1+salt+person', 16, 128, '5bffeb2c2a3ce0eff12a2474c30a622e'],
    ['key1+salt+person', 20, 129, '0a63adb24c3f964c28c7a226d8d61e8ffc889634'],
    [
      'key1+salt+person',
      28,
      0,
      '524a887de2780c597da86a591bbc9e76d0f4d3eefa96c60d43f867fe'
    ],
  ];
  for (final v in singles) {
    final mode = v[0] as String, d = v[1] as int, n = v[2] as int;
    test('$mode: ${d * 8}-bit digest of $n bytes', () {
      expect(algo(mode, d).convert(msg(n)).hex(), v[3]);
    });
  }
  group('BLAKE2s properties', () {
    test('Blake2s funtionality test: Blake2s name', () {
      expect(Blake2s(8).name, 'BLAKE2s-64');
      expect(blake2s128.name, 'BLAKE2s-128');
      expect(blake2s160.name, 'BLAKE2s-160');
      expect(blake2s224.name, 'BLAKE2s-224');
      expect(blake2s256.name, 'BLAKE2s-256');
    });

    test('Blake2s funtionality test: Blake2sMac name', () {
      final key = [1];
      expect(blake2s128.mac.name, 'BLAKE2s-128/MAC');
      expect(blake2s160.mac.name, 'BLAKE2s-160/MAC');
      expect(blake2s224.mac.name, 'BLAKE2s-224/MAC');
      expect(blake2s256.mac.name, 'BLAKE2s-256/MAC');
      expect(blake2s128.mac.by(key).name, 'BLAKE2s-128/MAC');
      expect(blake2s160.mac.by(key).name, 'BLAKE2s-160/MAC');
      expect(blake2s224.mac.by(key).name, 'BLAKE2s-224/MAC');
      expect(blake2s256.mac.by(key).name, 'BLAKE2s-256/MAC');
    });
  });

  group('BLAKE2s known answers', () {
    test('blake2s256 test: with empty string', () {
      expect(blake2s256.string("").hex(),
          "69217a3079908094e11121d042354a7c1f55b6482ca1a51e1b250dfd1ed0eef9");
    });

    test('blake2s256 test: with a', () {
      expect(blake2s256.string('a').hex(),
          "4a0d129873403037c2cd9b9048203687f6233fb6738956e0349bd4320fec3e90");
    });

    test('blake2s256 test: with abc', () {
      expect(blake2s256.string("abc").hex(),
          "508c5e8c327c14e2e1a72ba34eeb452f37458b209ed63a294d999b4c86675982");
    });

    test('blake2s256 test: with long string', () {
      expect(blake2s256.convert(List.generate(512, (i) => i & 0xFF)).hex(),
          "aeb5499d81f14cb10c2539411cbe3e71167293458543bfa4ca1f9584625fd4c6");
    });

    test('blake2s256 test: with very long string', () {
      expect(blake2s256.convert(List.generate(646154, (i) => i & 0xFF)).hex(),
          "8e13a3e326c071e9d9dabd66025e49d3f467767cd10b5e6e1df1de9354ea2af9");
    }, skip: true);

    test('blake2s256 test: with block size string', () {
      expect(blake2s256.convert(List.generate(64, (i) => i & 0xFF)).hex(),
          "56f34e8b96557e90c1f24b52d0c89d51086acf1b00f634cf1dde9233b8eaaa3e");
    });

    test('blake2s256 test: with block size + 1 string', () {
      expect(blake2s256.convert(List.generate(65, (i) => i & 0xFF)).hex(),
          "1b53ee94aaf34e4b159d48de352c7f0661d0a40edff95a0b1639b4090e974472");
    });

    test('blake2s256 test: with twice block size string', () {
      expect(blake2s256.convert(List.generate(128, (i) => i & 0xFF)).hex(),
          "1fa877de67259d19863a2a34bcc6962a2b25fcbf5cbecd7ede8f1fa36688a796");
    });

    test('blake2s256 test: with half block size string', () {
      expect(blake2s256.convert(List.generate(32, (i) => i & 0xFF)).hex(),
          "05825607d7fdf2d82ef4c3c8c2aea961ad98d60edff7d018983e21204c0d93d1");
    });

    test('blake2s256 test: with a secret', () {
      expect(blake2s256.mac.byString('secret').string("a").hex(),
          "6252d094f32c706b6fa11529126bdf2910c4dd7638bf866348808df63f62531d");
    });

    test('blake2s256 test: with empty string and a secret', () {
      expect(blake2s256.mac.byString('secret').string('').hex(),
          "864f60ce88fc1c80c7b3b4f0bb920255fb464484a9dc7346f1d0e4e190d358cd");
    });

    test('blake2s128 test: with empty string', () {
      expect(blake2s128.string('').hex(), "64550d6ffe2c0a01a14aba1eade0200c");
    });

    test('blake2s128 test: with abc', () {
      expect(
          blake2s128.string('abc').hex(), "aa4938119b1dc7b87cbad0ffd200d0ae");
    });

    test('blake2s128 test: with empty string and a secret', () {
      expect(blake2s128.mac.byString('secret').string('').hex(),
          "5697f332469e36135bad2a52a79803be");
    });

    test('blake2s128 test: with abc and a secret', () {
      expect(blake2s128.mac.byString('secret').string('abc').hex(),
          "9af4e6ccbbfafb7c9dbc6088ca27f3da");
    });

    test('blake2s160 test: with empty string', () {
      expect(blake2s160.string('').hex(),
          "354c9c33f735962418bdacb9479873429c34916f");
    });

    test('blake2s160 test: with abc', () {
      expect(blake2s160.string('abc').hex(),
          "5ae3b99be29b01834c3b508521ede60438f8de17");
    });

    test('blake2s160 test: with empty string and a secret', () {
      expect(blake2s160.mac.byString('secret').string('').hex(),
          "3bdb8b311ae9f0547671fef3933653996ee65f45");
    });

    test('blake2s160 test: with abc and a secret', () {
      expect(blake2s160.mac.byString('secret').string('abc').hex(),
          "1fda19951bd14742e8b3587b1f195f09975ff628");
    });

    test('blake2s224 test: with empty string', () {
      expect(blake2s224.string('').hex(),
          "1fa1291e65248b37b3433475b2a0dd63d54a11ecc4e3e034e7bc1ef4");
    });

    test('blake2s224 test: with abc', () {
      expect(blake2s224.string('abc').hex(),
          "0b033fc226df7abde29f67a05d3dc62cf271ef3dfea4d387407fbd55");
    });

    test('blake2s224 test: with empty string and a secret', () {
      expect(blake2s224.mac.byString('secret').string('').hex(),
          "7a37923d75c9d7be6b8fb2946a23d2d7f46067637380f0e91ef8ad0c");
    });

    test('blake2s224 test: with abc and a secret', () {
      expect(blake2s224.mac.byString('secret').string('abc').hex(),
          "d19a652b914f52e1437a5273d74aee9aba8921bbde5656ebddc8ffa8");
    });

    // The byte counter of the last block is 64 bits (RFC 7693, section 3.2):
    // from 2^32 bytes its high word is not zero, which dart2js once dropped.
    // The expected digests come from an RFC 7693 model in Python, checked
    // against Python's hashlib.blake2s, with `abc` as the last block. The
    // sink only reads `messageLength`, so a large one is set, not hashed.
    test('blake2s256 test: abc as the last block of a long message', () {
      const digests = {
        0x100000003: // 2^32 + 3
            '6784f5ed7ff7615f7e8504c34843287bc1caa1ae8688d7c15ab6dc0dfa02b274',
        0x10000000003: // 2^40 + 3
            'cea5f268e7a16deaef399629277904c4e4b5a3be151c7ef56eb2556736954b8f',
        0x1FFFFFFFFFFFFF: // 2^53 - 1
            '81eda4b74bbf7a1015be0b40a39d978432dc112f48bbf9dbfd9d9e8a54063fb6',
      };
      digests.forEach((length, hex) {
        final sink = blake2s256.createSink();
        sink.add([0x61, 0x62, 0x63]);
        sink.messageLength = length;
        expect(sink.digest().hex(), hex, reason: '$length');
      });
    });

    // RFC 7693 adds a key block only when the key length kk is above 0, so
    // an empty key is no key. Expected: Python hashlib.blake2s(m, key=b'').
    test('an empty key is the same as no key', () {
      const abc =
          "508c5e8c327c14e2e1a72ba34eeb452f37458b209ed63a294d999b4c86675982";
      expect(blake2s256.mac.by([]).string('abc').hex(), abc);
      expect(blake2s256.mac.by([]).string('').hex(),
          "69217a3079908094e11121d042354a7c1f55b6482ca1a51e1b250dfd1ed0eef9");
      final sink = Blake2sHash(32, key: [])..add([0x61, 0x62, 0x63]);
      expect(sink.digest().hex(), abc);
      sink
        ..reset()
        ..add([0x61, 0x62, 0x63]);
      expect(sink.digest().hex(), abc);
    });
  });

  group('BLAKE2s paths agree', () {
    test('Blake2s funtionality test: sink test', () {
      final input = List.generate(512, (i) => i & 0xFF);
      final output =
          "aeb5499d81f14cb10c2539411cbe3e71167293458543bfa4ca1f9584625fd4c6";
      final sink = blake2s256.createSink();
      expect(sink.closed, isFalse);
      for (int i = 0; i < 512; i += 48) {
        sink.add(input.skip(i).take(48).toList());
      }
      expect(sink.digest().hex(), equals(output));
      expect(sink.closed, isTrue);
      expect(sink.digest().hex(), equals(output));
      sink.reset();
      expect(sink.closed, isFalse);
      sink.add(input);
      sink.close();
      expect(sink.closed, isTrue);
      expect(sink.digest().hex(), equals(output));
    });

    test('input types agree: blake2s256.convert(b).hex()', () {
      expectInputTypesAgree((b) => blake2s256.convert(b).hex());
    });

    test('input types agree: blake2s128.convert(b).hex()', () {
      expectInputTypesAgree((b) => blake2s128.convert(b).hex());
    });
  });

  group('BLAKE2s rejection', () {
    test(
        'Blake2sHash functionality test: The digest size must be between 1 and 32',
        () {
      Blake2sHash(1);
      Blake2sHash(32);
      expect(
          () => Blake2sHash(0),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The digest size must be between 1 and 32'));
      expect(
          () => Blake2sHash(33),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The digest size must be between 1 and 32'));
      expect(
          () => Blake2sHash(64),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The digest size must be between 1 and 32'));
    });

    test('Blake2sHash functionality test: The valid length of salt is 8 bytes ',
        () {
      Blake2sHash(16, salt: Uint8List(0));
      Blake2sHash(16, salt: Uint8List(8));
      expect(
          () => Blake2sHash(16, salt: Uint8List(1)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of salt is 8 bytes'));
      expect(
          () => Blake2sHash(16, salt: Uint8List(9)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of salt is 8 bytes'));
      expect(
          () => Blake2sHash(16, salt: Uint8List(16)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of salt is 8 bytes'));
    });

    test(
        'Blake2sHash functionality test: The valid length of personalization is 8 bytes ',
        () {
      Blake2sHash(16, aad: Uint8List(0));
      Blake2sHash(16, aad: Uint8List(8));
      expect(
          () => Blake2sHash(16, aad: Uint8List(1)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of personalization is 8 bytes'));
      expect(
          () => Blake2sHash(16, aad: Uint8List(9)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of personalization is 8 bytes'));
      expect(
          () => Blake2sHash(16, aad: Uint8List(16)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The valid length of personalization is 8 bytes'));
    });

    test(
        'Blake2sHash functionality test: The key should not be greater than 32 bytes ',
        () {
      Blake2sHash(16, key: Uint8List(0));
      Blake2sHash(16, key: Uint8List(1));
      Blake2sHash(16, key: Uint8List(32));
      expect(
          () => Blake2sHash(16, key: Uint8List(33)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The key should not be greater than 32 bytes'));
      expect(
          () => Blake2sHash(16, key: Uint8List(64)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The key should not be greater than 32 bytes'));
    });
  });
}
