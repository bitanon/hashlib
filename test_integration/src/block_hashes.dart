import 'package:hashlib/hashlib.dart';

import 'common.dart';

void blockHashes() {
  section('Block hashes');
  final algorithms = <String, HashBase>{
    'MD2': md2,
    'MD4': md4,
    'MD5': md5,
    'SHA-1': sha1,
    'SHA-224': sha224,
    'SHA-256': sha256,
    'SHA-384': sha384,
    'SHA-512': sha512,
    'SHA-512/224': sha512t224,
    'SHA-512/256': sha512t256,
    'SHA3-224': sha3_224,
    'SHA3-256': sha3_256,
    'SHA3-384': sha3_384,
    'SHA3-512': sha3_512,
    'Keccak-224': keccak224,
    'Keccak-256': keccak256,
    'Keccak-384': keccak384,
    'Keccak-512': keccak512,
    'SHAKE-128/20': shake128.of(20),
    'SHAKE-256/20': shake256.of(20),
    'SHAKE-128/256': shake128_256,
    'SHAKE-256/512': shake256_512,
    'BLAKE2s-128': blake2s128,
    'BLAKE2s-256': blake2s256,
    'BLAKE2b-160': blake2b160,
    'BLAKE2b-512': blake2b512,
    'BLAKE3': blake3,
    'BLAKE3/64': blake3.of(64),
    'RIPEMD-128': ripemd128,
    'RIPEMD-160': ripemd160,
    'RIPEMD-256': ripemd256,
    'RIPEMD-320': ripemd320,
    'SM3': sm3,
    'XXH32': xxh32,
    'XXH64': xxh64,
    'XXH3': xxh3,
    'XXH128': xxh128,
    'Rapidhash': rapidhash,
  };
  algorithms.forEach((name, algo) => show(name, algo.string(text)));

  // the `<name>sum` shortcuts give the same hex as `<name>.string()`
  check('md5sum', md5sum(text), md5.string(text).hex());
  check('sha1sum', sha1sum(text), sha1.string(text).hex());
  check('sha256sum', sha256sum(text), sha256.string(text).hex());
  check('sha3_512sum', sha3_512sum(text), sha3_512.string(text).hex());
  check('ripemd160sum', ripemd160sum(text), ripemd160.string(text).hex());
  check('sm3sum', sm3sum(text), sm3.string(text).hex());
  check(
      'shake128sum', shake128sum(text, 20), shake128.of(20).string(text).hex());
  check('xxh64sum', xxh64sum(text), xxh64.string(text).hex());
  check('xxh3sum', xxh3sum(text), xxh3.string(text).hex());
  check('xxh128sum', xxh128sum(text), xxh128.string(text).hex());
  check('blake3sum', blake3sum(text), blake3.string(text).hex());
  check('xxh32code', xxh32code(text), xxh32.string(text).number(32));

  // RFC 1321, RFC 6234, FIPS 202 and ISO/IEC 10118-3 vectors for "abc"
  check('MD5 "abc"', md5sum('abc'), '900150983cd24fb0d6963f7d28e17f72');
  check('SHA-256 "abc"', sha256sum('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  check('SHA3-256 "abc"', sha3_256sum('abc'),
      '3a985da74fe225b2045c172d6bd390bd855f086e3e9d525b46bfe24511431532');
  check('RIPEMD-160 "abc"', ripemd160sum('abc'),
      '8eb208f7e05d987a9b044a8e98c6b087f15a0bfc');
  // GB/T 32905-2016, example 1
  check('SM3 "abc"', sm3sum('abc'),
      '66c7f0f462eeedd9d1f2d46bdc10e4e24167c4875cf2f7a2297da02b8f4ba8e0');
  // RFC 7693, appendix A
  check(
      'BLAKE2b-512 "abc"',
      blake2b512.string('abc').hex(),
      'ba80a53f981c4d0d6a2797b69f12f6e94c212f14685ac4b74b12bb6fdbffa2d1'
          '7d87c5392aab792dc252d5de4533cc9518d38aa8dbf1925ab92386edd4009923');
  // BLAKE3 test_vectors.json, input_len 0
  check('BLAKE3 ""', blake3sum(''),
      'af1349b9f5f9a1a6a0404dea36dcc9499bcb25c9adc112b7cc9a93cae41f3262');
}
