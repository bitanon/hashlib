// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/keccak/keccak.dart';
import 'package:hashlib/src/core/block_hash.dart';

/// Keccak-512 is a member of Keccak family hash functions that generates
/// a 512-bit hash.
///
/// Keccak is a secure and versatile hash function family that uses a simple
/// [sponge construction][sponge] and Keccak-f cryptographic permutation.
/// After its selection as the winner of the SHA-3 competition, Keccak has
/// been standardized in NIST standards [FIPS 202][fips202]
///
/// _Note that the standard implementation of Keccak-512 is available as
/// SHA3-512. This one follows the original design. However, the only
/// difference between them is the choice of the final padding._
///
/// [sponge]: https://en.wikipedia.org/wiki/Sponge_function
/// [fips202]: https://csrc.nist.gov/publications/detail/fips/202/final
///
/// {@category Hash functions}
const BlockHashBase keccak512 = _Keccak512();

class _Keccak512 extends BlockHashBase {
  const _Keccak512();

  @override
  final String name = 'Keccak-512';

  @override
  Keccak512Hash createSink() => Keccak512Hash();
}

/// Generates a Keccak-512 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String keccak512sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return keccak512.string(input, encoding).hex(uppercase);
}
