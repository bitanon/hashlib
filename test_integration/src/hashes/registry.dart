import 'package:hashlib/hashlib.dart';

import '../harness.dart';

/// One instance of every hash, checksum and MAC that hashlib exports, for
/// the sections that run the same flow through all of them.
final allAlgorithms = <HashBase>[
  md2, md4, md5, sha1, sha224, sha256, sha384, sha512, sha512t224, //
  sha512t256, sha3_224, sha3_256, sha3_384, sha3_512, keccak224, keccak256,
  keccak384, keccak512, shake128_256, shake256_512, shake128.of(100),
  blake2s256, blake2b512, Blake2b(20), blake3, blake3.of(100),
  ripemd128, ripemd160, ripemd256, ripemd320, sm3, streebog256, streebog512,
  whirlpool, xxh32, xxh64, xxh3, xxh128, XXH3(seed: 7), rapidhash,
  crc16, crc32, crc64, CRC32(CRC32Params.castagnoli), adler32,
  sha256.hmac.by(pw), sha3_256.hmac.by(pw), blake2b256.mac.by(pw),
  blake2s256.mac.by(pw), blake3.mac.by(List.filled(32, 7)),
  poly1305.by(List.filled(32, 9)),
];
