// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/adler32.dart';
import 'package:hashlib/src/core/hash_base.dart';

/// [Adler-32][wiki] is composed of two sums accumulated per byte.
///
///
/// According to [RFC-1950][rfc], the algorithm is described as follows:
/// - `a` is the sum of all bytes, `b` is the sum of all `a` values.
/// Both sums are done modulo `65521`.
/// - `a` is initialized to 1, `b` to 0.
/// - Final output is `b * 65536 + a`
///
/// [rfc]: https://www.ietf.org/rfc/rfc1950.html
/// [wiki]: https://en.wikipedia.org/wiki/Adler-32
///
/// **WARNING: It should not be used for cryptographic purposes.**
///
/// {@category Checksums and fast hashes}
const adler32 = Adler32();

/// Adler-32 checksum generator
///
/// {@category Checksums and fast hashes}
final class Adler32 extends HashBase {
  /// Creates an instance for generating Adler-32 checksums
  const Adler32();

  @override
  final String name = 'ADLER-32';

  @override
  @pragma('vm:prefer-inline')
  Adler32Hash createSink() => Adler32Hash();

  /// Gets the Adler-32 code for a String
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  int code(String input, [Charset encoding = Charset.utf8]) =>
      adler32Code(encoding.encode(input));

  /// Gets the Adler-32 code for a byte array: the value
  /// `convert(input).number()` gives, without creating a sink or a digest.
  ///
  /// Parameters:
  /// - [input] is the message
  @pragma('vm:prefer-inline')
  int codeBytes(List<int> input) => adler32Code(input);
}

/// Gets the Adler-32 value of a String
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
///
/// {@category Checksums and fast hashes}
int adler32code(String input, [Charset encoding = Charset.utf8]) =>
    adler32.code(input, encoding);
