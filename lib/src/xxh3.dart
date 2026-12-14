// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/xxh3/xxh3.dart';
import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/hash_digest.dart';

/// An instance of [XXH3] with seed = 0
///
/// {@category Checksums and fast hashes}
const XXH3 xxh3 = XXH3(seed: 0);

/// An instance of [XXH3] with seed = 0
///
/// {@category Checksums and fast hashes}
const XXH3 xxh3_64 = xxh3;

/// This is an implementation of 64-bit XXH3 hash algorithm of xxHash family
/// derived from https://github.com/Cyan4973/xxHash
///
/// XXH3 is a new high-performance variant XXHash algorithm that is designed to
/// be fast, with a low memory footprint, and to produce high-quality hash
/// values with good distribution and [low collision rates][wiki].
///
/// One of the main improvements in XXH3 compared to XXHash is its use of a
/// new mixing function that provides better mixing of the input data and
/// results in improved distribution of the resulting hash values.
///
/// [wiki]: https://github.com/Cyan4973/xxHash/wiki/Collision-ratio-comparison
///
/// **Note: On the web, XXH3 runs on a 32-bit implementation, which gives the
/// same output but is slower than the native 64-bit one. A seed there must be
/// within the 53-bit integer range of the platform.**
///
/// **WARNING: It should not be used for cryptographic purposes.** It has no
/// `hmac`, `pbkdf2` or `hkdf`: a key does not make it secure. Use a
/// cryptographic hash, such as `sha256.hmac`, for a keyed hash.
///
/// {@category Checksums and fast hashes}
final class XXH3 extends HashBase<XXH3Sink64bit> {
  /// The 64-bit seed mixed into the hash. Ignored when a [secret] is given.
  final int seed;

  /// The optional secret bytes (at least 136 bytes) used instead of a [seed].
  final List<int>? secret;

  /// Creates a new instance of [XXH3].
  ///
  /// Parameters:
  /// - [seed] is an optional 64-bit integer. Default: 0
  /// - [secret] is an array of bytes. The length should be at least 136.
  /// - If the [secret] is present, the [seed] is ignored.
  const XXH3({this.seed = 0, this.secret});

  @override
  final String name = 'XXH3';

  @override
  @pragma('vm:prefer-inline')
  XXH3Sink64bit createSink() => XXH3Sink64bit(seed: seed, secret: secret);

  /// Process the byte array [input] and returns a [HashDigest]. Up to 240
  /// bytes are hashed straight from [input], without creating a sink.
  @override
  @pragma('vm:prefer-inline')
  HashDigest convert(List<int> input) =>
      HashDigest(XXH3Sink64bit.bytesOf(input, seed, secret));

  @override
  @pragma('vm:prefer-inline')
  HashDigest string(String input, [Charset encoding = Charset.utf8]) =>
      convert(encoding.encode(input));

  /// Gets the XXH3 code for a String
  ///
  /// On the web, results above 2^53 are not exact, as with `number()`.
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  int code(String input, [Charset encoding = Charset.utf8]) =>
      codeBytes(encoding.encode(input));

  /// Gets the XXH3 code for a byte array: the value `convert(input).number()`
  /// gives, without creating a digest, nor a sink for up to 240 bytes.
  ///
  /// On the web, results above 2^53 are not exact, as with `number()`.
  ///
  /// Parameters:
  /// - [input] is the message
  @pragma('vm:prefer-inline')
  int codeBytes(List<int> input) => XXH3Sink64bit.codeOf(input, seed, secret);

  /// Get an instance of [xxh3] with an specific seed
  XXH3 withSeed(int seed) => XXH3(seed: seed, secret: secret);

  /// Get an instance of [xxh3] with a secret
  XXH3 withSecret(List<int> secret) => XXH3(seed: seed, secret: secret);
}

/// Gets the 64-bit XXH3 value of a String.
///
/// On the web, an `int` holds only 53 bits exactly, so the result may be
/// rounded there; use [xxh3sum] for the exact value.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
int xxh3code(String input, [Charset encoding = Charset.utf8]) {
  return xxh3.code(input, encoding);
}

/// Gets the 64-bit XXH3 hash of a String in hexadecimal.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
String xxh3sum(String input, [Charset encoding = Charset.utf8]) {
  return xxh3.string(input, encoding).hex();
}
