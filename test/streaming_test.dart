// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

// Every sink copies input differently: byte by byte from a `List<int>`, and
// with `setRange` from a `Uint8List` (VM and wasm). Feeding random-sized
// chunks of both types must give the digest of the whole input at once; that
// one-shot digest is checked against cited vectors in each algorithm's test.

final _key = Uint8List.fromList(List.generate(32, (i) => i * 7 + 1));

final _algorithms = <String, HashBase>{
  'MD4': md4,
  'MD5': md5,
  'SHA-1': sha1,
  'SHA-256': sha256,
  'SHA-512': sha512,
  'SHA3-256': sha3_256,
  'Keccak-256': keccak256,
  'SHAKE-128': shake128.of(100),
  'RIPEMD-128': ripemd128,
  'RIPEMD-160': ripemd160,
  'RIPEMD-256': ripemd256,
  'RIPEMD-320': ripemd320,
  'SM3': sm3,
  'Whirlpool': whirlpool,
  'BLAKE2b': blake2b512,
  'BLAKE2b (keyed)': blake2b512.mac.by(_key),
  'BLAKE2s': blake2s256,
  'BLAKE3': blake3,
  'Poly1305': poly1305.by(_key),
  'XXH32': xxh32,
  'XXH64': xxh64,
  'XXH3': xxh3,
  'XXH128': xxh128,
  'Rapidhash': rapidhash,
  'CRC16': crc16,
  'CRC32': crc32,
  'CRC64': crc64,
  'Adler-32': adler32,
  'HMAC(SHA-256)': sha256.hmac.by(_key),
};

String _streamed(HashBase algo, List<int> data, Random random) {
  final sink = algo.createSink();
  for (int i = 0; i < data.length;) {
    // mostly short chunks, so they straddle block boundaries often
    final n = min(data.length - i, random.nextInt(random.nextBool() ? 9 : 300));
    final part = data.sublist(i, i + n);
    sink.add(random.nextBool() ? Uint8List.fromList(part) : part);
    i += n;
  }
  return sink.digest().hex();
}

void main() {
  final random = Random(7);
  final lengths = [0, 1, 15, 16, 63, 64, 65, 127, 128, 129, 255, 256, 1025];
  group('streamed in mixed Uint8List and List<int> chunks', () {
    _algorithms.forEach((name, algo) {
      test(name, () {
        for (final n in [...lengths, for (int i = 0; i < 20; i++) 1 + i * 37]) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          final whole = algo.convert(data).hex();
          for (int seed = 0; seed < 3; seed++) {
            expect(_streamed(algo, data, Random(n * 31 + seed)), whole,
                reason: 'length: $n, seed: $seed');
          }
        }
      });
    });
  });
}
