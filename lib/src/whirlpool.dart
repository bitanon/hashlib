// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/whirlpool/whirlpool.dart';
import 'package:hashlib/src/core/block_hash.dart';

export 'algorithms/whirlpool/whirlpool.dart' show WhirlpoolHash;

/// Whirlpool is a cryptographic hash function that generates a 512-bit
/// message digest, built from a dedicated 512-bit block cipher in the
/// Miyaguchi-Preneel construction.
///
/// It was designed by Vincent Rijmen and Paulo S. L. M. Barreto, adopted by
/// the [NESSIE][nessie] project, and standardized in
/// [ISO/IEC 10118-3:2018][iso]. This is the final (2003) version of the
/// algorithm.
///
/// [iso]: https://www.iso.org/standard/67116.html
/// [nessie]: https://www.cosic.esat.kuleuven.be/nessie/
///
/// {@category Hash functions}
const BlockHashBase whirlpool = _Whirlpool();

class _Whirlpool extends BlockHashBase {
  const _Whirlpool();

  @override
  final String name = 'Whirlpool';

  @override
  WhirlpoolHash createSink() => WhirlpoolHash();
}

/// Generates a Whirlpool checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String whirlpoolsum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return whirlpool.string(input, encoding).hex(uppercase);
}
