// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:io';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:pointycastle/digests/whirlpool.dart' as pc_whirlpool;
import 'package:test/test.dart';

// PointyCastle 4.0.0 counts a zero-length update as a carry into the
// message length, so it hashes an empty message to 1e6c2978... instead of
// the ISO/IEC 10118-3 value 19fa61d7...; skip the update when it is empty.
Uint8List _pc(Uint8List data) {
  final digest = pc_whirlpool.WhirlpoolDigest();
  final out = Uint8List(digest.digestSize);
  if (data.isNotEmpty) {
    digest.update(data, 0, data.length);
  }
  digest.doFinal(out, 0);
  return out;
}

void main() {
  group('Whirlpool comparison', () {
    test('with pointy-castle', () {
      for (int i = 0; i < 100; ++i) {
        final data = randomBytes(i);
        expect(
          whirlpool.convert(data).hex(),
          toHex(_pc(data)),
          reason: 'Message: "${String.fromCharCodes(data)}" [${data.length}]',
        );
      }
    });

    test('for a file sync', () {
      var file = File('LICENSE');
      var hash = _pc(file.readAsBytesSync());
      var hash2 = whirlpool.fileSync(file);
      expect(hash2.hex(), toHex(hash));
    }, tags: 'vm-only');
  });
}
