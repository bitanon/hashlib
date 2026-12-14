// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/sha2/sha2.dart';
import 'package:hashlib/src/core/block_hash.dart';

/// SHA-224 is a member of SHA-2 family which uses 256-bit internal state to
/// generate a message digest of 224-bit long.
///
/// SHA-2 is a family of algorithms designed by the United States National
/// Security Agency (NSA), first published in 2001 and later standardized in
/// [FIPS 180-4][fips180].
///
/// [fips180]: https://csrc.nist.gov/publications/detail/fips/180/4/final
///
/// {@category Hash functions}
const BlockHashBase sha224 = _SHA224();

class _SHA224 extends BlockHashBase {
  const _SHA224();

  @override
  final String name = 'SHA-224';

  @override
  SHA224Hash createSink() => SHA224Hash();
}

/// Generates a SHA-224 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String sha224sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return sha224.string(input, encoding).hex(uppercase);
}
