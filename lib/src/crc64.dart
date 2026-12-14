// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/crc/crc64.dart';
import 'package:hashlib/src/core/hash_base.dart';

export 'package:hashlib/src/algorithms/crc/crc64.dart'
    show CRC64Hash, CRC64Params;

/// A CRC-64 code generator with **ISO** CRC-64 polynomial.
///
/// A CRC or cyclic redundancy check is code commonly used for error detection
/// and correction of digital data. This generates a 64-bit number as output.
///
/// **WARNING: It should not be used for cryptographic purposes.**
///
/// {@category Checksums and fast hashes}
const crc64 = CRC64(CRC64Params.iso);

/// CRC-64 code generator
///
/// {@category Checksums and fast hashes}
final class CRC64 extends HashBase {
  /// The polynomial parameters defining this CRC-64 variant.
  final CRC64Params params;

  /// Create a instance for generating CRC-64 hashes
  const CRC64([this.params = CRC64Params.iso]);

  @override
  String get name => "CRC-64/${params.name}";

  @override
  @pragma('vm:prefer-inline')
  CRC64Hash createSink() =>
      params.reversed ? CRC64ReverseHash(params) : CRC64NormalHash(params);

  /// Gets the CRC-64 code for a String
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  int code(String input, [Charset encoding = Charset.utf8]) =>
      crc64Code(params, encoding.encode(input));

  /// Gets the CRC-64 code for a byte array: the value
  /// `convert(input).number()` gives, without creating a sink or a digest.
  ///
  /// On the web, results above 2^53 are not exact, as with `number()`.
  ///
  /// Parameters:
  /// - [input] is the message
  @pragma('vm:prefer-inline')
  int codeBytes(List<int> input) => crc64Code(params, input);

  /// Gets the CRC-64 checksum for a String
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  String checksum(String input, [Charset encoding = Charset.utf8]) =>
      string(input, encoding).hex();
}

/// Gets the CRC-64 value.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - The [params] is the parameters to use. Default: [CRC64Params.iso]
///
/// {@category Checksums and fast hashes}
int crc64code(
  String input, {
  Charset encoding = Charset.utf8,
  CRC64Params params = CRC64Params.iso,
}) =>
    CRC64(params).code(input, encoding);

/// Gets the CRC-64 hash in hexadecimal.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - The [params] is the parameters to use. Default: [CRC64Params.iso]
///
/// {@category Checksums and fast hashes}
String crc64sum(
  String input, {
  Charset encoding = Charset.utf8,
  CRC64Params params = CRC64Params.iso,
}) =>
    CRC64(params).checksum(input, encoding);
