// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

// Vector sources:
// - RFC 6986 section 10 (examples 1 and 2), copied as printed. The RFC writes
//   each value as one big number, most significant byte first, which is the
//   reverse of the byte order of the message and of the digest; [_rfc] undoes
//   that.
// - The rest from gostcrypto 1.2.5 (an independent Python implementation):
//     python -c "import gostcrypto; print(gostcrypto.gosthash.new(
//       'streebog512', data=b'abc').hexdigest())"
//   The "quick brown fox" digests also appear on Wikipedia's Streebog page.

/// The bytes of an RFC 6986 hex value, least significant byte first.
Uint8List _rfc(String hex) =>
    Uint8List.fromList(fromHex(hex).reversed.toList());

final m1 = _rfc(
  '32313039383736353433323130393837'
  '36353433323130393837363534333231'
  '30393837363534333231303938373635'
  '343332313039383736353433323130',
);

final m2 = _rfc(
  'fbe2e5f0eee3c820fbeafaebef20fffb'
  'f0e1e0f0f520e0ed20e8ece0ebe5f0f2'
  'f120fff0eeec20f120faf2fee5e2202c'
  'e8f6f3ede220e8e6eee1e8f0f2d1202c'
  'e8f0f2e5e220e5d1',
);

final rfc512 = {
  m1: _rfc(
    '486f64c1917879417fef082b3381a4e2'
    '11c324f074654c38823a7b76f830ad00'
    'fa1fbae42b1285c0352f227524bc9ab1'
    '6254288dd6863dccd5b9f54a1ad0541b',
  ),
  m2: _rfc(
    '28fbc9bada033b1460642bdcddb90c3f'
    'b3e56c497ccd0f62b8a2ad4935e85f03'
    '7613966de4ee00531ae60f3b5a47f8da'
    'e06915d5f2f194996fcabf2622e6881e',
  ),
};

final rfc256 = {
  m1: _rfc(
    '00557be5e584fd52a449b16b0251d05d'
    '27f94ab76cbaa6da890b59d8ef1e159d',
  ),
  m2: _rfc(
    '508f7e553c06501d749a66fc28c6cac0'
    'b005746d97537fa85d9e40904efed29d',
  ),
};

final tests256 = {
  "": "3f539a213e97c802cc229d474c6aa32a825a360b2a933a949fd925208d9ce1bb",
  "a": "ba31099b9cc84ec2a671e9313572378920a705b363b031a1cb4fc03e01ce8df3",
  "abc": "4e2919cf137ed41ec4fb6270c61826cc4fffb660341e0af3688cd0626d23b481",
  "The quick brown fox jumps over the lazy dog":
      "3e7dea7f2384b6c5a3d0e24aaa29c05e89ddd762145030ec22c71a6db8b2c1f4",
  "a" * 63: "c2d359777ece1107df6c6899247fc4cd5492d0e3a60065965acb5a5bf8807dd2",
  "a" * 64: "c2ce0969b6e468445ecfaed89f614178f89cc37ab59523528a58745007f33ab2",
  "a" * 65: "eed69dade400108a57e054f03dd694ab128207cefaae4c56159e13442e3f03f9",
  "a" * 127: "16a3373623efe72f3ffb7675b2aa5f558f09e531442d4f7310246fff78bf8784",
  "a" * 128: "cb8dedf5f959023c061dc6bc233b38e799be507a503ed26ee82c8ae3f340981f",
  "a" * 129: "f472e5d6f628698f2173390316671e99b72f82d426ebffea6335746c14cd4cca",
  "a" * 1000:
      "e770017612ee6f0bd6dc188268c5dd331e08bad7203153b7a606386d486aebd7",
};

final tests512 = {
  "": "8e945da209aa869f0455928529bcae4679e9873ab707b55315f56ceb98bef0a7"
      "362f715528356ee83cda5f2aac4c6ad2ba3a715c1bcd81cb8e9f90bf4c1c1a8a",
  "a": "8b2a40ecab7b7496bc4cc0f773595452baf658849b495acc3ba017206810efb0"
      "0420ccd73fb3297e0f7890941b84ac4a8bc27e3c95e1f97c094609e2136abb7e",
  "abc": "28156e28317da7c98f4fe2bed6b542d0dab85bb224445fcedaf75d46e26d7eb8"
      "d5997f3e0915dd6b7f0aab08d9c8beb0d8c64bae2ab8b3c8c6bc53b3bf0db728",
  "The quick brown fox jumps over the lazy dog":
      "d2b793a0bb6cb5904828b5b6dcfb443bb8f33efc06ad09368878ae4cdc8245b9"
          "7e60802469bed1e7c21a64ff0b179a6a1e0bb74d92965450a0adab69162c00fe",
  "a" * 63: "ab13de67195abaa49dfecd8fbd152c9058bc85fc5d5bb6436b1e91bb2ea1fa42"
      "44efc3b2ab308dbe2d78fb46b4c6304e8e5fc7bc3bfde8e8f277c2407d845448",
  "a" * 64: "613852076ca11156cf7d00f4feef0d5e3198e638f8e20eb02da2f5f7dca5b62d"
      "d9fb88e22e825f727ed6f25e4145dc868d0ef41e3e451e34b780e5547ade0d43",
  "a" * 65: "42baf8f1711d47b6de63559743d09f5e11c9a348bea73b8bb3fe11be0ec0f602"
      "9856d70b936a00f7414b5f1ebd8e2bdaa74f3a893b90978da9cadcb72ae50338",
  "a" * 127: "b831254408b55628135ece203fadfb9d1771123c1a53dd9e6522c478459950e1"
      "c60d30b3b36ed4190c8c6b120f8e1789d15b5ce870e31550cb889824e4387402",
  "a" * 128: "24741e27419b5e5796383cc54a915c5a69322c758f4391f48f2f120d832f840a"
      "82c4a23528d15612febfd2647ce64a97ba6ead9686617876f2d197087b47280f",
  "a" * 129: "14ae98a06eedc746250d75a7c961ae7b058f5408f7c221df81b229935a3f6c13"
      "4c704c6b431eb52b5ebcee51ea83d5f894415166c203ba3c740af1c43f610b5a",
  "a" * 1000: "15b744f8a6131244ed96d4f351f2df78bab88861e1a3c8743123969f8d924da2"
      "4faaf6aec9480007c0a7c9eb41fb000d08c769a1de581597f988c0346ce16c58",
};

Future<String> _streamed(BlockHashBase algo, String input) {
  final stream = Stream.fromIterable(
          List.generate(1 + (input.length >>> 3), (i) => i << 3))
      .map((e) => input.substring(e, min(input.length, e + 8)))
      .map((s) => s.codeUnits);
  return algo.bind(stream).first.then((d) => d.hex());
}

void main() {
  group('Streebog properties', () {
    test('Streebog-512: name', () {
      expect(streebog512.name, 'Streebog-512');
    });

    test('Streebog-256: name', () {
      expect(streebog256.name, 'Streebog-256');
    });
  });

  group('Streebog known answers', () {
    test('Streebog-512: RFC 6986 examples', () {
      rfc512.forEach((input, output) {
        expect(streebog512.convert(input).bytes, output);
      });
    });

    test('Streebog-512: with known cases', () {
      tests512.forEach((input, output) {
        expect(streebog512sum(input), output, reason: 'length ${input.length}');
      });
    });

    test('Streebog-256: RFC 6986 examples', () {
      rfc256.forEach((input, output) {
        expect(streebog256.convert(input).bytes, output);
      });
    });

    test('Streebog-256: with known cases', () {
      tests256.forEach((input, output) {
        expect(streebog256sum(input), output, reason: 'length ${input.length}');
      });
    });
  });

  group('Streebog paths agree', () {
    test('Streebog-512: with stream', () async {
      for (final entry in tests512.entries) {
        expect(await _streamed(streebog512, entry.key), entry.value);
      }
    });

    test('Streebog-512: as a List<int> that is not a Uint8List', () {
      final input = List<int>.of(m2);
      expect(streebog512.convert(input).bytes, rfc512[m2]);
    });

    test('Streebog-512: reset restores the initial state', () {
      final sink = streebog512.createSink();
      sink.add(m1);
      final first = sink.digest().bytes;
      sink.reset();
      sink.add(m1);
      expect(sink.digest().bytes, first);
      expect(first, rfc512[m1]);
    });

    test('Streebog-256: with stream', () async {
      for (final entry in tests256.entries) {
        expect(await _streamed(streebog256, entry.key), entry.value);
      }
    });

    test('Streebog-256: uppercase hex', () {
      expect(streebog256sum('abc', Codecs.utf8, true),
          tests256['abc']!.toUpperCase());
    });

    test('Streebog-256: reset restores the initial state', () {
      final sink = streebog256.createSink();
      sink.add(m2);
      final first = sink.digest().bytes;
      sink.reset();
      sink.add(m2);
      expect(sink.digest().bytes, first);
      expect(first, rfc256[m2]);
    });

    test('input types agree: streebog512.convert(b).hex()', () {
      expectInputTypesAgree((b) => streebog512.convert(b).hex());
    });

    test('input types agree: streebog256.convert(b).hex()', () {
      expectInputTypesAgree((b) => streebog256.convert(b).hex());
    });
  });

  group('Streebog rejection', () {
    test('StreebogHash rejects digest lengths other than 32 and 64', () {
      for (int i = 0; i <= 100; i++) {
        if (i == 32 || i == 64) {
          expect(StreebogHash(i).hashLength, i);
        } else {
          expect(
              () => StreebogHash(i),
              throwsWith<ArgumentError>(
                  'Invalid argument (hashLength): The digest length must be 32 or 64: $i'),
              reason: '$i');
        }
      }
    });

    // The block is read without bounds checks on the VM, so an offset that
    // does not leave 64 bytes in it is refused before any byte is read.
    test(r'$update throws for an offset without 64 bytes after it', () {
      final sink = StreebogHash(64);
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
