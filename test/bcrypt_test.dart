// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

import 'fixtures/bcrypt_vectors.dart';

List<int> _password(int n) =>
    List<int>.generate(n, (i) => (i * 53 + n) % 255 + 1);

void main() {
  group('bcrypt properties', () {
    test("name", () {
      expect(Bcrypt(cost: 10).name, r'Bcrypt/2b');
      expect(Bcrypt(cost: 10, version: BcryptVersion.$2a).name, r'Bcrypt/2a');
      expect(Bcrypt(cost: 10, version: BcryptVersion.$2x).name, r'Bcrypt/2x');
      expect(Bcrypt(cost: 10, version: BcryptVersion.$2y).name, r'Bcrypt/2y');
      expect(Bcrypt(cost: 10, version: BcryptVersion.$2b).name, r'Bcrypt/2b');
    });
  });

  group('bcrypt known answers', () {
    // http://openwall.info/wiki/john/sample-hashes
    test("bcrypt", () {
      const password = r"password";
      const salt = r"$2a$05$bvIG6Nmid91Mu9RcmmWZfO";
      const encoded =
          r"$2a$05$bvIG6Nmid91Mu9RcmmWZfO5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe";
      var output = bcrypt(utf8.encode(password), salt);
      expect(output, equals(encoded));
    });

    test("bcryptVerify", () {
      const password = r"password";
      const encoded =
          r"$2a$05$bvIG6Nmid91Mu9RcmmWZfO5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe";
      expect(bcryptVerify(encoded, password.codeUnits), true);
    });

    test("bcryptSalt", () {
      final salt = bcryptSalt(nb: 5, version: BcryptVersion.$2a);
      expect(salt.length, 29);
      expect(salt, startsWith(r"$2a$05$"));
    });

    test("bcryptSalt with security", () {
      final salt = bcryptSalt(security: BcryptSecurity.strong);
      expect(salt.length, 29);
      expect(salt, startsWith(r"$2b$15$"));
    });

    test("bcryptSalt with security overrides", () {
      final salt = bcryptSalt(security: BcryptSecurity.strong, nb: 10);
      expect(salt.length, 29);
      expect(salt, startsWith(r"$2b$10$"));
    });

    test("bcryptDigest", () {
      var password = "password".codeUnits;
      var salt = fromBase64(
        "bvIG6Nmid91Mu9RcmmWZfO",
        codec: Base64Codec.bcrypt,
      );
      var result = fromBase64(
        '5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe',
        codec: Base64Codec.bcrypt,
      );
      const encoded =
          r"$2a$05$bvIG6Nmid91Mu9RcmmWZfO5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe";
      final output = bcryptDigest(
        password,
        nb: 5,
        salt: salt,
        version: BcryptVersion.$2a,
      );
      expect(output.bytes, equals(result));
      expect(output.encoded(), equals(encoded));
      expect(output.toString(), equals(encoded));
    });

    test("bcryptDigest with security", () {
      var password = "password".codeUnits;
      var salt = fromBase64(
        "bvIG6Nmid91Mu9RcmmWZfO",
        codec: Base64Codec.bcrypt,
      );
      var result = fromBase64(
        '5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe',
        codec: Base64Codec.bcrypt,
      );
      final output = bcryptDigest(
        password,
        salt: salt,
        version: BcryptVersion.$2a,
        security: BcryptSecurity.little,
      );
      expect(output.bytes, equals(result));
    });

    test("Bcrypt instance with security", () {
      var password = "password".codeUnits;
      var salt = fromBase64(
        "bvIG6Nmid91Mu9RcmmWZfO",
        codec: Base64Codec.bcrypt,
      );
      var result = fromBase64(
        '5HJIMCT8riNW0hEp8f6/FuA2/mHZFpe',
        codec: Base64Codec.bcrypt,
      );
      final output = Bcrypt.fromSecurity(
        BcryptSecurity.little,
        salt: salt,
        version: BcryptVersion.$2a,
      ).convert(password);
      expect(output.bytes, equals(result));
    });

    test("Bcrypt from encoded", () {
      Bcrypt.fromEncoded(fromCrypt(r"$2a$05$bvIG6Nmid91Mu9RcmmWZfO"));
    });
  });

  group('bcrypt paths agree', () {
    // Expected value from pyca/bcrypt 5.1.0 (salt bytes 1..16):
    //   bcrypt.hashpw(b'password', b'$2b$04$.OGB/.SE/ueHAeqKBO2NC.')
    test("a salt view at offset 1 or 4 reads its own bytes", () {
      const encoded =
          r"$2b$04$.OGB/.SE/ueHAeqKBO2NC.5JB7Ndzwajh4Jm9f5iirW8kHOw1undW";
      final salt = List<int>.generate(16, (i) => i + 1);
      for (final offset in [1, 4]) {
        final buffer = Uint8List(offset + 20)..setAll(offset, salt);
        final view = Uint8List.sublistView(buffer, offset, offset + 16);
        final output = Bcrypt(cost: 4, salt: view).convert(
          utf8.encode('password'),
        );
        expect(output.encoded(), equals(encoded), reason: 'offset: $offset');
      }
    });
  });

  group('bcrypt rejection', () {
    // A stored hash sets the time a verify spends; maxCost refuses one that
    // asks for more, before any rounds run.
    test('bcryptVerify maxCost refuses a hash that asks for more', () {
      final pw = toUtf8('password');
      final encoded = bcrypt(pw, bcryptSalt(nb: 4));
      expect(
          () => bcryptVerify(encoded, pw, maxCost: 3),
          throwsWith<FormatException>(
              'FormatException: cost=4 is above limit: 3'));
      expect(
          () => Bcrypt.fromEncoded(fromCrypt(encoded), maxCost: 3),
          throwsWith<FormatException>(
              'FormatException: cost=4 is above limit: 3'));
      expect(bcryptVerify(encoded, pw, maxCost: 4), isTrue);
      // 2^31 rounds, refused at once
      final huge = encoded.replaceFirst(r'$04$', r'$31$');
      expect(
          () => bcryptVerify(huge, pw, maxCost: 12),
          throwsWith<FormatException>(
              'FormatException: cost=31 is above limit: 12'));
    });

    // Anything wrong with an encoded hash throws a FormatException, so one
    // catch handles a corrupt or hostile stored hash.
    test('a character outside the crypt alphabet throws FormatException', () {
      final pw = toUtf8('password');
      final bad = throwsWith<FormatException>(
          'FormatException: Invalid hash: must be characters in [a-zA-Z0-9/+.-]');
      expect(
          () => bcryptVerify(
              r'$2b$04$SQe9knOzepOVKoYXo9xTte!Yr6MBwVz4tpriJVe3PNgYufGIsgKcW',
              pw),
          bad);
      expect(() => bcrypt(pw, r'$2b$04$SQe9knOzepOVKoY!o9xTte'), bad);
    });

    test("bcryptVerify throws FormatException on an incomplete hash", () {
      const inputs = [
        r"$2b$04", // no salt or hash: null check failed
        r"$2b$04$SQe9knOzepOVKoY", // shorter than a salt: RangeError
        r"$2b$04$SQe9knOzepOVKoYXo9xTte", // salt only: returned false
      ];
      for (final encoded in inputs) {
        expect(
          () => bcryptVerify(encoded, 'password'.codeUnits),
          throwsWith<FormatException>('FormatException: Invalid hash'),
          reason: encoded,
        );
      }
    });

    test("The cost must be at least 0", () {
      BcryptContext(cost: 0);
      expect(
          () => BcryptContext(cost: -10),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The cost must be at least 0'));
      expect(
          () => BcryptContext(cost: -1),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The cost must be at least 0'));
    });

    test("The cost must be at most 31", () {
      BcryptContext(cost: 31);
      expect(
          () => BcryptContext(cost: 32),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The cost must be at most 31'));
      expect(
          () => BcryptContext(cost: 100),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The cost must be at most 31'));
    });

    test("The salt must be exactly 16-bytes", () {
      BcryptContext(cost: 4, salt: List.filled(16, 0));
      expect(
        () => BcryptContext(cost: 4, salt: []),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The salt must be exactly 16-bytes'),
      );
      expect(
        () => BcryptContext(cost: 4, salt: List.filled(15, 0)),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The salt must be exactly 16-bytes'),
      );
      expect(
        () => BcryptContext(cost: 4, salt: List.filled(17, 0)),
        throwsWith<ArgumentError>(
            'Invalid argument(s): The salt must be exactly 16-bytes'),
      );
    });

    test("Bcrypt from encoded with invalid version", () {
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2c$05$bvIG6Nmid91Mu9RcmmWZfO")),
        throwsWith<FormatException>('FormatException: Invalid version'),
      );
    });

    test("Bcrypt from encoded with invalid cost", () {
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2x$bvIG6Nmid91Mu9RcmmWZfO")),
        throwsWith<FormatException>('FormatException: Invalid cost'),
      );
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2y$32$bvIG6Nmid91Mu9RcmmWZfO")),
        throwsWith<FormatException>(
            'FormatException: The cost must be at most 31'),
      );
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2y$-1$bvIG6Nmid91Mu9RcmmWZfO")),
        throwsWith<FormatException>(
            'FormatException: The cost must be at least 0'),
      );
    });

    // A salt string with no cost segment hashed at cost 0.
    test("Bcrypt from encoded with no cost", () {
      final pw = toUtf8('password');
      expect(
        () => bcrypt(pw, r"$2b"),
        throwsWith<FormatException>('FormatException: Invalid cost'),
      );
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2a")),
        throwsWith<FormatException>('FormatException: Invalid cost'),
      );
    });

    test("Bcrypt from encoded with invalid salt", () {
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2b$05$bvIG6Nmid91Mu9RcmmWZf0")),
        throwsWith<FormatException>(
            'FormatException: Invalid length or non-zero trailing bits'),
      );
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(r"$2b$05$bvIG6Nmid91Mu9RcmmWZf")),
        throwsWith<FormatException>('FormatException: Invalid hash'),
      );
      expect(
        () => Bcrypt.fromEncoded(fromCrypt(
            r"$2b$05$DCq7YPn5Rq63x1Lad4cll.TV4S6ytwfsfvkgY8jIucDrjc8deX1")),
        throwsWith<FormatException>('FormatException: Invalid hash'),
      );
      Bcrypt.fromEncoded(fromCrypt(
        r"$2a$06$DCq7YPn5Rq63x1Lad4cll.TV4S6ytwfsfvkgY8jIucDrjc8deX1s1",
      ));
    });
  });

  group('bcrypt 2a known answers', () {
    for (final (password, encoded) in bcrypt2aVectors) {
      test(encoded, () {
        expect(bcrypt(utf8.encode(password), encoded), encoded);
      });
    }
    // https://github.com/pyca/bcrypt/blob/main/tests/test_bcrypt.py
    test(r"$2a$05$CCCCCCCCCCCCCCCCCCCCC.E5YPO9kmyuRGyh0XouQYb4YMJKvyOeW", () {
      var password = "U*U";
      var encoded =
          r"$2a$05$CCCCCCCCCCCCCCCCCCCCC.E5YPO9kmyuRGyh0XouQYb4YMJKvyOeW";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$05$CCCCCCCCCCCCCCCCCCCCC.VGOzA784oUp/Z0DY336zx7pLYAy0lwK", () {
      var password = "U*U*";
      var encoded =
          r"$2a$05$CCCCCCCCCCCCCCCCCCCCC.VGOzA784oUp/Z0DY336zx7pLYAy0lwK";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$05$XXXXXXXXXXXXXXXXXXXXXOAcXxm9kjPGEMsLznoKqmqw7tc8WCx4a", () {
      var password = "U*U*U";
      var encoded =
          r"$2a$05$XXXXXXXXXXXXXXXXXXXXXOAcXxm9kjPGEMsLznoKqmqw7tc8WCx4a";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$05$abcdefghijklmnopqrstuu5s2v8.iXieOjg/.AySBTTZIIVFJeBui", () {
      var password = "0123456789abcdefghijklmnopqrstuvwxyz"
          "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
          "chars after 72 are ignored";
      var encoded =
          r"$2a$05$abcdefghijklmnopqrstuu5s2v8.iXieOjg/.AySBTTZIIVFJeBui";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$05$/OK.fbVrR/bpIqNJ5ianF.swQOIzjOiJ9GHEPuhEkvqrUyvWhEMx6", () {
      var password = "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa\xaa"
          "chars after 72 are ignored as usual";
      var encoded =
          r"$2a$05$/OK.fbVrR/bpIqNJ5ianF.swQOIzjOiJ9GHEPuhEkvqrUyvWhEMx6";
      var output = bcrypt(password.codeUnits, encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq", () {
      var password = "\xa3";
      var encoded =
          r"$2a$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq";
      var output = bcrypt(password.codeUnits, encoded);
      expect(output, equals(encoded));
    });

    test(r"$2a$04$tecY.9ylRInW/rAAzXCXPOOlyYeCNzmNTzPDNSIFztFMKbvs/s5XG", () {
      var password =
          "g7\r\x01\xf3\xd4\xd0\xa9JB^\x18\x007P\xb2N\xc7\x1c\xee\x87&\x83C"
          "\x8b\xe8\x18\xc5>\x86\x14/\xd6\xcc\x1cJ\xde\xd7ix\xeb\xdeO\xef"
          "\xe1i\xac\xcb\x03\x96v1' \xd6@.m\xa5!\xa0\xef\xc0(";
      var encoded =
          r"$2a$04$tecY.9ylRInW/rAAzXCXPOOlyYeCNzmNTzPDNSIFztFMKbvs/s5XG";
      var output = bcrypt(password.codeUnits, encoded);
      expect(output, equals(encoded));
    });
  });

  // https://github.com/pyca/bcrypt/blob/main/tests/test_bcrypt.py
  group('bcrypt 2b known answers', () {
    test(r"$2b$04$cVWp4XaNU8a4v1uMRum2SO026BWLIoQMD/TXg5uZV.0P.uO8m3YEm", () {
      var password = "Kk4DQuMMfZL9o";
      var encoded =
          r"$2b$04$cVWp4XaNU8a4v1uMRum2SO026BWLIoQMD/TXg5uZV.0P.uO8m3YEm";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$pQ7gRO7e6wx/936oXhNjrOUNOHL1D0h1N2IDbJZYs.1ppzSof6SPy", () {
      var password = "9IeRXmnGxMYbs";
      var encoded =
          r"$2b$04$pQ7gRO7e6wx/936oXhNjrOUNOHL1D0h1N2IDbJZYs.1ppzSof6SPy";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$SQe9knOzepOVKoYXo9xTteNYr6MBwVz4tpriJVe3PNgYufGIsgKcW", () {
      var password = "xVQVbwa1S0M8r";
      var encoded =
          r"$2b$04$SQe9knOzepOVKoYXo9xTteNYr6MBwVz4tpriJVe3PNgYufGIsgKcW";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$eH8zX.q5Q.j2hO1NkVYJQOM6KxntS/ow3.YzVmFrE4t//CoF4fvne", () {
      var password = "Zfgr26LWd22Za";
      var encoded =
          r"$2b$04$eH8zX.q5Q.j2hO1NkVYJQOM6KxntS/ow3.YzVmFrE4t//CoF4fvne";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$ahiTdwRXpUG2JLRcIznxc.s1.ydaPGD372bsGs8NqyYjLY1inG5n2", () {
      var password = "Tg4daC27epFBE";
      var encoded =
          r"$2b$04$ahiTdwRXpUG2JLRcIznxc.s1.ydaPGD372bsGs8NqyYjLY1inG5n2";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$nQn78dV0hGHf5wUBe0zOFu8n07ZbWWOKoGasZKRspZxtt.vBRNMIy", () {
      var password = "xhQPMmwh5ALzW";
      var encoded =
          r"$2b$04$nQn78dV0hGHf5wUBe0zOFu8n07ZbWWOKoGasZKRspZxtt.vBRNMIy";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$cvXudZ5ugTg95W.rOjMITuM1jC0piCl3zF5cmGhzCibHZrNHkmckG", () {
      var password = "59je8h5Gj71tg";
      var encoded =
          r"$2b$04$cvXudZ5ugTg95W.rOjMITuM1jC0piCl3zF5cmGhzCibHZrNHkmckG";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$YYjtiq4Uh88yUsExO0RNTuEJ.tZlsONac16A8OcLHleWFjVawfGvO", () {
      var password = "wT4fHJa2N9WSW";
      var encoded =
          r"$2b$04$YYjtiq4Uh88yUsExO0RNTuEJ.tZlsONac16A8OcLHleWFjVawfGvO";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$WLTjgY/pZSyqX/fbMbJzf.qxCeTMQOzgL.CimRjMHtMxd/VGKojMu", () {
      var password = "uSgFRnQdOgm4S";
      var encoded =
          r"$2b$04$WLTjgY/pZSyqX/fbMbJzf.qxCeTMQOzgL.CimRjMHtMxd/VGKojMu";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$2moPs/x/wnCfeQ5pCheMcuSJQ/KYjOZG780UjA/SiR.KsYWNrC7SG", () {
      var password = "tEPtJZXur16Vg";
      var encoded =
          r"$2b$04$2moPs/x/wnCfeQ5pCheMcuSJQ/KYjOZG780UjA/SiR.KsYWNrC7SG";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$HrEYC/AQ2HS77G78cQDZQ.r44WGcruKw03KHlnp71yVQEwpsi3xl2", () {
      var password = "vvho8C6nlVf9K";
      var encoded =
          r"$2b$04$HrEYC/AQ2HS77G78cQDZQ.r44WGcruKw03KHlnp71yVQEwpsi3xl2";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$vVYgSTfB8KVbmhbZE/k3R.ux9A0lJUM4CZwCkHI9fifke2.rTF7MG", () {
      var password = "5auCCY9by0Ruf";
      var encoded =
          r"$2b$04$vVYgSTfB8KVbmhbZE/k3R.ux9A0lJUM4CZwCkHI9fifke2.rTF7MG";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$JfoNrR8.doieoI8..F.C1OQgwE3uTeuardy6lw0AjALUzOARoyf2m", () {
      var password = "GtTkR6qn2QOZW";
      var encoded =
          r"$2b$04$JfoNrR8.doieoI8..F.C1OQgwE3uTeuardy6lw0AjALUzOARoyf2m";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$HP3I0PUs7KBEzMBNFw7o3O7f/uxaZU7aaDot1quHMgB2yrwBXsgyy", () {
      var password = "zKo8vdFSnjX0f";
      var encoded =
          r"$2b$04$HP3I0PUs7KBEzMBNFw7o3O7f/uxaZU7aaDot1quHMgB2yrwBXsgyy";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$xnFVhJsTzsFBTeP3PpgbMeMREb6rdKV9faW54Sx.yg9plf4jY8qT6", () {
      var password = "I9VfYlacJiwiK";
      var encoded =
          r"$2b$04$xnFVhJsTzsFBTeP3PpgbMeMREb6rdKV9faW54Sx.yg9plf4jY8qT6";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$WQp9.igoLqVr6Qk70mz6xuRxE0RttVXXdukpR9N54x17ecad34ZF6", () {
      var password = "VFPO7YXnHQbQO";
      var encoded =
          r"$2b$04$WQp9.igoLqVr6Qk70mz6xuRxE0RttVXXdukpR9N54x17ecad34ZF6";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$xgZtlonpAHSU/njOCdKztOPuPFzCNVpB4LGicO4/OGgHv.uKHkwsS", () {
      var password = "VDx5BdxfxstYk";
      var encoded =
          r"$2b$04$xgZtlonpAHSU/njOCdKztOPuPFzCNVpB4LGicO4/OGgHv.uKHkwsS";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$2Siw3Nv3Q/gTOIPetAyPr.GNj3aO0lb1E5E9UumYGKjP9BYqlNWJe", () {
      var password = "dEe6XfVGrrfSH";
      var encoded =
          r"$2b$04$2Siw3Nv3Q/gTOIPetAyPr.GNj3aO0lb1E5E9UumYGKjP9BYqlNWJe";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$7/Qj7Kd8BcSahPO4khB8me4ssDJCW3r4OGYqPF87jxtrSyPj5cS5m", () {
      var password = "cTT0EAFdwJiLn";
      var encoded =
          r"$2b$04$7/Qj7Kd8BcSahPO4khB8me4ssDJCW3r4OGYqPF87jxtrSyPj5cS5m";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$04$VvlCUKbTMjaxaYJ.k5juoecpG/7IzcH1AkmqKi.lIZMVIOLClWAk.", () {
      var password = "J8eHUDuxBB520";
      var encoded =
          r"$2b$04$VvlCUKbTMjaxaYJ.k5juoecpG/7IzcH1AkmqKi.lIZMVIOLClWAk.";
      var output = bcrypt(utf8.encode(password), encoded);
      expect(output, equals(encoded));
    });

    test(r"$2b$10$keO.ZZs22YtygVF6BLfhGOI/JjshJYPp8DZsUtym6mJV2Eha2Hdd.", () {
      var password = [
        125, 62, 179, 254, 241, 139, 160, 230, 40, 162, 76, 122, 113, 195, //
        80, 127, 204, 200, 98, 123, 249, 20, 246, 246, 96, 129, 71, 53, 236,
        29, 135, 16, 191, 167, 225, 125, 73, 55, 32, 150, 223, 99, 242, 191,
        179, 86, 104, 223, 77, 136, 113, 247, 255, 27, 130, 126, 122, 19, 221,
        233, 132, 0, 221, 52
      ];
      var encoded =
          r"$2b$10$keO.ZZs22YtygVF6BLfhGOI/JjshJYPp8DZsUtym6mJV2Eha2Hdd.";
      var output = bcrypt(password, encoded);
      expect(output, equals(encoded));
    });
  });

  group('bcrypt 2y known answers', () {
    test(r"$2y$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq", () {
      var password = "\xa3";
      var encoded =
          r"$2y$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq";
      var output = bcrypt(password.codeUnits, encoded);
      expect(output, equals(encoded));
    });
    test(r"$2y$05$/OK.fbVrR/bpIqNJ5ianF.CE5elHaaO4EbggVDjb8P19RukzXSM3e", () {
      var password = "\xff\xff\xa3";
      var encoded =
          r"$2y$05$/OK.fbVrR/bpIqNJ5ianF.CE5elHaaO4EbggVDjb8P19RukzXSM3e";
      var output = bcrypt(password.codeUnits, encoded);
      expect(output, equals(encoded));
    });
  });

  group('bcrypt high cost known answers', () {
    for (final (password, encoded) in bcryptHighCostVectors) {
      test(encoded, () {
        expect(bcrypt(utf8.encode(password), encoded), encoded);
      });
    }
  }, skip: true);

  group('bcrypt known answers from pyca/bcrypt', () {
    for (final v in bcryptVectors) {
      final n = v[0] as int;
      final encoded = v[1] as String;
      test('$encoded (password length $n)', () {
        final password = _password(n);
        expect(bcrypt(password, encoded), equals(encoded));
        expect(bcryptVerify(encoded, password), isTrue);
      });
    }
  });
}
