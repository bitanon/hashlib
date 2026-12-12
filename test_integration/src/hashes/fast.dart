import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void fastHashes() {
  section('xxHash and Rapidhash');
  final secret = List<int>.generate(192, (i) => (i * 7) & 0xFF);

  hashApi(xxh32, 4, sum: xxh32sum);
  hashApi(XXHash32(42), 4);
  hashApi(xxh32.withSeed(42), 4);
  hashApi(xxh64, 8, sum: xxh64sum);
  hashApi(XXHash64(42), 8);
  hashApi(xxh64.withSeed(42), 8);
  hashApi(xxh3, 8, sum: xxh3sum);
  hashApi(xxh3_64, 8);
  hashApi(XXH3(seed: 42), 8);
  hashApi(xxh3.withSeed(42).withSecret(secret), 8);
  hashApi(xxh128, 16, sum: xxh128sum);
  hashApi(xxh3_128, 16);
  hashApi(XXH128(seed: 42), 16);
  hashApi(xxh128.withSecret(secret).withSeed(42), 16);
  hashApi(rapidhash, 8);
  hashApi(Rapidhash(42), 8);
  hashApi(rapidhash.withSeed(42), 8);

  // integer codes and their accessors
  check('xxh32code', xxh32code(text), xxh32.string(text).number(32));
  check('xxh64code', xxh64code(text), xxh64.string(text).number());
  check('xxh3code', xxh3code(text), xxh3.string(text).number());
  // the int of a byte list, without a digest
  check('XXH3.code', xxh3.code(text), xxh3code(text));
  check('xxh3.codeBytes', xxh3.codeBytes(data), xxh3.convert(data).number());
  check('XXH3.codeBytes with a secret', XXH3(secret: secret).codeBytes(data),
      XXH3(secret: secret).convert(data).number());
  check('rapidhashCode', rapidhashCode(text), rapidhash.string(text).number());
  run('rapidhashSum', () => rapidhashSum(text));
  check(
      'seed',
      [
        XXHash32(7).seed,
        XXHash64(7).seed,
        XXH3(seed: 7).seed,
        XXH128(seed: 7).seed,
        Rapidhash(7).seed
      ].join(),
      '77777');
  check('secret', XXH3(secret: secret).secret?.length, 192);
  check('XXH128.secret', XXH128(secret: secret).secret?.length, 192);
}
