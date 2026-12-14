// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/algorithms/poly1305/poly1305_sink.dart';
import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/key_copy.dart';
import 'package:hashlib/src/core/mac_base.dart';

export 'algorithms/poly1305/poly1305_sink.dart' show Poly1305Sink;

class _Poly1305 extends MACHash<Poly1305Sink> {
  const _Poly1305();

  @override
  final String name = 'Poly1305';

  /// Create a new instance of [_Poly1305] with a 32-byte keypair. The first
  /// 16 bytes are the key `r` that evaluates the message, and the last 16
  /// bytes are the key `s` that hides the result.
  ///
  /// Parameters:
  /// - [keypair] is required and must contain exactly 32 bytes.
  ///
  /// **Warning**: Poly1305 is a one-time authenticator. A keypair must sign
  /// only one message: two tags made with the same keypair let anyone forge
  /// more. Derive a fresh keypair for each message, as ChaCha20-Poly1305
  /// does, or use HMAC for a long-lived key.
  ///
  /// Throws:
  /// - [ArgumentError] on use, if [keypair] is not 32 bytes.
  ///
  /// See also:
  /// - [_Poly1305.pair] to input key(`r`) and secret(`s`) pair separately.
  @override
  MACHashBase<Poly1305Sink> by(List<int> keypair) =>
      Poly1305._owned(KeyCopy(keypair));

  /// Creates a new instance of [_Poly1305] from the two halves of its
  /// keypair.
  ///
  /// Parameters:
  /// - [key] is the key `r` that evaluates the message: exactly 16 bytes.
  /// - [secret] is the key `s` that hides the result: exactly 16 bytes.
  ///
  /// **Warning**: Poly1305 is a one-time authenticator. A keypair must sign
  /// only one message: two tags made with the same keypair let anyone forge
  /// more. Derive a fresh keypair for each message, as ChaCha20-Poly1305
  /// does, or use HMAC for a long-lived key.
  ///
  /// Throws:
  /// - [StateError] if [key] or [secret] is not 16 bytes.
  ///
  /// See also:
  /// - [_Poly1305.by] to input key(`r`) and secret(`s`) pair together.
  MACHashBase<Poly1305Sink> pair(List<int> key, List<int> secret) {
    if (key.length != 16) {
      throw StateError('The key length must be 16 bytes');
    }
    if (secret.length != 16) {
      throw StateError('The secret length must be 16 bytes');
    }
    var pair = Uint8List(32);
    pair.setRange(0, 16, key);
    pair.setRange(16, 32, secret);
    return Poly1305._owned(KeyCopy.owned(pair));
  }
}

/// The Poly1305 MAC (message authentication code) generator for an input
/// message using a 32-byte one-time key.
///
/// {@category Message authentication}
const poly1305 = _Poly1305();

/// Poly1305 MAC generator with a custom 32-byte one-time keypair.
///
/// {@category Message authentication}
final class Poly1305 extends HashBase<Poly1305Sink>
    with MACHashBase<Poly1305Sink> {
  /// The 32-byte authentication keypair: the key `r` in the first 16 bytes,
  /// and the key `s` in the last 16.
  final Uint8List keypair;

  // The copy of the keypair this instance owns, from [_Poly1305.by] or
  // [_Poly1305.pair]; `null` for one made with the `const` constructor.
  final KeyCopy? _copy;

  @override
  final String name = 'Poly1305';

  /// Create a new instance of Poly1305 MAC with a 32-byte keypair. The first
  /// 16 bytes are the key `r` that evaluates the message, and the last 16
  /// bytes are the key `s` that hides the result.
  ///
  /// Parameters:
  /// - [keypair] is required and must contain exactly 32 bytes.
  ///
  /// **Warning**: Poly1305 is a one-time authenticator. A keypair must sign
  /// only one message: two tags made with the same keypair let anyone forge
  /// more. Derive a fresh keypair for each message, as ChaCha20-Poly1305
  /// does, or use HMAC for a long-lived key.
  ///
  /// Throws:
  /// - [ArgumentError] on use, if [keypair] is not 32 bytes.
  ///
  /// The instance keeps [keypair] as given, so [dispose] does not zero it:
  /// `poly1305.by(keypair)` makes a copy that [dispose] zeroes.
  ///
  /// See also:
  /// - [_Poly1305.pair] to input key(`r`) and secret(`s`) pair separately.
  const Poly1305(this.keypair) : _copy = null;

  Poly1305._owned(KeyCopy copy)
      : keypair = copy.bytes,
        _copy = copy;

  @override
  Poly1305Sink createSink() => Poly1305Sink(_copy?.bytes ?? keypair);

  /// Zeroes the copy of the keypair made by `poly1305.by` or
  /// `poly1305.pair`; see [MACHashBase.dispose].
  @override
  void dispose() => _copy?.dispose();
}

/// Computes the Poly1305 MAC (message authentication code) of the given
/// [message] using the given 32-byte one-time [keypair] for authentication.
///
/// Parameters:
/// - [message] is a variable-length list of bytes
/// - [keypair] is required and must contain exactly 32 bytes.
///
/// **Warning**: Poly1305 is a one-time authenticator. A keypair must sign
/// only one message: two tags made with the same keypair let anyone forge
/// more. Derive a fresh keypair for each message, as ChaCha20-Poly1305
/// does, or use HMAC for a long-lived key.
///
/// Throws:
/// - [ArgumentError] if [keypair] is not 32 bytes.
///
/// Example usage:
/// ```
/// final keypair = randomBytes(32);
/// print('TAG(signed): ${poly1305auth(message, keypair)}');
/// ```
///
/// {@category Message authentication}
@pragma('vm:prefer-inline')
HashDigest poly1305auth(List<int> message, List<int> keypair) =>
    poly1305.sign(keypair, message);
