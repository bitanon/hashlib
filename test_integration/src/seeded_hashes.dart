import 'package:hashlib/hashlib.dart';

import 'common.dart';

void seededHashes() {
  section('Seeds, keys and salts');
  final secret = List<int>.generate(192, (i) => (i * 7) & 0xFF);
  show('XXH32 seed=42', XXHash32(42).string(text));
  show('XXH64 seed=42', XXHash64(42).string(text));
  show('XXH3 seed=42', XXH3(seed: 42).string(text));
  show('XXH3 secret', XXH3(secret: secret).string(text));
  show('XXH128 seed=42', XXH128(seed: 42).string(text));
  show('XXH128 secret', XXH128(secret: secret).string(text));
  show('Rapidhash seed=42', Rapidhash(42).string(text));
  final b2b = Blake2b(32, salt: List.filled(16, 1), aad: List.filled(16, 2));
  show('BLAKE2b-256 salt+aad', b2b.string(text));
  final b2s = Blake2s(32, salt: List.filled(8, 1), aad: List.filled(8, 2));
  show('BLAKE2s-256 salt+aad', b2s.string(text));
  check('seed changes XXH64', XXHash64(42).string(text) == xxh64.string(text),
      false);
  check('salt changes BLAKE2b', b2b.string(text) == blake2b256.string(text),
      false);
  check('Rapidhash withSeed', rapidhash.withSeed(42).string(text),
      Rapidhash(42).string(text));
  // https://github.com/Cyan4973/xxHash, the hashes of empty input with seed 0
  check('XXH32 ""', XXHash32(0).convert([]).hex(), '02cc5d05');
  check('XXH64 ""', XXHash64(0).convert([]).hex(), 'ef46db3751d8e999');
}
