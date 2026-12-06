import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void sha3AndKeccak() {
  section('SHA-3, Keccak and SHAKE');
  hashApi(sha3_224, 28, sum: sha3_224sum);
  hashApi(sha3_256, 32, sum: sha3_256sum);
  hashApi(sha3_384, 48, sum: sha3_384sum);
  hashApi(sha3_512, 64, sum: sha3_512sum);
  hashApi(keccak224, 28, sum: keccak224sum);
  hashApi(keccak256, 32, sum: keccak256sum);
  hashApi(keccak384, 48, sum: keccak384sum);
  hashApi(keccak512, 64, sum: keccak512sum);

  hashApi(shake128.of(20), 20, sum: (s) => shake128sum(s, 20));
  hashApi(Shake256(20), 20, sum: (s) => shake256sum(s, 20));
  check('Shake128.outputSizeInBytes', Shake128(20).outputSizeInBytes, 20);
  final presets = <HashBase, int>{
    shake128_128: 16,
    shake128_160: 20,
    shake128_224: 28,
    shake128_256: 32,
    shake128_384: 48,
    shake128_512: 64,
    shake256_128: 16,
    shake256_160: 20,
    shake256_224: 28,
    shake256_256: 32,
    shake256_384: 48,
    shake256_512: 64,
  };
  presets.forEach((algo, bytes) => hashApi(algo, bytes));

  run('shake128generator', () => shake128generator().take(8).toList());
  run('shake256generator', () => shake256generator(pw).take(8).toList());
}
