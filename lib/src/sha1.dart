// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/sha1.dart';
import 'package:hashlib/src/core/block_hash.dart';

/// SHA-1 produces a message digest based on principle similar to MD5, except
/// it can generate a 160-bit hash. Since 2005, SHA-1 has not been considered
/// secure and NIST formally deprecated it in 2001. It is no longer allowed
/// in digital signatures, however it is safe to use it as a checksum to verify
/// data integrity.
///
/// **WARNING: It should not be used for cryptographic purposes.**
///
/// {@category Hash functions}
const BlockHashBase sha1 = _SHA1();

class _SHA1 extends BlockHashBase {
  const _SHA1();

  @override
  final String name = 'SHA1';

  @override
  SHA1Hash createSink() => SHA1Hash();
}

/// Generates a SHA-1 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String sha1sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return sha1.string(input, encoding).hex(uppercase);
}
