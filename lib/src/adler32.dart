// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:convert';

import 'package:convertlib/convertlib.dart' show toUtf8;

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
const HashBase adler32 = _Adler32();

class _Adler32 extends HashBase {
  const _Adler32();

  @override
  final String name = 'ADLER-32';

  @override
  Adler32Hash createSink() => Adler32Hash();
}

/// Gets the Adler-32 value of a String
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
int adler32code(String input, [Encoding? encoding]) {
  return adler32Code(encoding == null ? toUtf8(input) : encoding.encode(input));
}
