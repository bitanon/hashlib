// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

void main() {
  const vectors = {
    'argon2d v19 65':
        '54801e7ba8be9555ec9399427d3eea0702bfc43c726dfc422d9d72101c1b0ccb'
            'aab4936fe34e1f661bff7414d79d8eae70508eb23096271c4a707d594f519919'
            'ca',
    'argon2i v19 65':
        '9bff29d384b52484ede82c09dbf91a6cba5a7cd2534c9f48c4e49f3dc45685ba'
            '275e075461178acd72bb7a7e74e341c772867f8e430e388c5af1f2174a9d8bb4'
            '76',
    'argon2id v19 65':
        '57a68d49331d1a0cd6169bf996bf020a1366cdc40732efd41dc23aa1ac9f3d20'
            '19f122eae9504afca79f4997f7668a720b34efd1c0d4d69245f22f3db8faba09'
            'c2',
    'argon2id v19 100':
        '8ea88a71e62892b3c170fdd737ffbfa36754d065e52f304dbf3077d9b89c7d88'
            '6abefb292f246a934c1d7c1af7b928993c18df26285f967a890bb4dd37bcc41f'
            '31e394bf602e2a863fe9eaf92b8c508911605d086678ca0496ddadfaa7d44c5a'
            '4eb02009',
    'argon2id v19 128':
        'd89e6c61e022d606f27124e22703bf7b075992869b01db6182f27b74b9c313f5'
            '2a6e2bc2245360b29cdfbe98479f127d64f3e57674a324ac38a8ac16968e9a2d'
            '7c8f5c348db236562147bee16673358d412e7d8931df455b89b96629c3e870d0'
            '2296ea747471f260a716382428a9eba6c56258ac03cb16a19a2ad040e2129d16',
    'argon2d v16 100':
        'b3867ccc77412931418ee0ce6e24edd923a36390c927e2d36aefe05cd7ec9477'
            'f6a27c9d9df0698f69d63aeed7f5b6b2e78d7a40ee8e37eb9bc838034b88d7a6'
            '7cb4d615b2ed2033d3f5b8c7dc71e738b457752c2baf568b0890be1a67930f23'
            'cbe6c105',
    'argon2i v16 100':
        '18592de57db179f6980e205d99d538179da9e9c527816a9e79baef3bd635c926'
            '4cf336cdf98f1bf99ed712a73290b8390aff3505b839955c1d40f3551d97c3ca'
            '72b63502a7392d4d4b9bb97cc770b4b3b4c9501dc5532304fad4167221239176'
            'be468546',
    'argon2id v16 65':
        'cfece19abd5458e29e1ee0a2daf172348453144469d88589eebab27744a586b7'
            'e9ea2dbc6a73486c61084b850beb4cac03c26755dd776b2493c8b48dfa5d271f'
            'c8',
  };
  vectors.forEach((name, hex) {
    test(name, () {
      final parts = name.split(' ');
      final argon2 = Argon2(
        type: Argon2Type.fromName(parts[0]),
        version: parts[1] == 'v19' ? Argon2Version.v13 : Argon2Version.v10,
        hashLength: int.parse(parts[2]),
        iterations: 2,
        parallelism: 1,
        memorySizeKB: 16,
        salt: 'some salt'.codeUnits,
      );
      expect(argon2.convert('password'.codeUnits).hex(), hex);
    });
  });
  group('Argon2 properties', () {
    // RFC 9106, section 3.1: the type names and the version values.
    test('Argon2Type.fromName and Argon2Version.fromValue', () {
      expect(Argon2Type.fromName('argon2d'), Argon2Type.argon2d);
      expect(Argon2Type.fromName('argon2i'), Argon2Type.argon2i);
      expect(Argon2Type.fromName('argon2id'), Argon2Type.argon2id);
      expect(Argon2Version.fromValue(0x10), Argon2Version.v10);
      expect(Argon2Version.fromValue(0x13), Argon2Version.v13);
      expect(() => Argon2Type.fromName('argon2x'),
          throwsWith<ArgumentError>('Invalid argument(s): Unknown type'));
      expect(() => Argon2Version.fromValue(0x12),
          throwsWith<ArgumentError>('Invalid argument(s): Unknown version'));
    });

    test("name", () {
      expect(
        Argon2(
          parallelism: 1,
          memorySizeKB: 10,
          iterations: 1,
        ).name,
        r'argon2id',
      );
      expect(
        Argon2(
          parallelism: 1,
          memorySizeKB: 10,
          iterations: 1,
          type: Argon2Type.argon2id,
        ).name,
        r'argon2id',
      );
      expect(
        Argon2(
          parallelism: 1,
          memorySizeKB: 10,
          iterations: 1,
          type: Argon2Type.argon2d,
        ).name,
        r'argon2d',
      );
      expect(
        Argon2(
          parallelism: 1,
          memorySizeKB: 10,
          iterations: 1,
          type: Argon2Type.argon2i,
        ).name,
        r'argon2i',
      );
    });
  });

  group('Argon2 known answers', () {
    test("argon2i m=16, t=2, p=1 @ out = 16", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2i,
        hashLength: 16,
        iterations: 2,
        parallelism: 1,
        memorySizeKB: 16,
        salt: "some salt".codeUnits,
      );
      final password = 'password'.codeUnits;
      final matcher = "bb5794ea66451b8fce3a84dd02d33949";
      final encoded =
          r"$argon2i$v=19$m=16,t=2,p=1$c29tZSBzYWx0$u1eU6mZFG4/OOoTdAtM5SQ";
      var result = argon2.convert(password);
      expect(result.toString(), equals(encoded));
      expect(result.hex(), matcher);
      expect(result.encoded(), encoded);
      expect(argon2.encode(password), encoded);
    });

    test("argon2d m=16, t=2, p=1 @ out = 16", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2d,
        hashLength: 16,
        iterations: 2,
        parallelism: 1,
        memorySizeKB: 16,
        salt: "some salt".codeUnits,
      );
      final matcher = "cf916880b91ba8a1390fff6b624baa27";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("argon2id m=16, t=2, p=1 @ out = 16", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2id,
        hashLength: 16,
        iterations: 2,
        parallelism: 1,
        memorySizeKB: 16,
        salt: "some salt".codeUnits,
      );
      final matcher = "88c91661b3cea3c3853593608881f324";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("argon2i m=256, t=2, p=4 @ out = 32", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2i,
        hashLength: 32,
        iterations: 2,
        parallelism: 4,
        memorySizeKB: 256,
        salt: "some salt".codeUnits,
      );
      final matcher =
          "aaef1c23ce86889c7d76f5ea214760fb66900916546cde42ebdc47914daed123";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("argon2d m=256, t=2, p=4 @ out = 32", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2d,
        hashLength: 32,
        iterations: 2,
        parallelism: 4,
        memorySizeKB: 256,
        salt: "some salt".codeUnits,
      );
      final matcher =
          "c31433dbefadf7aa527bbbcc7beace0d8d70973719c6efb1c24fb21278569701";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("argon2id m=256, t=2, p=4 @ out = 32", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2id,
        hashLength: 32,
        iterations: 2,
        parallelism: 4,
        memorySizeKB: 256,
        salt: "some salt".codeUnits,
      );
      final matcher =
          "c23e4a305f649971527eda884bda6b481004aedd31740460da3d43db8946786f";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    // Generated with argon2-cffi:
    // hash_secret_raw(b"password", b"some salt", time_cost=2,
    //   memory_cost=1024, parallelism=4, hash_len=32, type=Type.ID, version=19).
    // https://github.com/hynek/argon2-cffi
    test("argon2id m=1024, t=2, p=4 @ out = 32", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2id,
        hashLength: 32,
        iterations: 2,
        parallelism: 4,
        memorySizeKB: 1024,
        salt: "some salt".codeUnits,
      );
      final matcher =
          "498853f05db697e14bc7b8b1100e4a2ee918c72f4960b851b21e17f4ec7de227";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("encoded hash instance check", () {
      final encoded =
          r"$argon2id$v=19$m=128,t=1,p=4$c29tZSBzYWx0$24VHMpaU5EkkdH5rpdnb5zeOf3Y";
      final matcher = "db8547329694e44924747e6ba5d9dbe7378e7f76";
      final argon2 = Argon2.fromEncoded(fromCrypt(encoded));
      expect(argon2.type, Argon2Type.argon2id);
      expect(argon2.version, Argon2Version.v13);
      expect(argon2.memorySizeKB, 128);
      expect(argon2.parallelism, 4);
      expect(argon2.iterations, 1);
      expect(argon2.hashLength, 20);
      expect(argon2.salt, "some salt".codeUnits);
      var result = argon2.convert("password".codeUnits);
      expect(result.hex(), matcher);
      expect(result.encoded(), encoded);
    });

    test("argon2Verify with encoded", () {
      final encoded =
          r"$argon2id$v=19$m=128,t=1,p=4$c29tZSBzYWx0$24VHMpaU5EkkdH5rpdnb5zeOf3Y";
      expect(argon2Verify(encoded, "password".codeUnits), isTrue);
    });

    test("argon2Verify without the hash", () {
      final password = "password".codeUnits;
      final encoded = r"$argon2id$v=19$m=128,t=1,p=4$c29tZSBzYWx0";
      expect(
        () => argon2Verify(encoded, password),
        throwsWith<FormatException>(
            'FormatException: No password hash in the encoded string'),
      );
    });

    test("argon2Verify with password", () {
      final matcher = "db8547329694e44924747e6ba5d9dbe7378e7f76";
      var result = Argon2(
        type: Argon2Type.argon2id,
        salt: 'some salt'.codeUnits,
        hashLength: 20,
        iterations: 1,
        parallelism: 4,
        memorySizeKB: 128,
      ).verify(
        fromHex(matcher),
        "password".codeUnits,
      );
      expect(result, true);
    });

    test('argon2i', () {
      final result = argon2i(
        'password'.codeUnits,
        "some salt".codeUnits,
        hashLength: 16,
        security: Argon2Security(
          'custom',
          m: 16,
          p: 1,
          t: 2,
        ),
      );
      final matcher = "bb5794ea66451b8fce3a84dd02d33949";
      final encoded =
          r"$argon2i$v=19$m=16,t=2,p=1$c29tZSBzYWx0$u1eU6mZFG4/OOoTdAtM5SQ";
      expect(result.hex(), matcher);
      expect(result.encoded(), encoded);
    });

    test('argon2d', () {
      final result = argon2d(
        'password'.codeUnits,
        "some salt".codeUnits,
        hashLength: 16,
        security: Argon2Security(
          'custom',
          m: 16,
          p: 1,
          t: 2,
        ),
      );
      final matcher = "cf916880b91ba8a1390fff6b624baa27";
      final salt = r"$argon2d$v=19$m=16,t=2,p=1$c29tZSBzYWx0";
      expect(result.hex(), matcher);
      expect(result.encoded(), startsWith(salt));
    });

    test('argon2id', () {
      final result = argon2id(
        'password'.codeUnits,
        "some salt".codeUnits,
        hashLength: 16,
        security: Argon2Security(
          'custom',
          m: 16,
          p: 1,
          t: 2,
        ),
      );
      final matcher = "88c91661b3cea3c3853593608881f324";
      final salt = r"$argon2id$v=19$m=16,t=2,p=1$c29tZSBzYWx0";
      expect(result.hex(), matcher);
      expect(result.encoded(), startsWith(salt));
    });

    test("multiple call with same instance", () {
      final argon2 = Argon2(
        version: Argon2Version.v13,
        type: Argon2Type.argon2i,
        hashLength: 16,
        iterations: 2,
        parallelism: 1,
        memorySizeKB: 16,
        salt: "some salt".codeUnits,
      );
      final matcher = "bb5794ea66451b8fce3a84dd02d33949";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    test("with personalization", () {
      final personalization = "personalization".codeUnits;
      final argon2 = Argon2.fromSecurity(
        Argon2Security.test,
        hashLength: 16,
        salt: "some salt".codeUnits,
        personalization: personalization,
      );
      final matcher = "33561b7ad59b447aa5f6e3113d2f32ca";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
      expect(argon2.personalization, equals(personalization));
    });

    test("with key", () {
      final key = "random key".codeUnits;
      final argon2 = Argon2.fromSecurity(
        Argon2Security.test,
        hashLength: 16,
        salt: "some salt".codeUnits,
        key: key,
      );
      final matcher = "4ad0d2f98a6e7f6e3e99c520d1813c07";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
      expect(argon2.key, equals(key));
    });

    test("with key and personalization", () {
      final argon2 = Argon2.fromSecurity(
        Argon2Security.test,
        hashLength: 16,
        salt: "some salt".codeUnits,
        key: "random key".codeUnits,
        personalization: "personalization".codeUnits,
      );
      final matcher = "0bd2a8c0386b4125a6f439f2f863fc35";
      expect(argon2.convert('password'.codeUnits).hex(), matcher);
    });

    // Test for Argon2Context constructor
    test('Creates Argon2Context with valid parameters', () {
      var salt = List<int>.generate(16, (i) => i);
      var context = Argon2Context(
        iterations: 3,
        parallelism: 2,
        memorySizeKB: 8192,
        salt: salt,
        hashLength: 32,
      );

      expect(context.salt, equals(salt));
      expect(context.passes, equals(3));
      expect(context.lanes, equals(2));
      expect(context.memorySizeKB, equals(8192));
      expect(context.hashLength, equals(32));
    });

    // Test for Argon2Context.fromEncoded factory method
    test('Creates Argon2Context from encoded string with valid parameters', () {
      var cryptData = fromCrypt(
          r'$argon2id$v=19$m=8192,t=3,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      var context = Argon2Context.fromEncoded(cryptData);

      expect(context.type, equals(Argon2Type.argon2id));
      expect(context.version, equals(Argon2Version.v13));
      expect(context.memorySizeKB, equals(8192));
      expect(context.passes, equals(3));
      expect(context.lanes, equals(2));
      expect(context.salt.length, equals(9));
    });

    test('Encoded string without version is version 1.0', () {
      var cryptData = fromCrypt(
          r'$argon2id$m=8192,t=3,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      var context = Argon2Context.fromEncoded(cryptData);
      expect(context.version, equals(Argon2Version.v10));
    });

    // Unversioned string and hex from phc-winner-argon2 src/test.c
    // (Argon2i, ARGON2_VERSION_10, t=2, m=2^16, p=1, "password", "somesalt").
    test('argon2Verify accepts an encoded string without version', () {
      const encoded = r'$argon2i$m=65536,t=2,p=1$c29tZXNhbHQ'
          r'$9sTbSlTio3Biev89thdrlKKiCaYsjjYVJxGAL3swxpQ';
      expect(argon2Verify(encoded, 'password'.codeUnits), isTrue);
      expect(
        Argon2.fromEncoded(fromCrypt(encoded))
            .convert('password'.codeUnits)
            .hex(),
        'f6c4db4a54e2a370627aff3db6176b94a2a209a62c8e36152711802f7b30c694',
      );
    });
  });

  group('Argon2 rejection', () {
    // A stored hash sets the memory and time a verify spends; the limits
    // refuse one that asks for more, before any memory is allocated.
    test('argon2Verify limits refuse a hash that asks for more', () {
      final pw = toUtf8('password');
      // m=32, t=3, p=4
      final encoded =
          argon2id(pw, toUtf8('some salt'), security: Argon2Security.test)
              .encoded();
      final over = <(bool Function(), String)>[
        (
          () => argon2Verify(encoded, pw, maxMemoryKB: 31),
          'm=32 is above limit: 31',
        ),
        (
          () => argon2Verify(encoded, pw, maxIterations: 2),
          't=3 is above limit: 2',
        ),
        (
          () => argon2Verify(encoded, pw, maxParallelism: 3),
          'p=4 is above limit: 3',
        ),
        (
          () => Argon2.fromEncoded(fromCrypt(encoded), maxMemoryKB: 31)
              .verify(Uint8List(32), pw),
          'm=32 is above limit: 31',
        ),
      ];
      for (final (call, message) in over) {
        expect(call, throwsWith<FormatException>('FormatException: $message'));
      }
      expect(
          argon2Verify(encoded, pw,
              maxMemoryKB: 32, maxIterations: 3, maxParallelism: 4),
          isTrue);
      // 4 GiB, refused at once
      const huge = r'$argon2id$v=19$m=4194304,t=1,p=1$c29tZSBzYWx0$'
          r'u1eU6mZFG4/OOoTdAtM5SQ';
      expect(
          () => argon2Verify(huge, pw, maxMemoryKB: 1 << 16),
          throwsWith<FormatException>(
              'FormatException: m=4194304 is above limit: 65536'));
    });

    // Tests for invalid parameters
    test('Throws if hashLength is too small', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          hashLength: 3,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The tag length must be at least 4'),
      );
    });

    test('Throws if hashLength is too large', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          hashLength: 0x3FFFFFF + 1,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The tag length must be at most 67108863'),
      );
    });

    test('Throws if parallelism is too small', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 0,
          memorySizeKB: 8192,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The parallelism must be at least 1'),
      );
    });

    test('Throws if parallelism is too large', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 0x7FFF + 1,
          memorySizeKB: 8192,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The parallelism must be at most 32767'),
      );
    });

    test('Throws if iterations are too few', () {
      expect(
        () => Argon2Context(
          iterations: 0,
          parallelism: 2,
          memorySizeKB: 8192,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The iterations must be at least 1'),
      );
    });

    test('Throws if iterations are too many', () {
      expect(
        () => Argon2Context(
          iterations: 0x3FFFFFF + 1,
          parallelism: 2,
          memorySizeKB: 8192,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The iterations must be at most 67108863'),
      );
    });

    test('Throws if memorySizeKB is too small for parallelism', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 15,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The memory size must be at least 8 * parallelism'),
      );
    });

    test('Throws if memorySizeKB is too large', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 0x3FFFFFF + 1,
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The memorySizeKB must be at most 67108863'),
      );
    });

    test('Throws if salt is too short', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          salt: List<int>.generate(7, (i) => i),
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The salt must be at least 8 bytes long'),
      );
    });

    test('Throws if salt is too long', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          salt: Uint8List(0x3FFFFFF + 1),
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The salt must be at most 67108863 bytes long'),
      );
    });

    test('Throws if key is too short', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          key: [],
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The key must be at least 1 bytes long'),
      );
    });

    test('Throws if key is too long', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          key: Uint8List(0x3FFFFFF + 1),
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The key must be at most 67108863 bytes long'),
      );
    });

    test('Throws if personalization data is too short', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          personalization: [],
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The extra data must be at least 1 bytes'),
      );
    });

    test('Throws if personalization data is too long', () {
      expect(
        () => Argon2Context(
          iterations: 3,
          parallelism: 2,
          memorySizeKB: 8192,
          personalization: Uint8List(0x3FFFFFF + 1),
        ),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The extra data must be at most 67108863'),
      );
    });

    // Anything wrong with an encoded hash throws a FormatException, so one
    // catch handles a corrupt or hostile stored hash.
    test('argon2Verify: a bad encoded hash throws FormatException', () {
      final pw = toUtf8('password');
      const s = r'$c29tZSBzYWx0'; // "some salt"
      const h = r'$CZOgzrCgoVUzMoR/dcUZyw';
      final cases = {
        '\$argon2id\$v=19\$m=7,t=3,p=1$s$h':
            'The memory size must be at least 8 * parallelism',
        '\$argon2id\$v=19\$m=32,t=0,p=1$s$h':
            'The iterations must be at least 1',
        '\$argon2id\$v=19\$m=32,t=3,p=0$s$h':
            'The parallelism must be at least 1',
        '\$argon2id\$v=19\$m=32,t=3,p=1\$c2FsdA$h':
            'The salt must be at least 8 bytes long',
        '\$argon2id\$v=19\$m=32,t=3,p=1$s\$AAAA':
            'The tag length must be at least 4',
        '\$argon2id\$v=19\$m=32,t=3,p=1$s\$CZOg!':
            'Invalid hash: must be characters in [a-zA-Z0-9/+.-]',
        '\$argon2id\$v=19\$m=x,t=3,p=1$s$h': 'Invalid parameter: m',
        '\$argon2x\$v=19\$m=32,t=3,p=1$s$h': 'Unknown type',
      };
      cases.forEach((encoded, message) {
        expect(
          () => argon2Verify(encoded, pw),
          throwsWith<FormatException>('FormatException: $message'),
          reason: encoded,
        );
      });
    });

    test("the caller's key still throws ArgumentError", () {
      final data = fromCrypt(
          r'$argon2id$v=19$m=32,t=3,p=1$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2.fromEncoded(data, key: []),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The key must be at least 1 bytes long'),
      );
    });

    test('Throws if encoded string has invalid type', () {
      var cryptData = fromCrypt(
          r'$argon2x$v=19$m=8192,t=3,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: Unknown type'),
      );
    });

    test('Throws if encoded string has invalid version', () {
      var cryptData = fromCrypt(
          r'$argon2i$v=99$m=8192,t=3,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: Unknown version'),
      );
    });

    test('Throws if encoded string has no parameters', () {
      var cryptData =
          fromCrypt(r'$argon2i$v=19$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: No parameters'),
      );
    });

    test('Throws if encoded string is missing "m" parameter', () {
      var cryptData = fromCrypt(
          r'$argon2i$v=19$t=3,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: Missing parameter: m'),
      );
    });

    test('Throws if encoded string is missing "t" parameter', () {
      var cryptData = fromCrypt(
          r'$argon2i$v=19$m=8192,p=2$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: Missing parameter: t'),
      );
    });

    test('Throws if encoded string is missing "p" parameter', () {
      var cryptData = fromCrypt(
          r'$argon2i$v=19$m=8192,t=3$c29tZSBzYWx0$CZOgzrCgoVUzMoR/dcUZyw');
      expect(
        () => Argon2Context.fromEncoded(cryptData),
        throwsWith<FormatException>('FormatException: Missing parameter: p'),
      );
    });
  });
}
