// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';

import 'package:convertlib/convertlib.dart' show toUtf8;

import 'package:hashlib/src/algorithms/crc/crc16.dart';
import 'package:hashlib/src/core/hash_base.dart';

export 'package:hashlib/src/algorithms/crc/crc16.dart'
    show CRC16Hash, CRC16Params;

/// A CRC or cyclic redundancy check is code commonly used for error detection
/// and correction of digital data. This generates a 16-bit number as output.
///
/// **WARNING: It should not be used for cryptographic purposes.**
const crc16 = CRC16(CRC16Params.ibm);

/// CRC-16 code generator
final class CRC16 extends HashBase {
  /// The polynomial parameters defining this CRC-16 variant.
  final CRC16Params params;

  /// Create a instance for generating CRC-16 hashes
  const CRC16(this.params);

  @override
  String get name => "CRC-16/${params.name}";

  @override
  CRC16Hash createSink() =>
      params.reversed ? CRC16ReverseHash(params) : CRC16NormalHash(params);

  /// Gets the CRC-16 code for a String
  ///
  /// Parameters:
  /// - [input] is the string to hash
  /// - The [encoding] is the encoding to use. Default is UTF-8.
  @pragma('vm:prefer-inline')
  int code(String input, [Encoding? encoding]) => crc16Code(
      params, encoding == null ? toUtf8(input) : encoding.encode(input));
}

/// Gets the CRC-16 value.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - The [params] is the parameters to use. Default: [CRC16Params.ansi]
int crc16code(
  String input, {
  Encoding? encoding,
  CRC16Params params = CRC16Params.ansi,
}) =>
    CRC16(params).code(input, encoding);
