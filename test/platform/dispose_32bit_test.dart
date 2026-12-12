// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/src/algorithms/blake2/blake2b_32bit.dart' as blake2b;
import 'package:hashlib/src/algorithms/keccak/keccak_32bit.dart' as keccak;
import 'package:hashlib/src/algorithms/md2/md2_32bit.dart' as md2;
import 'package:hashlib/src/algorithms/md5_32bit.dart' as md5;
import 'package:hashlib/src/algorithms/poly1305/poly1305_32bit.dart' as poly;
import 'package:hashlib/src/algorithms/rapidhash/rapidhash_32bit.dart' as rapid;
import 'package:hashlib/src/algorithms/sha2/sha2.dart' show SHA512Hash;
import 'package:hashlib/src/algorithms/sha2/sha2_1024_32bit.dart' as sha2;
import 'package:hashlib/src/algorithms/streebog/streebog_32bit.dart' as gost;
import 'package:hashlib/src/algorithms/whirlpool/whirlpool_32bit.dart' as wp;
import 'package:hashlib/src/algorithms/xxh3/xxh3_128_32bit.dart' as xxh128;
import 'package:hashlib/src/algorithms/xxh3/xxh3_64_32bit.dart' as xxh3;
import 'package:hashlib/src/algorithms/xxh64/xxh64_32bit.dart' as xxh64;
import 'package:test/test.dart';

// The dispose of the 32-bit twins, which the web runs. Each private array
// they zero is checked by walking the fields in a scratch program; here the
// buffer, the throws and the digest already returned.

final _input = Uint8List.fromList(List.generate(300, (i) => 1 + i % 251));
final _key = Uint8List.fromList(List.generate(32, (i) => 0x80 | i));

final _sinks = <String, BlockHashSink Function()>{
  'BLAKE2b MAC': () => blake2b.Blake2bHash(64, key: _key),
  'SHA3-256': () => keccak.KeccakHash(stateSize: 32, paddingByte: 0x06),
  'MD2': () => md2.MD2Hash(),
  'MD5': () => md5.MD5Hash(),
  'Poly1305': () => poly.Poly1305Sink(_key),
  'Rapidhash': () => rapid.RapidhashSink(7),
  'SHA-512': () => sha2.SHA2of1024(seed: SHA512Hash().seed, hashLength: 64),
  'Streebog-512': () => gost.StreebogHash(64),
  'Whirlpool': () => wp.WhirlpoolHash(),
  'XXH3': () => xxh3.XXH3Sink64bit(seed: 5),
  'XXH128': () => xxh128.XXH3Sink128bit(seed: 5),
  'XXH64': () => xxh64.XXHash64Sink(5),
};

void main() {
  for (final entry in _sinks.entries) {
    test('${entry.key}: dispose zeroes the sink and makes it unusable', () {
      final expected = (entry.value()..add(_input)).digest().bytes;
      final sink = entry.value()..add(_input);
      final digest = sink.digest();
      sink.reset();
      sink.add(_input);
      sink.dispose();
      expect(digest.bytes, equals(expected));
      expect(sink.buffer.every((x) => x == 0), isTrue);
      expect(sink.pos, 0);
      expect(sink.messageLength, 0);
      expect(() => sink.add([1]), throwsStateError);
      expect(() => sink.digest(), throwsStateError);
      expect(() => sink.reset(), throwsStateError);
    });
  }
}
