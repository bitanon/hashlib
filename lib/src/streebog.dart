// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset;

import 'package:hashlib/src/algorithms/streebog/streebog.dart';
import 'package:hashlib/src/core/block_hash.dart';

export 'algorithms/streebog/streebog.dart' show StreebogHash;

/// Streebog-256 is a cryptographic hash function that generates a 256-bit
/// message digest. It is the Russian national standard
/// GOST R 34.11-2012, described in [RFC 6986][rfc] and standardized in
/// [ISO/IEC 10118-3:2018][iso].
///
/// It is not a truncated Streebog-512: it starts from a different initial
/// value, and returns the most significant half of the final state.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc6986.html
/// [iso]: https://www.iso.org/standard/67116.html
///
/// {@category Hash functions}
const BlockHashBase<StreebogHash> streebog256 = _Streebog(32);

/// Streebog-512 is a cryptographic hash function that generates a 512-bit
/// message digest. It is the Russian national standard
/// GOST R 34.11-2012, described in [RFC 6986][rfc] and standardized in
/// [ISO/IEC 10118-3:2018][iso].
///
/// It processes 512-bit blocks with an AES-like 512-bit block cipher in the
/// Miyaguchi-Preneel construction, and finishes by hashing the message
/// length and the sum of all blocks.
///
/// [rfc]: https://www.rfc-editor.org/rfc/rfc6986.html
/// [iso]: https://www.iso.org/standard/67116.html
///
/// {@category Hash functions}
const BlockHashBase<StreebogHash> streebog512 = _Streebog(64);

class _Streebog extends BlockHashBase<StreebogHash> {
  final int hashLength;

  const _Streebog(this.hashLength);

  @override
  String get name => 'Streebog-${hashLength << 3}';

  @override
  StreebogHash createSink() => StreebogHash(hashLength);
}

/// Generates a Streebog-256 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String streebog256sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return streebog256.string(input, encoding).hex(uppercase);
}

/// Generates a Streebog-512 checksum in hexadecimal
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String streebog512sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return streebog512.string(input, encoding).hex(uppercase);
}
