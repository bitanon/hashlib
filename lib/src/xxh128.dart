// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/xxh3/xxh3.dart';
import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/hash_digest.dart';

/// An instance of [XXH128] with seed = 0
///
/// {@category Checksums and fast hashes}
const XXH128 xxh128 = XXH128(seed: 0);

/// An instance of [XXH128] with seed = 0
///
/// {@category Checksums and fast hashes}
const XXH128 xxh3_128 = xxh128;

/// This is an implementation of 128-bit XXH3 hash algorithm of xxHash family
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
/// **Note: On the web, XXH128 runs on a 32-bit implementation, which gives the
/// same output but is slower than the native 64-bit one. A seed there must be
/// within the 53-bit integer range of the platform.**
///
/// **WARNING: It should not be used for cryptographic purposes.** It has no
/// `hmac`, `pbkdf2` or `hkdf`: a key does not make it secure. Use a
/// cryptographic hash, such as `sha256.hmac`, for a keyed hash.
///
/// {@category Checksums and fast hashes}
final class XXH128 extends HashBase<XXH3Sink128bit> {
  /// The 64-bit seed mixed into the hash. Ignored when a [secret] is given.
  final int seed;

  /// The optional secret bytes (at least 136 bytes) used instead of a [seed].
  final List<int>? secret;

  /// Creates a new instance of [XXH128].
  ///
  /// Parameters:
  /// - [seed] is an optional 64-bit integer. Default: 0
  /// - [secret] is an array of bytes. The length should be at least 136.
  /// - If the [secret] is present, the [seed] is ignored.
  const XXH128({this.seed = 0, this.secret});

  @override
  final String name = 'XXH128';

  @override
  @pragma('vm:prefer-inline')
  XXH3Sink128bit createSink() => XXH3Sink128bit(seed: seed, secret: secret);

  /// Process the byte array [input] and returns a [HashDigest]. Up to 240
  /// bytes are hashed straight from [input], without creating a sink.
  @override
  @pragma('vm:prefer-inline')
  HashDigest convert(List<int> input) =>
      HashDigest(XXH3Sink128bit.bytesOf(input, seed, secret));

  @override
  @pragma('vm:prefer-inline')
  HashDigest string(String input, [Charset encoding = Charset.utf8]) =>
      convert(encoding.encode(input));

  /// Get an instance of [xxh128] with an specific seed
  XXH128 withSeed(int seed) => XXH128(seed: seed, secret: secret);

  /// Get an instance of [xxh128] with a secret
  XXH128 withSecret(List<int> secret) => XXH128(seed: seed, secret: secret);
}

/// Gets the 128-bit XXH3 hash of a String in hexadecimal.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
String xxh128sum(String input, [Charset encoding = Charset.utf8]) {
  return xxh128.string(input, encoding).hex();
}
