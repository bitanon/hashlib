// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:io';

import 'package:hashlib/hashlib.dart';
import 'package:microbench/microbench.dart';

import '_common.dart';
import 'adler32.dart' as adler32;
import 'argon2.dart' as argon2;
import 'bcrypt.dart' as bcrypt;
import 'blake2b.dart' as blake2b;
import 'blake2s.dart' as blake2s;
import 'blake3.dart' as blake3;
import 'crc16.dart' as crc16;
import 'crc32.dart' as crc32;
import 'crc64.dart' as crc64;
import 'hkdf.dart' as hkdf;
import 'hmac_md5.dart' as md5_hmac;
import 'hmac_sha1.dart' as sha1_hmac;
import 'hmac_sha256.dart' as sha256_hmac;
import 'hmac_sha512.dart' as sha512_hmac;
import 'hotp.dart' as hotp;
import 'keccak224.dart' as keccak224;
import 'keccak256.dart' as keccak256;
import 'keccak384.dart' as keccak384;
import 'keccak512.dart' as keccak512;
import 'md2.dart' as md2;
import 'md4.dart' as md4;
import 'md5.dart' as md5;
import 'pbkdf2.dart' as pbkdf2;
import 'poly1305.dart' as poly1305;
import 'rapidhash.dart' as rapidhash;
import 'ripemd128.dart' as ripemd128;
import 'ripemd160.dart' as ripemd160;
import 'ripemd256.dart' as ripemd256;
import 'ripemd320.dart' as ripemd320;
import 'scrypt.dart' as scrypt;
import 'sha1.dart' as sha1;
import 'sha224.dart' as sha224;
import 'sha256.dart' as sha256;
import 'sha3_224.dart' as sha3_224;
import 'sha3_256.dart' as sha3_256;
import 'sha3_384.dart' as sha3_384;
import 'sha3_512.dart' as sha3_512;
import 'sha384.dart' as sha384;
import 'sha512.dart' as sha512;
import 'sha512_224.dart' as sha512_224;
import 'sha512_256.dart' as sha512_256;
import 'shake128.dart' as shake128;
import 'shake256.dart' as shake256;
import 'sm3.dart' as sm3;
import 'streebog256.dart' as streebog256;
import 'streebog512.dart' as streebog512;
import 'totp.dart' as totp;
import 'uuid.dart' as uuid;
import 'whirlpool.dart' as whirlpool;
import 'xxh128.dart' as xxh128;
import 'xxh3.dart' as xxh3;
import 'xxh32.dart' as xxh32;
import 'xxh64.dart' as xxh64;

// ---------------------------------------------------------------------
// Groups
// ---------------------------------------------------------------------

/// Every hash, HMAC and checksum group, with its rows for a message of
/// `size` bytes. hashlib comes first in each, so it is the baseline of the
/// ratios. A group is built only when its column is measured: building every
/// input up front kept gigabytes alive, and the garbage collector then
/// charged that heap to the libraries that allocate.
final hashFunctions = <String, List<Benchmark> Function(int size)>{
  "MD5": (size) => [
        md5.HashlibBenchmark(size),
        md5.CryptoBenchmark(size),
        md5.HashBenchmark(size),
        md5.PointyCastleBenchmark(size),
      ],
  "HMAC(MD5)": (size) => [
        md5_hmac.HashlibBenchmark(size),
        md5_hmac.CryptoBenchmark(size),
        md5_hmac.HashBenchmark(size),
      ],
  "SHA-1": (size) => [
        sha1.HashlibBenchmark(size),
        sha1.CryptoBenchmark(size),
        sha1.PointyCastleBenchmark(size),
        sha1.HashBenchmark(size),
        sha1.CryptographyBenchmark(size),
      ],
  "HMAC(SHA-1)": (size) => [
        sha1_hmac.HashlibBenchmark(size),
        sha1_hmac.CryptoBenchmark(size),
        sha1_hmac.CryptographyBenchmark(size),
      ],
  "SHA-224": (size) => [
        sha224.HashlibBenchmark(size),
        sha224.CryptoBenchmark(size),
        sha224.HashBenchmark(size),
        sha224.PointyCastleBenchmark(size),
        sha224.CryptographyBenchmark(size),
      ],
  "SHA-256": (size) => [
        sha256.HashlibBenchmark(size),
        sha256.CryptoBenchmark(size),
        sha256.HashBenchmark(size),
        sha256.PointyCastleBenchmark(size),
        sha256.CryptographyBenchmark(size),
      ],
  "HMAC(SHA-256)": (size) => [
        sha256_hmac.HashlibBenchmark(size),
        sha256_hmac.CryptoBenchmark(size),
        sha256_hmac.CryptographyBenchmark(size),
      ],
  "SHA-384": (size) => [
        sha384.HashlibBenchmark(size),
        sha384.CryptoBenchmark(size),
        sha384.HashBenchmark(size),
        sha384.PointyCastleBenchmark(size),
        sha384.CryptographyBenchmark(size),
      ],
  "SHA-512": (size) => [
        sha512.HashlibBenchmark(size),
        sha512.CryptoBenchmark(size),
        sha512.HashBenchmark(size),
        sha512.PointyCastleBenchmark(size),
        sha512.CryptographyBenchmark(size),
      ],
  "HMAC(SHA-512)": (size) => [
        sha512_hmac.HashlibBenchmark(size),
        sha512_hmac.CryptoBenchmark(size),
        sha512_hmac.CryptographyBenchmark(size),
      ],
  "SHA-512/224": (size) => [
        sha512_224.HashlibBenchmark(size),
        sha512_224.CryptoBenchmark(size),
        sha512_224.PointyCastleBenchmark(size),
      ],
  "SHA-512/256": (size) => [
        sha512_256.HashlibBenchmark(size),
        sha512_256.CryptoBenchmark(size),
        sha512_256.PointyCastleBenchmark(size),
      ],
  "SHA3-224": (size) => [
        sha3_224.HashlibBenchmark(size),
        sha3_224.PointyCastleBenchmark(size),
        sha3_224.Sha3Benchmark(size),
      ],
  "SHA3-256": (size) => [
        sha3_256.HashlibBenchmark(size),
        sha3_256.PointyCastleBenchmark(size),
        sha3_256.Sha3Benchmark(size),
      ],
  "SHA3-384": (size) => [
        sha3_384.HashlibBenchmark(size),
        sha3_384.PointyCastleBenchmark(size),
        sha3_384.Sha3Benchmark(size),
      ],
  "SHA3-512": (size) => [
        sha3_512.HashlibBenchmark(size),
        sha3_512.PointyCastleBenchmark(size),
        sha3_512.Sha3Benchmark(size),
      ],
  "SHAKE-128": (size) => [
        shake128.HashlibBenchmark(size),
        shake128.PointyCastleBenchmark(size),
        shake128.Sha3Benchmark(size),
      ],
  "SHAKE-256": (size) => [
        shake256.HashlibBenchmark(size),
        shake256.PointyCastleBenchmark(size),
        shake256.Sha3Benchmark(size),
      ],
  "Keccak-224": (size) => [
        keccak224.HashlibBenchmark(size),
        keccak224.PointyCastleBenchmark(size),
        keccak224.Sha3Benchmark(size),
      ],
  "Keccak-256": (size) => [
        keccak256.HashlibBenchmark(size),
        keccak256.PointyCastleBenchmark(size),
        keccak256.Sha3Benchmark(size),
      ],
  "Keccak-384": (size) => [
        keccak384.HashlibBenchmark(size),
        keccak384.PointyCastleBenchmark(size),
        keccak384.Sha3Benchmark(size),
      ],
  "Keccak-512": (size) => [
        keccak512.HashlibBenchmark(size),
        keccak512.PointyCastleBenchmark(size),
        keccak512.Sha3Benchmark(size),
      ],
  "RIPEMD-128": (size) => [
        ripemd128.HashlibBenchmark(size),
        ripemd128.PointyCastleBenchmark(size),
      ],
  "RIPEMD-160": (size) => [
        ripemd160.HashlibBenchmark(size),
        ripemd160.HashBenchmark(size),
        ripemd160.PointyCastleBenchmark(size),
      ],
  "RIPEMD-256": (size) => [
        ripemd256.HashlibBenchmark(size),
        ripemd256.PointyCastleBenchmark(size),
      ],
  "RIPEMD-320": (size) => [
        ripemd320.HashlibBenchmark(size),
        ripemd320.PointyCastleBenchmark(size),
      ],
  "BLAKE-2s": (size) => [
        blake2s.HashlibBenchmark(size),
        blake2s.CryptographyBenchmark(size),
      ],
  "BLAKE-2b": (size) => [
        blake2b.HashlibBenchmark(size),
        blake2b.PointyCastleBenchmark(size),
        blake2b.CryptographyBenchmark(size),
      ],
  "BLAKE3": (size) => [
        blake3.HashlibBenchmark(size),
      ],
  "Poly1305": (size) => [
        poly1305.HashlibBenchmark(size),
        poly1305.PointyCastleBenchmark(size),
        poly1305.CryptographyBenchmark(size),
      ],
  "XXH32": (size) => [
        xxh32.HashlibBenchmark(size),
      ],
  "XXH64": (size) => [
        xxh64.HashlibBenchmark(size),
      ],
  "XXH3": (size) => [
        xxh3.HashlibBenchmark(size),
        xxh3.Xxh3PackageBenchmark(size),
      ],
  "XXH128": (size) => [
        xxh128.HashlibBenchmark(size),
      ],
  "Rapidhash": (size) => [
        rapidhash.HashlibBenchmark(size),
      ],
  "SM3": (size) => [
        sm3.HashlibBenchmark(size),
        sm3.PointyCastleBenchmark(size),
      ],
  "Streebog-256": (size) => [
        streebog256.HashlibBenchmark(size),
      ],
  "Streebog-512": (size) => [
        streebog512.HashlibBenchmark(size),
      ],
  "Whirlpool": (size) => [
        whirlpool.HashlibBenchmark(size),
        whirlpool.PointyCastleBenchmark(size),
      ],
  "MD2": (size) => [
        md2.HashlibBenchmark(size),
        md2.PointyCastleBenchmark(size),
      ],
  "MD4": (size) => [
        md4.HashlibBenchmark(size),
        md4.PointyCastleBenchmark(size),
      ],
  "CRC16": (size) => [
        crc16.HashlibBenchmark(size),
      ],
  "CRC32": (size) => [
        crc32.HashlibBenchmark(size),
        crc32.ArchiveBenchmark(size),
      ],
  "CRC64": (size) => [
        crc64.HashlibBenchmark(size),
        crc64.ArchiveBenchmark(size),
      ],
  "Adler-32": (size) => [
        adler32.HashlibBenchmark(size),
        adler32.ArchiveBenchmark(size),
      ],
};

/// HKDF, with its rows for a derived key of `size` bytes.
final keyExpansion = <String, List<Benchmark> Function(int size)>{
  "HKDF-SHA256": (size) => [
        hkdf.HashlibBenchmark(size),
        hkdf.PointyCastleBenchmark(size),
      ],
};

/// One-time passwords and UUIDs: one value per run, compared in values per
/// second. Random bytes are left out: hashlib's `randomBytes` is
/// `Random.secure()` underneath, so a row would only measure the wrapper.
final generators = <String, List<Benchmark> Function(String column)>{
  "HOTP-SHA1": (_) => [hotp.HashlibBenchmark(), hotp.OtpBenchmark()],
  "TOTP-SHA1": (_) => [totp.HashlibBenchmark(), totp.OtpBenchmark()],
  for (final v in [1, 4, 5, 6, 7])
    "UUID v$v": (_) => [uuid.HashlibBenchmark(v), uuid.UuidBenchmark(v)],
};

/// One column of the key derivator table: a security level and the preset
/// of each algorithm at that level.
typedef KdfLevel = ({
  String name,
  Argon2Security argon2,
  ScryptSecurity scrypt,
  BcryptSecurity bcrypt,
  PBKDF2Security pbkdf2,
});

/// The security levels of the key derivator table, as its columns.
const kdfLevels = <KdfLevel>[
  (
    name: 'little',
    argon2: Argon2Security.little,
    scrypt: ScryptSecurity.little,
    bcrypt: BcryptSecurity.little,
    pbkdf2: PBKDF2Security.little,
  ),
  (
    name: 'moderate',
    argon2: Argon2Security.moderate,
    scrypt: ScryptSecurity.moderate,
    bcrypt: BcryptSecurity.moderate,
    pbkdf2: PBKDF2Security.moderate,
  ),
  (
    name: 'good',
    argon2: Argon2Security.good,
    scrypt: ScryptSecurity.good,
    bcrypt: BcryptSecurity.good,
    pbkdf2: PBKDF2Security.good,
  ),
  (
    name: 'strong',
    argon2: Argon2Security.strong,
    scrypt: ScryptSecurity.strong,
    bcrypt: BcryptSecurity.strong,
    pbkdf2: PBKDF2Security.strong,
  ),
];

/// The key derivators, each cell the runtime of one derivation. The other
/// libraries skip `strong` (see [unless]).
final keyDerivators = <String, List<Benchmark> Function(KdfLevel level)>{
  "scrypt": (l) => [
        scrypt.HashlibBenchmark(l.scrypt),
        unless(l.name == 'strong', 'PointyCastle',
            () => scrypt.PointyCastleBenchmark(l.scrypt)),
      ],
  "bcrypt": (l) => [
        bcrypt.HashlibBenchmark(l.bcrypt),
        unless(l.name == 'strong', 'bcrypt',
            () => bcrypt.BcryptPackageBenchmark(l.bcrypt)),
      ],
  "PBKDF2-HMAC-SHA256": (l) => [
        pbkdf2.HashlibBenchmark(l.pbkdf2),
        unless(l.name == 'strong', 'PointyCastle',
            () => pbkdf2.PointyCastleBenchmark(l.pbkdf2)),
        unless(l.name == 'strong', 'cryptography',
            () => pbkdf2.CryptographyBenchmark(l.pbkdf2)),
      ],
  "Argon2i": (l) => [argon2.HashlibArgon2iBenchmark(l.argon2)],
  "Argon2d": (l) => [argon2.HashlibArgon2dBenchmark(l.argon2)],
  "Argon2id": (l) => [
        argon2.HashlibArgon2idBenchmark(l.argon2),
        unless(l.name == 'strong', 'argon2',
            () => argon2.Argon2Argon2idBenchmark(l.argon2)),
        unless(l.name == 'strong', 'cryptography',
            () => argon2.CryptographyArgon2idBenchmark(l.argon2)),
      ],
};

// ---------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------

void writeHeaders(StringSink out) {
  out.writeln("## 🚀 Benchmarks");
  out.writeln();
  out.writeln("### Libraries");
  out.writeln();
  out.writeln("- **Hashlib** : https://pub.dev/packages/hashlib");
  out.writeln("- **Crypto** : https://pub.dev/packages/crypto");
  out.writeln("- **PointyCastle** : https://pub.dev/packages/pointycastle");
  out.writeln("- **Hash** : https://pub.dev/packages/hash");
  out.writeln("- **Cryptography** : https://pub.dev/packages/cryptography");
  out.writeln("- **SHA3** : https://pub.dev/packages/sha3");
  out.writeln("- **xxh3** : https://pub.dev/packages/xxh3");
  out.writeln("- **Archive** : https://pub.dev/packages/archive");
  out.writeln("- **Argon2** : https://pub.dev/packages/argon2");
  out.writeln("- **Bcrypt** : https://pub.dev/packages/bcrypt");
  out.writeln("- **OTP** : https://pub.dev/packages/otp");
  out.writeln("- **UUID** : https://pub.dev/packages/uuid");
  out.writeln();
  out.writeln("> The other libraries skip the `strong` key derivation level: "
      "one derivation takes seconds and up to 2 GB.");
  out.writeln();
}

/// Writes every table. `scripts/benchmark.sh` runs it compiled, as
/// `benchmark --full --format=html --out=BENCHMARK.md`; while developing,
/// try `dart run benchmark/benchmark.dart --quick --filter=SHA-256`.
Future<void> main(List<String> args) => runMain(args, () async {
      writeHeaders(BenchmarkSettings.current.out ?? stdout);
      await measureSizes('Hash Functions', hashFunctions);
      await measureSizes('Key Expansion', keyExpansion,
          sizes: hkdf.keySizes, unit: 'key');
      await measureTable<String>(
        'One-Time Passwords and UUIDs',
        ['Per second'],
        (column) => column,
        generators,
        metric: Metric.rate,
      );
      await measureTable<KdfLevel>(
        'Key Derivators',
        kdfLevels,
        (level) => level.name,
        keyDerivators,
        metric: Metric.runtime,
      );
    });
