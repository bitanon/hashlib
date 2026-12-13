// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// The first eight vectors and the million 'a' are the ISO/IEC 10118-3 test
// vectors, as distributed with the Whirlpool reference implementation
// (`iso-test-vectors.txt`). OpenSSL 3.2.1 gives the same values.
//
// The repeated-'a' vectors at the padding and block boundaries, and the
// HMAC vectors, come from OpenSSL 3.2.1:
//   python -c "print('a'*N,end='')" | openssl dgst -whirlpool -provider legacy
//   printf '%s' "<message>" | openssl dgst -whirlpool -provider legacy \
//     -hmac "<key>"
final tests = {
  "": "19fa61d75522a4669b44e39c1d2e1726c530232130d407f89afee0964997f7a7"
      "3e83be698b288febcf88e3e03c4f0757ea8964e59b63d93708b138cc42a66eb3",
  "a": "8aca2602792aec6f11a67206531fb7d7f0dff59413145e6973c45001d0087b42"
      "d11bc645413aeff63a42391a39145a591a92200d560195e53b478584fdae231a",
  "abc": "4e2448a4c6f486bb16b6562c73b4020bf3043e3a731bce721ae1b303d97e6d4c"
      "7181eebdb6c57e277d0e34957114cbd6c797fc9d95d8b582d225292076d4eef5",
  "message digest":
      "378c84a4126e2dc6e56dcc7458377aac838d00032230f53ce1f5700c0ffb4d3b"
          "8421557659ef55c106b4b52ac5a4aaa692ed920052838f3362e86dbd37a8903e",
  "abcdefghijklmnopqrstuvwxyz":
      "f1d754662636ffe92c82ebb9212a484a8d38631ead4238f5442ee13b8054e41b"
          "08bf2a9251c30b6a0b8aae86177ab4a6f68f673e7207865d5d9819a3dba4eb3b",
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789":
      "dc37e008cf9ee69bf11f00ed9aba26901dd7c28cdec066cc6af42e40f82f3a1e"
          "08eba26629129d8fb7cb57211b9281a65517cc879d7b962142c65f5a7af01467",
  "12345678901234567890123456789012345678901234567890123456789012345678901234567890":
      "466ef18babb0154d25b9d38a6414f5c08784372bccb204d6549c4afadb601429"
          "4d5bd8df2a6c44e538cd047b2681a51a2c60481e88c5a20b2c2a80cf3a9a083b",
  "The quick brown fox jumps over the lazy dog":
      "b97de512e91e3828b40d2b0fdce9ceb3c4a71f9bea8d88e75c4fa854df36725f"
          "d2b52eb6544edcacd6f8beddfea403cb55ae31f03ad62a5ef54e42ee82c3fb35",
  List.filled(31, "a").join():
      "698d25826e50bfd1f4e67a1ddbe0d40fac00c4b8f49bd17f706e2f4c5c813249"
          "a8a2b771acec2a7425c20406acbc672a2bc83a62150af78f0d804d382658af05",
  List.filled(32, "a").join():
      "661fe85e302a100bc85048438a734d219e0c006c8464f10eb2281194db21d3b2"
          "36fabb497818f63511a63be7e1c5ea4009a0f937040f4bc080a68a2fff589dab",
  List.filled(33, "a").join():
      "d547ada2351b1985947133a7a638ddd9d7fe0efd3838c9aef606be5e6a86b72b"
          "c356e4c66d0a53556685bd825b8c60c4acdd437dacbf69ac35fc946d30c66c48",
  List.filled(63, "a").join():
      "dca98612630df22697eedc2f25976f52304a5de1b320311b52642c8bbf3896ab"
          "a26066b65f9aa212219f6535ece25b418013fdb9590a48f2dd3df63f33fa7b68",
  List.filled(64, "a").join():
      "3ab1400670b9c37bc24274578aac331eb7150167c598c6c247bcdd8ae54be548"
          "470fcdc3718f276cebc324d2c9b35b6b4748d9a26985d9b79563f7e2890da38a",
  List.filled(65, "a").join():
      "4cf0a9f4bdcbe068aaf8fe2217ff1b812d76df2344cd63a976182ca6aa19f3d4"
          "98cedec7cfecac6ac37402884f50068d269f6781684e1f261189b42ba8581d42",
  List.filled(128, "a").join():
      "1c46b0b72c3cedeacbe2c964729d96510baf44f490a0ec42259bf574d8110f24"
          "7c0bfd14aae2423ab56a48c5a1329fef1d657acd06ce5118450347263d56896d",
  List.filled(1000, "a").join():
      "fe24b173807796fdac15ebcaf5769f661695601ffeb64490ec0eecd30bd5b2c3"
          "773b36d4edaf3175378b8df114e9496c833ef13606e7ab3d455681e98ecc818f",
};

void main() {
  group('Whirlpool properties', () {
    test('name', () {
      expect(whirlpool.name, 'Whirlpool');
    });
  });

  group('Whirlpool known answers', () {
    test('with empty string', () {
      expect(whirlpoolsum(""), tests[""]);
    });

    test('with single letter', () {
      expect(whirlpoolsum("a"), tests["a"]);
    });

    test('with few letters', () {
      expect(whirlpoolsum("abc"), tests["abc"]);
    });

    test('with known cases', () {
      tests.forEach((key, value) {
        expect(whirlpoolsum(key), value, reason: 'length: ${key.length}');
      });
    });

    test('with 1 million "a"', () {
      expect(
        whirlpoolsum(List.filled(1000000, "a").join()),
        "0c99005beb57eff50a7cf005560ddf5d29057fd86b20bfd62deca0f1ccea4af5"
        "1fc15490eddc47af32bb2b66c34ff9ad8c6008ad677f77126953b226e4ed8b01",
      );
    }, skip: true);

    test('HMAC-Whirlpool', () {
      const msg = 'The quick brown fox jumps over the lazy dog';
      final mac = whirlpool.hmac.byString('key');
      const expected =
          '7f7192e3a155cb6a8171584ba146882f26821658112dfd2601272db013517a31'
          'e573637d146584596f86a884eb0decc9514dde000ecf2476dc5d436a92197527';
      expect(mac.string(msg).hex(), expected);
      // the second use restores the saved key state
      expect(mac.string(msg).hex(), expected);
    });

    test('HMAC-Whirlpool with a key longer than a block', () {
      final mac = whirlpool.hmac.byString(List.filled(100, 'k').join());
      expect(
        mac.string('The quick brown fox jumps over the lazy dog').hex(),
        'c21bb2e656dd4c6507594e1931fdb4c5e55e0977b9becfac00a0d3903b79dfad'
        '79b7914cc5ff87cf3548982267db0bba86c5c2b5919e3f04d3f201be74aa1ddb',
      );
    });
  });

  group('Whirlpool paths agree', () {
    test('uppercase output', () {
      expect(
          whirlpoolsum("abc", Codecs.utf8, true), tests["abc"]!.toUpperCase());
    });

    test('with stream', () async {
      for (final entry in tests.entries) {
        final stream = Stream.fromIterable(
                List.generate(1 + (entry.key.length >>> 3), (i) => i << 3))
            .map((e) => entry.key.substring(e, min(entry.key.length, e + 8)))
            .map((s) => s.codeUnits);
        final result = await whirlpool.bind(stream).first;
        expect(result.hex(), entry.value);
      }
    });

    test('sink reuse after reset', () {
      final sink = whirlpool.createSink();
      for (final entry in tests.entries) {
        sink.reset();
        sink.add(entry.key.codeUnits);
        expect(sink.digest().hex(), entry.value);
      }
    });

    test('input types agree: whirlpool.convert(b).hex()', () {
      expectInputTypesAgree((b) => whirlpool.convert(b).hex());
    });
  });

  group('Whirlpool rejection', () {
    // The block is read without bounds checks on the VM, so an offset that
    // does not leave 64 bytes in it is refused before any byte is read.
    test(r'$update throws for an offset without 64 bytes after it', () {
      final sink = whirlpool.createSink();
      expect(
          () => sink.$update(Uint8List(128), -1),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Not in inclusive range 0..64: -1'));
      expect(
          () => sink.$update(Uint8List(128), 65),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Not in inclusive range 0..64: 65'));
      expect(
          () => sink.$update(Uint8List(63)),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Valid value range is empty: 0'));
    });
  });
}
