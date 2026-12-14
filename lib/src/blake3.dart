// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart' show Charset, toUtf8;
import 'package:hashlib/src/algorithms/blake3.dart';
import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/key_copy.dart';
import 'package:hashlib/src/core/mac_base.dart';

export 'algorithms/blake3.dart' show Blake3Hash;

/// An instance of [Blake3] with the default 256-bit output.
///
/// {@category Hash functions}
const Blake3 blake3 = Blake3._(32);

/// BLAKE3 is a fast cryptographic hash function, derived from BLAKE2 and the
/// Bao tree mode. It has a single algorithm with three modes:
///
/// - hashing, with any output length (an extendable-output function):
///   `blake3`, `blake3.of(64)`
/// - keyed hashing with a 32-byte key, a MAC: `blake3.mac.by(key)`
/// - key derivation from a context string: `blake3.deriveKey(context)`
///
/// This implementation follows the [BLAKE3 specification][spec] and is
/// verified against the [official test vectors][vectors].
///
/// [spec]: https://github.com/BLAKE3-team/BLAKE3-specs/blob/master/blake3.pdf
/// [vectors]: https://github.com/BLAKE3-team/BLAKE3/blob/master/test_vectors/test_vectors.json
///
/// {@category Hash functions}
final class Blake3 extends BlockHashBase<Blake3Hash>
    with MACHashBase<Blake3Hash> {
  /// The output length in bytes.
  final int outputLength;

  final KeyCopy? _key;
  final List<int>? _context;

  @override
  final String name;

  const Blake3._(
    this.outputLength, [
    this._key,
    this._context,
    String? name,
  ]) : name = name ?? 'BLAKE3';

  /// Gets an instance with the same mode and an output of [outputLength]
  /// bytes. BLAKE3 can produce output of any length; shorter outputs are
  /// prefixes of longer ones.
  ///
  /// A keyed instance gets its own copy of the key.
  Blake3 of(int outputLength) => Blake3._(
      outputLength, _key == null ? null : KeyCopy(_key!.bytes), _context, name);

  /// Gets the keyed hashing mode (a MAC) with this output length.
  Blake3MAC get mac => Blake3MAC(outputLength);

  /// Gets the key derivation mode for the given [context] string.
  ///
  /// The context should be hardcoded, globally unique and application
  /// specific, for example
  /// `"example.com 2026-01-01 12:00:00 session tokens v1"`. The material to
  /// derive a key from is then given to [convert].
  Blake3 deriveKey(String context) =>
      Blake3._(outputLength, null, toUtf8(context), 'BLAKE3/KDF');

  @override
  Blake3Hash createSink() {
    if (_key != null) {
      return Blake3Hash.keyed(_key!.bytes, outputLength);
    }
    if (_context != null) {
      return Blake3Hash.deriveKey(_context!, outputLength);
    }
    return Blake3Hash(outputLength);
  }

  /// Zeroes the copy of the key made by [Blake3MAC.by]; see
  /// [MACHashBase.dispose].
  @override
  void dispose() => _key?.dispose();
}

/// The keyed hashing mode of [Blake3], a MAC with a 32-byte key.
///
/// {@category Message authentication}
final class Blake3MAC extends MACHash<Blake3Hash> {
  /// The output length in bytes.
  final int outputLength;

  /// Creates the keyed mode with an output of [outputLength] bytes.
  const Blake3MAC(this.outputLength);

  @override
  String get name => 'BLAKE3/MAC';

  /// Gets a [Blake3] instance keyed with [key], which must be 32 bytes.
  @override
  @pragma('vm:prefer-inline')
  MACHashBase<Blake3Hash> by(List<int> key) =>
      Blake3._(outputLength, KeyCopy(key), null, name);
}

/// Generates a 256-bit BLAKE3 hash in hexadecimal.
///
/// Parameters:
/// - [input] is the string to hash
/// - The [encoding] is the encoding to use. Default is UTF-8.
/// - [uppercase] defines if the hexadecimal output should be in uppercase
///
/// {@category Hash functions}
String blake3sum(
  String input, [
  Charset encoding = Charset.utf8,
  bool uppercase = false,
]) {
  return blake3.string(input, encoding).hex(uppercase);
}
