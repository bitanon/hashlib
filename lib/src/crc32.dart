// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/crc/crc32.dart';
import 'package:hashlib/src/core/hash_base.dart';

export 'package:hashlib/src/algorithms/crc/crc32.dart'
    show CRC32Hash, CRC32Params;

/// A CRC-32 code generator with **IEEE** 802.3 CRC-32 polynomial.
///
/// A CRC or cyclic redundancy check is code commonly used for error detection
/// and correction of digital data. This generates a 32-bit number as output.
///
/// **WARNING: It should not be used for cryptographic purposes.**
///
/// {@category Checksums and fast hashes}
const crc32 = CRC32(CRC32Params.ieee);

/// CRC-32 code generator
///
/// {@category Checksums and fast hashes}
final class CRC32 extends HashBase {
  /// The polynomial parameters defining this CRC-32 variant.
  final CRC32Params params;

  /// Create a instance for generating CRC-32 hashes
  const CRC32(this.params);

  @override
  String get name => "CRC-32/${params.name}";

  @override
  @pragma('vm:prefer-inline')
  CRC32Hash createSink() =>
      params.reversed ? CRC32ReverseHash(params) : CRC32NormalHash(params);

  /// Gets the CRC-32 code for a String
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  int code(String input, [Charset encoding = Charset.utf8]) =>
      crc32Code(params, encoding.encode(input));

  /// Gets the CRC-32 code for a byte array: the value
  /// `convert(input).number()` gives, without creating a sink or a digest.
  ///
  /// Parameters:
  /// - [input] is the message
  @pragma('vm:prefer-inline')
  int codeBytes(List<int> input) => crc32Code(params, input);
}

/// Gets the CRC-32 value.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - The [params] is the parameters to use. Default: [CRC32Params.ieee]
///
/// {@category Checksums and fast hashes}
int crc32code(
  String input, {
  Charset encoding = Charset.utf8,
  CRC32Params params = CRC32Params.ieee,
}) =>
    CRC32(params).code(input, encoding);
