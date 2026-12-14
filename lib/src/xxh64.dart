// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/xxh64/xxh64.dart';
import 'package:hashlib/src/core/hash_base.dart';

/// An instance of [XXHash64] with seed = 0
///
/// {@category Checksums and fast hashes}
const XXHash64 xxh64 = XXHash64(0);

/// XXHash64 is a fast and efficient non-cryptographic hash function for
/// 64-bit platforms. It is designed for producing a quick and reliable hash
/// value for a given data, which can be used for many applications, such as
/// checksum, data validation, etc. In addition, it has a good distribution of
/// hash values, which helps to reduce [collisions][wiki].
///
/// This implementation was derived from https://github.com/Cyan4973/xxHash
///
/// [wiki]: https://github.com/Cyan4973/xxHash/wiki/Collision-ratio-comparison
///
/// **Note: On the web, XXHash64 runs on a 32-bit implementation, which gives the
/// same output but is slower than the native 64-bit one. A seed there must be
/// within the 53-bit integer range of the platform.**
///
/// **WARNING: It should not be used for cryptographic purposes.** It has no
/// `hmac`, `pbkdf2` or `hkdf`: a key does not make it secure. Use a
/// cryptographic hash, such as `sha256.hmac`, for a keyed hash.
///
/// {@category Checksums and fast hashes}
final class XXHash64 extends HashBase<XXHash64Sink> {
  /// The 64-bit seed mixed into the hash.
  final int seed;

  /// Creates a new instance of [XXHash64].
  ///
  /// Parameters:
  /// - [seed] is an optional 64-bit integer. Default: 0
  const XXHash64([this.seed = 0]);

  @override
  final String name = 'XXH64';

  @override
  XXHash64Sink createSink() => XXHash64Sink(seed);

  /// Get and instance of [XXHash64] with an specific seed
  XXHash64 withSeed(int seed) => XXHash64(seed);
}

/// Gets the 64-bit xxHash value of a String.
///
/// On the web, an `int` holds only 53 bits exactly, so the result may be
/// rounded there; use [xxh64sum] for the exact value.
///
/// Parameters:
/// - [input] is the string to hash.
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
int xxh64code(String input, [Charset encoding = Charset.utf8]) {
  return xxh64.string(input, encoding).number();
}

/// Gets the 64-bit xxHash hash of a String in hexadecimal.
///
/// Parameters:
/// - [input] is the string to hash.
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
String xxh64sum(String input, [Charset encoding = Charset.utf8]) {
  return xxh64.string(input, encoding).hex();
}
