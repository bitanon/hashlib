import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void blake() {
  section('BLAKE2 and BLAKE3');
  hashApi(blake2s128, 16);
  hashApi(blake2s160, 20);
  hashApi(blake2s224, 28);
  hashApi(blake2s256, 32);
  hashApi(blake2b160, 20);
  hashApi(blake2b256, 32);
  hashApi(blake2b384, 48);
  hashApi(blake2b512, 64);
  hashApi(Blake2s(32, salt: List.filled(8, 1), aad: List.filled(8, 2)), 32);
  hashApi(Blake2b(32, salt: List.filled(16, 1), aad: List.filled(16, 2)), 32);
  check('Blake2b.digestSize', Blake2b(40).digestSize, 40);

  hashApi(blake3, 32, sum: blake3sum);
  hashApi(blake3.of(64), 64);
  hashApi(blake3.deriveKey('hashlib integration 2026'), 32);
  check('Blake3.outputLength', blake3.of(64).outputLength, 64);

  // the sinks can also be created directly
  final key32 = List<int>.generate(32, (i) => i);
  final sinks = <String, HashDigestSink>{
    'Blake2bHash': Blake2bHash(32, key: pw),
    'Blake2sHash': Blake2sHash(32, key: pw),
    'Blake3Hash': Blake3Hash(),
    'Blake3Hash.keyed': Blake3Hash.keyed(key32),
    'Blake3Hash.deriveKey': Blake3Hash.deriveKey(iv, 48),
  };
  sinks.forEach((name, sink) {
    run(name, () {
      sink.add(data);
      return sink.digest().hex();
    });
  });
}
