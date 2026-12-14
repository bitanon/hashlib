// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/key_copy.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/core/otpauth.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/hmac.dart';
import 'package:hashlib/src/sha1.dart';

// powers of 10 up to 10^10: the 31-bit code has at most 10 digits
const _pow10 = [
  1,
  10,
  100,
  1000,
  10000,
  100000,
  1000000,
  10000000,
  100000000,
  1000000000,
  10000000000,
];

/// Throws the [ArgumentError] of [_modulusFor], kept out of line so that
/// the inlined check does not build it.
@pragma('vm:never-inline')
Never _throwDigits() {
  throw ArgumentError('The digits must be between 4 and 10');
}

/// Returns `10^digits`, the modulus for a code of [digits] digits.
@pragma('vm:prefer-inline')
int _modulusFor(int digits) {
  if (digits < 4 || digits > 10) _throwDigits();
  return _pow10[digits];
}

/// Returns [algo] if its digest has the 19 bytes the code is read from.
BlockHashBase _checkLength(BlockHashBase algo) {
  // The code takes 4 bytes from an offset of up to 15.
  if (algo.createSink().hashLength < 19) {
    throw ArgumentError('The hash must give at least 19 bytes: ${algo.name}');
  }
  return algo;
}

/// An HMAC-based One-Time Password (HOTP) algorithm implementation derived
/// from [rfc4226].
///
/// [rfc4226]: https://www.ietf.org/rfc/rfc4226.html
///
/// {@category One-time passwords}
class HOTP extends OTPAuth {
  final int _max;

  /// The underlying MAC algorithm
  final MACHashBase algo;

  final KeyCopy _secret;

  /// The secret key: this object's own copy, which [dispose] zeroes.
  ///
  /// Throws a [StateError] after [dispose].
  List<int> get secret => _secret.bytes;

  /// The counter value
  final List<int> counter;

  /// The algorithm name
  String get name => algo.name;

  /// Creates an instance of the [HOTP] class with the specified parameters.
  ///
  /// Parameters:
  /// - [secret] is the shared secret as a list of bytes for generating the OTP.
  /// - [digits] is the number of digits in the generated OTP, from 4 to 10
  ///   (default is 6).
  /// - [counter] is the counter value used in the HOTP algorithm (required).
  /// - [algo] is the block hash algorithm to use (default is [sha1]). Its
  ///   digest must have at least 19 bytes, as SHA-1, SHA-256 and SHA-512 do.
  /// - [label] is an optional string to identify the account or service the OTP
  ///   is associated with.
  /// - [issuer] is an optional string to specify the entity issuing the OTP.
  ///
  /// RFC 4226 asks for at least 6 [digits] and a [secret] of at least 16
  /// bytes (20 recommended). Shorter ones are accepted, as some services
  /// issue them, but are easier to guess.
  ///
  /// The instance keeps its own copies of [secret], so a later change to
  /// [secret] does not change its codes. [dispose] zeroes the copies, never
  /// [secret].
  ///
  /// Throws:
  /// - [ArgumentError] if [digits] is not between 4 and 10, or the digest of
  ///   [algo] is shorter than 19 bytes.
  HOTP(
    List<int> secret, {
    int digits = 6,
    required this.counter,
    BlockHashBase algo = sha1,
    String? label,
    String? issuer,
  })  : _max = _modulusFor(digits),
        algo = HMAC(_checkLength(algo)).by(secret),
        _secret = KeyCopy(secret),
        super(
          digits,
          label: label,
          issuer: issuer,
        );

  @override
  int value() {
    final digest = algo.convert(counter).bytes;
    final offset = digest.last & 0xF;
    final dbc = ((digest[offset] & 0x7F) << 24) |
        ((digest[offset + 1] & 0xFF) << 16) |
        ((digest[offset + 2] & 0xFF) << 8) |
        (digest[offset + 3] & 0xFF);
    wipe(digest);
    return dbc % _max;
  }

  /// Zeroes this object's copies of the [secret] and makes it unusable:
  /// later calls to [value], [secret] and [uri] throw a [StateError].
  /// Calling it again does nothing more.
  void dispose() {
    _secret.dispose();
    algo.dispose();
  }

  /// The [Key Uri Format][kuf] URI for this generator, which authenticator
  /// apps read from a QR code: `otpauth://hotp/<issuer>:<label>?secret=...`
  /// with the `issuer`, `algorithm`, `digits` and `counter` parameters.
  ///
  /// Throws:
  /// - [FormatException] if [label] or [issuer] has an unpaired surrogate.
  ///
  /// [kuf]: https://github.com/google/google-authenticator/wiki/Key-Uri-Format
  String get uri => $uri(
        'hotp',
        'counter',
        counter.isEmpty ? '0' : '${toBigInt(counter, msbFirst: true)}',
      );

  /// Percent-encodes [text] as a URI component (as `encodeURIComponent` does).
  @pragma('vm:prefer-inline')
  static String _percent(String text) =>
      toPercent(toUtf8(text), component: true);

  /// Builds an `otpauth://<type>/` URI ending with `&<param>=<paramValue>`.
  /// [uri] uses it; it is not meant to be called directly.
  String $uri(String type, String param, String paramValue) {
    final iss = issuer == null ? null : _percent(issuer!);
    // `@` may stay in the label; `:` is escaped, as it separates the issuer.
    final account = _percent(label ?? '').replaceAll('%40', '@');
    final key = toBase32(secret, codec: Base32Codec.standardNoPadding);
    final alg = name.replaceAll('/HMAC', '').replaceAll('-', '').toUpperCase();
    return 'otpauth://$type/${iss == null ? account : '$iss:$account'}'
        '?secret=$key${iss == null ? '' : '&issuer=$iss'}'
        '&algorithm=${_percent(alg)}&digits=$digits&$param=$paramValue';
  }
}
