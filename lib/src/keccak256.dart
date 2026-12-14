// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/keccak/keccak.dart';
import 'package:hashlib/src/core/block_hash.dart';

/// Keccak-256 is a member of Keccak family hash functions that generates
/// a 256-bit hash.
///
/// Keccak is a secure and versatile hash function family that uses a simple
/// [sponge construction][sponge] and Keccak-f cryptographic permutation.
/// After its selection as the winner of the SHA-3 competition, Keccak has
/// been standardized in NIST standards [FIPS 202][fips202]
///
/// _Note that the standard implementation of Keccak-256 is available as
/// SHA3-256. This one follows the original design. However, the only
/// difference between them is the choice of the final padding._
///
/// [sponge]: https://en.wikipedia.org/wiki/Sponge_function
/// [fips202]: https://csrc.nist.gov/publications/detail/fips/202/final
///
/// {@category Hash functions}
const BlockHashBase keccak256 = _Keccak256();

class _Keccak256 extends BlockHashBase {
  const _Keccak256();

  @override
  final String name = 'Keccak-256';

  @override
  Keccak256Hash createSink() => Keccak256Hash();
}

/// Generates a Keccak-256 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String keccak256sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return keccak256.string(input, encoding).hex(uppercase);
}
