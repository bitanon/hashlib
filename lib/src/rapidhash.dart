// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/rapidhash/rapidhash.dart';
import 'package:hashlib/src/core/hash_base.dart';

/// Default instance of [Rapidhash] with seed = 0.
///
/// {@category Checksums and fast hashes}
const Rapidhash rapidhash = Rapidhash(0);

/// Rapidhash is a very fast, high quality, platform-independent 64-bit
/// non-cryptographic hash function.
///
/// It is designed for hashing keys in hash tables, checksums, and similar
/// applications. It passes SMHasher/SMHasher3 and has excellent collision
/// distribution.
///
/// This implementation is based on the Rapidhash v3 from
/// [Nicoshev/rapidhash](https://github.com/Nicoshev/rapidhash),
/// copyright (c) 2025 Nicolas De Carli,
/// [MIT License](https://github.com/Nicoshev/rapidhash/blob/master/LICENSE).
///
/// The digest is the 64-bit hash in big-endian order, so its `hex()`
/// matches the reference's `%016llx` output.
///
/// **Note: On the web, Rapidhash runs on a 32-bit implementation, which gives
/// the same output but is slower than the native 64-bit one. A seed there must
/// be within the 53-bit integer range of the platform.**
///
/// **WARNING: It should not be used for cryptographic purposes.** It has no
/// `hmac`, `pbkdf2` or `hkdf`: a key does not make it secure. Use a
/// cryptographic hash, such as `sha256.hmac`, for a keyed hash.
///
/// {@category Checksums and fast hashes}
final class Rapidhash extends HashBase<RapidhashSink> {
  /// The 64-bit seed mixed into the hash.
  final int seed;

  /// Creates a new instance of [Rapidhash].
  ///
  /// Parameters:
  /// - [seed] is an optional 64-bit integer. Default: 0
  const Rapidhash([this.seed = 0]);

  @override
  final String name = 'Rapidhash';

  @override
  RapidhashSink createSink() => RapidhashSink(seed);

  /// Returns an instance of [Rapidhash] with the given [seed].
  Rapidhash withSeed(int seed) => Rapidhash(seed);
}

/// Returns the 64-bit Rapidhash value of [input] as an integer.
///
/// On the web, an `int` holds only 53 bits exactly, so the result may be
/// rounded there; use [rapidhashSum] for the exact value.
///
/// Parameters:
/// - [input] is the string to hash.
/// - [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
int rapidhashCode(String input, [Charset encoding = Charset.utf8]) {
  return rapidhash.string(input, encoding).number();
}

/// Returns the 64-bit Rapidhash of [input] in hexadecimal.
///
/// The reference returns the hash as a 64-bit integer, so this is that
/// number in hexadecimal, without leading zeros. The digest's `hex()` keeps
/// all 16 digits, one pair per byte.
///
/// Parameters:
/// - [input] is the string to hash.
/// - [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
String rapidhashSum(String input, [Charset encoding = Charset.utf8]) {
  final hex = rapidhash.string(input, encoding).hex();
  final units = hex.codeUnits;
  int i = 0;
  while (i < 15 && units[i] == 0x30) {
    i++;
  }
  if (i > 0) {
    return hex.substring(i);
  }
  return hex;
}
