// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import "dart:io";

import 'package:hashlib/hashlib.dart';

import '_base.dart';
import 'argon2.dart' as argon2;
import 'bcrypt.dart' as bcrypt;
import 'blake2b.dart' as blake2b;
import 'blake2s.dart' as blake2s;
import 'blake3.dart' as blake3;
import 'crc16.dart' as crc16;
import 'crc32.dart' as crc32;
import 'crc64.dart' as crc64;
import 'adler32.dart' as adler32;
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
import 'pbkdf2.dart' as pbkdf2;
import 'md5.dart' as md5;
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
import 'sha384.dart' as sha384;
import 'sha3_224.dart' as sha3_224;
import 'sha3_256.dart' as sha3_256;
import 'sha3_384.dart' as sha3_384;
import 'sha3_512.dart' as sha3_512;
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

IOSink sink = stdout;
RandomAccessFile? raf;

void dump(String message) {
  raf?.writeStringSync('$message\n');
  stdout.writeln(message);
}

// ---------------------------------------------------------------------
// Hash function benchmarks
// ---------------------------------------------------------------------

/// Every hash, HMAC and checksum group for a message of [size] bytes. In each
/// group hashlib is listed first, so it is the baseline in a cell. A group is
/// built only when it is measured: building every input up front kept
/// gigabytes alive, and the garbage collector then charged that heap to the
/// libraries that allocate.
Map<String, List<Benchmark> Function()> buildHashFunctions(int size) {
  return {
    "MD5": () => [
          md5.HashlibBenchmark(size),
          md5.CryptoBenchmark(size),
          md5.HashBenchmark(size),
          md5.PointyCastleBenchmark(size),
        ],
    "HMAC(MD5)": () => [
          md5_hmac.HashlibBenchmark(size),
          md5_hmac.CryptoBenchmark(size),
          md5_hmac.HashBenchmark(size),
        ],
    "SHA-1": () => [
          sha1.HashlibBenchmark(size),
          sha1.CryptoBenchmark(size),
          sha1.PointyCastleBenchmark(size),
          sha1.HashBenchmark(size),
          sha1.CryptographyBenchmark(size),
        ],
    "HMAC(SHA-1)": () => [
          sha1_hmac.HashlibBenchmark(size),
          sha1_hmac.CryptoBenchmark(size),
          sha1_hmac.CryptographyBenchmark(size),
        ],
    "SHA-224": () => [
          sha224.HashlibBenchmark(size),
          sha224.CryptoBenchmark(size),
          sha224.HashBenchmark(size),
          sha224.PointyCastleBenchmark(size),
          sha224.CryptographyBenchmark(size),
        ],
    "SHA-256": () => [
          sha256.HashlibBenchmark(size),
          sha256.CryptoBenchmark(size),
          sha256.HashBenchmark(size),
          sha256.PointyCastleBenchmark(size),
          sha256.CryptographyBenchmark(size),
        ],
    "HMAC(SHA-256)": () => [
          sha256_hmac.HashlibBenchmark(size),
          sha256_hmac.CryptoBenchmark(size),
          sha256_hmac.CryptographyBenchmark(size),
        ],
    "SHA-384": () => [
          sha384.HashlibBenchmark(size),
          sha384.CryptoBenchmark(size),
          sha384.HashBenchmark(size),
          sha384.PointyCastleBenchmark(size),
          sha384.CryptographyBenchmark(size),
        ],
    "SHA-512": () => [
          sha512.HashlibBenchmark(size),
          sha512.CryptoBenchmark(size),
          sha512.HashBenchmark(size),
          sha512.PointyCastleBenchmark(size),
          sha512.CryptographyBenchmark(size),
        ],
    "HMAC(SHA-512)": () => [
          sha512_hmac.HashlibBenchmark(size),
          sha512_hmac.CryptoBenchmark(size),
          sha512_hmac.CryptographyBenchmark(size),
        ],
    "SHA-512/224": () => [
          sha512_224.HashlibBenchmark(size),
          sha512_224.CryptoBenchmark(size),
          sha512_224.PointyCastleBenchmark(size),
        ],
    "SHA-512/256": () => [
          sha512_256.HashlibBenchmark(size),
          sha512_256.CryptoBenchmark(size),
          sha512_256.PointyCastleBenchmark(size),
        ],
    "SHA3-224": () => [
          sha3_224.HashlibBenchmark(size),
          sha3_224.PointyCastleBenchmark(size),
          sha3_224.Sha3Benchmark(size),
        ],
    "SHA3-256": () => [
          sha3_256.HashlibBenchmark(size),
          sha3_256.PointyCastleBenchmark(size),
          sha3_256.Sha3Benchmark(size),
        ],
    "SHA3-384": () => [
          sha3_384.HashlibBenchmark(size),
          sha3_384.PointyCastleBenchmark(size),
          sha3_384.Sha3Benchmark(size),
        ],
    "SHA3-512": () => [
          sha3_512.HashlibBenchmark(size),
          sha3_512.PointyCastleBenchmark(size),
          sha3_512.Sha3Benchmark(size),
        ],
    "SHAKE-128": () => [
          shake128.HashlibBenchmark(size),
          shake128.PointyCastleBenchmark(size),
          shake128.Sha3Benchmark(size),
        ],
    "SHAKE-256": () => [
          shake256.HashlibBenchmark(size),
          shake256.PointyCastleBenchmark(size),
          shake256.Sha3Benchmark(size),
        ],
    "Keccak-224": () => [
          keccak224.HashlibBenchmark(size),
          keccak224.PointyCastleBenchmark(size),
          keccak224.Sha3Benchmark(size),
        ],
    "Keccak-256": () => [
          keccak256.HashlibBenchmark(size),
          keccak256.PointyCastleBenchmark(size),
          keccak256.Sha3Benchmark(size),
        ],
    "Keccak-384": () => [
          keccak384.HashlibBenchmark(size),
          keccak384.PointyCastleBenchmark(size),
          keccak384.Sha3Benchmark(size),
        ],
    "Keccak-512": () => [
          keccak512.HashlibBenchmark(size),
          keccak512.PointyCastleBenchmark(size),
          keccak512.Sha3Benchmark(size),
        ],
    "RIPEMD-128": () => [
          ripemd128.HashlibBenchmark(size),
          ripemd128.PointyCastleBenchmark(size),
        ],
    "RIPEMD-160": () => [
          ripemd160.HashlibBenchmark(size),
          ripemd160.HashBenchmark(size),
          ripemd160.PointyCastleBenchmark(size),
        ],
    "RIPEMD-256": () => [
          ripemd256.HashlibBenchmark(size),
          ripemd256.PointyCastleBenchmark(size),
        ],
    "RIPEMD-320": () => [
          ripemd320.HashlibBenchmark(size),
          ripemd320.PointyCastleBenchmark(size),
        ],
    "BLAKE-2s": () => [
          blake2s.HashlibBenchmark(size),
          blake2s.CryptographyBenchmark(size),
        ],
    "BLAKE-2b": () => [
          blake2b.HashlibBenchmark(size),
          blake2b.PointyCastleBenchmark(size),
          blake2b.CryptographyBenchmark(size),
        ],
    "BLAKE3": () => [
          blake3.HashlibBenchmark(size),
        ],
    "Poly1305": () => [
          poly1305.HashlibBenchmark(size),
          poly1305.PointyCastleBenchmark(size),
          poly1305.CryptographyBenchmark(size),
        ],
    "XXH32": () => [
          xxh32.HashlibBenchmark(size),
        ],
    "XXH64": () => [
          xxh64.HashlibBenchmark(size),
        ],
    "XXH3": () => [
          xxh3.HashlibBenchmark(size),
          xxh3.Xxh3PackageBenchmark(size),
        ],
    "XXH128": () => [
          xxh128.HashlibBenchmark(size),
        ],
    "Rapidhash": () => [
          rapidhash.HashlibBenchmark(size),
        ],
    "SM3": () => [
          sm3.HashlibBenchmark(size),
          sm3.PointyCastleBenchmark(size),
        ],
    "Streebog-256": () => [
          streebog256.HashlibBenchmark(size),
        ],
    "Streebog-512": () => [
          streebog512.HashlibBenchmark(size),
        ],
    "Whirlpool": () => [
          whirlpool.HashlibBenchmark(size),
          whirlpool.PointyCastleBenchmark(size),
        ],
    "MD2": () => [
          md2.HashlibBenchmark(size),
          md2.PointyCastleBenchmark(size),
        ],
    "MD4": () => [
          md4.HashlibBenchmark(size),
          md4.PointyCastleBenchmark(size),
        ],
    "CRC16": () => [
          crc16.HashlibBenchmark(size),
        ],
    "CRC32": () => [
          crc32.HashlibBenchmark(size),
          crc32.ArchiveBenchmark(size),
        ],
    "CRC64": () => [
          crc64.HashlibBenchmark(size),
          crc64.ArchiveBenchmark(size),
        ],
    "Adler-32": () => [
          adler32.HashlibBenchmark(size),
          adler32.ArchiveBenchmark(size),
        ],
  };
}

// The message sizes used for the hash tables.
final messageSizes = [2 << 20, 1 << 10, 10];
String sizeHeader(int size) => '${formatSize(size)} message';

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------

/// A fixed-[width] block-character bar for [speed] relative to [best], used to
/// give each benchmark cell a proportional visual next to its number. A nonzero
/// speed always fills at least one block so it stays visible.
String buildBar(double speed, double best, [int width = 16]) {
  var filled = best <= 0 ? 0 : (speed / best * width).round();
  if (filled < 1) filled = 1;
  if (filled > width) filled = width;
  var full = '█' * filled + '░' * (width - filled);
  return '<code>$full</code>';
}

/// What a table compares: [score] is higher-is-better and sets the bars,
/// medals and ratios; [label] is the number printed in a cell.
class Metric {
  final double Function(Measurement) score;
  final String Function(Measurement) label;

  const Metric(this.score, this.label);
}

/// Throughput in bits per second, for benchmarks that process [Benchmark.size]
/// bytes per run.
final throughput = Metric((m) => m.speed, (m) => m.speedString);

/// Runs per second, for benchmarks that produce one value per run.
final perSecond = Metric((m) => m.rate, (m) => '${formatCount(m.rate)}/s');

/// Runtime of one run; a shorter runtime scores higher.
final runtime =
    Metric((m) => m.rate, (m) => '${formatDecimal(m.runtimeMillis)} ms');

/// [value] with a K or M suffix, for rates.
String formatCount(double value) {
  if (value >= 1e6) return '${formatDecimal(value / 1e6)}M';
  if (value >= 1e3) return '${formatDecimal(value / 1e3)}K';
  return formatDecimal(value);
}

/// A placeholder for a library that a table does not run in one column. Its
/// cell reads "-" and it takes no part in the medals.
class NotMeasured extends SyncBenchmark {
  const NotMeasured(String name) : super(name, 0);

  @override
  dynamic run() {}
}

/// Renders one benchmark cell: a proportional bar, the [metric] label, a medal
/// when it is the best ([best]) in its column, and for non-[baseline] rows,
/// the ratio against hashlib's [mine].
String formatCell(
  Measurement? result,
  double best,
  double mine,
  bool baseline,
  Metric metric,
) {
  if (result == null) return '-';
  var icon = '';
  var score = metric.score(result);

  var speed = metric.label(result);
  if (score == best) {
    icon = '&#127775;';
    speed = '<b>$speed</b>';
  }

  var compare = '';
  if (!baseline) {
    if (mine > score) {
      icon = '&#128315;'; // slow
      compare = formatDecimal(mine / score);
    } else if (mine < score) {
      icon = '&#128314;'; // fast
      compare = formatDecimal(score / mine);
    }
    if (compare.isNotEmpty) {
      compare += 'x';
    }
  }

  var line1 = buildBar(score, best);
  var line2 = '<small>$speed $icon$compare</small>'.trim();
  return '$line1 <br> $line2';
}

/// Prints one HTML comparison table. Rows are `(algorithm, library)` pairs -
/// the algorithm name spans its libraries with `rowspan` - with one data column
/// per entry in [columns], built by [build] for that column index. hashlib is
/// listed first in each row group and is the baseline for the ratios.
/// [metric] picks what the cells compare: throughput by default.
Future<void> measureTable(
  List<String> columns,
  Map<String, List<Benchmark> Function()> Function(int column) build, {
  Metric? metric,
}) async {
  final by = metric ?? throughput;
  var maps = [for (var i = 0; i < columns.length; i++) build(i)];

  dump('<table>');
  dump('<thead>');
  dump('  <tr>');
  dump('    <th>Algorithm</th>');
  dump('    <th>Library</th>');
  for (final col in columns) {
    dump('    <th>$col</th>');
  }
  dump('  </tr>');
  dump('</thead>');
  dump('<tbody>');

  for (var name in maps.first.keys) {
    // measure every (library, column) and find the fastest library per column
    var results = <List<Measurement?>>[];
    var best = <double>[];
    var libraries = <String>[];
    for (var map in maps) {
      var row = <Measurement?>[];
      var top = 0.0;
      // built here, and unreachable once this column is measured
      var group = map[name]!();
      libraries = [for (var benchmark in group) benchmark.name];
      for (var benchmark in group) {
        if (benchmark is NotMeasured) {
          row.add(null);
          continue;
        }
        var result = await measure(benchmark);
        row.add(result);
        var score = by.score(result);
        if (score > top) top = score;
      }
      results.add(row);
      best.add(top);
    }

    // one row per library; the algorithm name spans them via rowspan
    for (var li = 0; li < libraries.length; li++) {
      dump('  <tr>');
      if (li == 0) {
        var span = libraries.length > 1 ? ' rowspan="${libraries.length}"' : '';
        dump('    <td$span>$name</td>');
      }
      dump('    <td>${libraries[li]}</td>');
      for (var ci = 0; ci < maps.length; ci++) {
        var mine = by.score(results[ci].first!);
        var cell = formatCell(results[ci][li], best[ci], mine, li == 0, by);
        dump('    <td>$cell</td>');
      }
      dump('  </tr>');
    }
  }
  dump('</tbody>');
  dump('</table>');
}

Future<void> measureHashFunctions() async {
  dump('### Hash Functions');
  dump('');
  await measureTable(
    [for (var size in messageSizes) sizeHeader(size)],
    (i) => buildHashFunctions(messageSizes[i]),
  );
  dump('');
}

// ---------------------------------------------------------------------
// Key expansion benchmarks
// ---------------------------------------------------------------------

// The derived key lengths for the HKDF table: one hash output, a few
// blocks, and the most HKDF-SHA256 allows (255 x 32 bytes).
final hkdfKeySizes = [32, 256, 8160];

/// Renders the HKDF table. Its columns are derived key lengths, not message
/// sizes; each cell is the derived key throughput.
Future<void> measureKeyExpansion() async {
  dump('### Key Expansion');
  dump('');
  await measureTable(
    [for (var size in hkdfKeySizes) '${formatSize(size)} key'],
    (i) => {
      "HKDF-SHA256": () => [
            hkdf.HashlibBenchmark(hkdfKeySizes[i]),
            hkdf.PointyCastleBenchmark(hkdfKeySizes[i]),
          ],
    },
  );
  dump('');
}

// ---------------------------------------------------------------------
// Generator benchmarks
// ---------------------------------------------------------------------

/// Renders the table of one-time passwords and UUIDs: one value per run,
/// compared in values per second. Random bytes are left out: hashlib's
/// `randomBytes` is `Random.secure()` underneath, so a row would only measure
/// the wrapper.
Future<void> measureGenerators() async {
  dump('### One-Time Passwords and UUIDs');
  dump('');
  await measureTable(
    ['Per second'],
    (i) => {
      "HOTP-SHA1": () => [hotp.HashlibBenchmark(), hotp.OtpBenchmark()],
      "TOTP-SHA1": () => [totp.HashlibBenchmark(), totp.OtpBenchmark()],
      for (final v in [1, 4, 5, 6, 7])
        "UUID v$v": () => [uuid.HashlibBenchmark(v), uuid.UuidBenchmark(v)],
    },
    metric: perSecond,
  );
  dump('');
}

// ---------------------------------------------------------------------
// Key Derivation Algorithm Benchmarks
// ---------------------------------------------------------------------

/// The security levels the key-derivator table runs, as its columns.
const kdfLevels = ['little', 'moderate', 'good', 'strong'];

/// Renders the key-derivator table. Columns are the security levels and each
/// cell is the runtime of one derivation. The other libraries skip `strong`:
/// one derivation there takes seconds and up to 2 GB, and a measurement runs
/// it a dozen times or more.
Future<void> measureKeyDerivation() async {
  dump('### Key Derivators');
  dump('');
  await measureTable(
    kdfLevels,
    (i) {
      final strong = kdfLevels[i] == 'strong';
      final argon2s = [
        Argon2Security.little,
        Argon2Security.moderate,
        Argon2Security.good,
        Argon2Security.strong,
      ][i];
      final scrypts = [
        ScryptSecurity.little,
        ScryptSecurity.moderate,
        ScryptSecurity.good,
        ScryptSecurity.strong,
      ][i];
      final bcrypts = [
        BcryptSecurity.little,
        BcryptSecurity.moderate,
        BcryptSecurity.good,
        BcryptSecurity.strong,
      ][i];
      final pbkdf2s = [
        PBKDF2Security.little,
        PBKDF2Security.moderate,
        PBKDF2Security.good,
        PBKDF2Security.strong,
      ][i];
      Benchmark peer(String name, Benchmark Function() build) =>
          strong ? NotMeasured(name) : build();
      return {
        "scrypt": () => [
              scrypt.HashlibBenchmark(scrypts),
              peer('PointyCastle', () => scrypt.PointyCastleBenchmark(scrypts)),
            ],
        "bcrypt": () => [
              bcrypt.HashlibBenchmark(bcrypts),
              peer('bcrypt', () => bcrypt.BcryptPackageBenchmark(bcrypts)),
            ],
        "PBKDF2-HMAC-SHA256": () => [
              pbkdf2.HashlibBenchmark(pbkdf2s),
              peer('PointyCastle', () => pbkdf2.PointyCastleBenchmark(pbkdf2s)),
              peer('cryptography', () => pbkdf2.CryptographyBenchmark(pbkdf2s)),
            ],
        "Argon2i": () => [argon2.HashlibArgon2iBenchmark(argon2s)],
        "Argon2d": () => [argon2.HashlibArgon2dBenchmark(argon2s)],
        "Argon2id": () => [
              argon2.HashlibArgon2idBenchmark(argon2s),
              peer('argon2', () => argon2.Argon2Argon2idBenchmark(argon2s)),
              peer('cryptography',
                  () => argon2.CryptographyArgon2idBenchmark(argon2s)),
            ],
      };
    },
    metric: runtime,
  );
  dump('');
}

// ---------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------

void dumpHeaders() {
  dump("## 🚀 Benchmarks");
  dump('');
  dump("### Libraries");
  dump('');
  dump("- **Hashlib** : https://pub.dev/packages/hashlib");
  dump("- **Crypto** : https://pub.dev/packages/crypto");
  dump("- **PointyCastle** : https://pub.dev/packages/pointycastle");
  dump("- **Hash** : https://pub.dev/packages/hash");
  dump("- **Cryptography** : https://pub.dev/packages/cryptography");
  dump("- **SHA3** : https://pub.dev/packages/sha3");
  dump("- **xxh3** : https://pub.dev/packages/xxh3");
  dump("- **Archive** : https://pub.dev/packages/archive");
  dump("- **Argon2** : https://pub.dev/packages/argon2");
  dump("- **Bcrypt** : https://pub.dev/packages/bcrypt");
  dump("- **OTP** : https://pub.dev/packages/otp");
  dump("- **UUID** : https://pub.dev/packages/uuid");
  dump('');
}

void main(List<String> args) async {
  if (args.isNotEmpty) {
    try {
      stdout.writeln('Opening output file: ${args[0]}');
      raf = File(args[0]).openSync(mode: FileMode.writeOnly);
    } catch (err) {
      stderr.writeln(err);
    }
    stdout.writeln('----------------------------------------');
  }

  dumpHeaders();
  raf?.flushSync();

  await measureHashFunctions();
  raf?.flushSync();

  await measureKeyExpansion();
  raf?.flushSync();

  await measureGenerators();
  raf?.flushSync();

  await measureKeyDerivation();
  raf?.flushSync();

  raf?.closeSync();
}
