// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/algorithms/bcrypt/bcrypt.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/random.dart';

/// The [Bcrypt] algorithm version
///
/// {@category Password hashing}
enum BcryptVersion {
  /// This is a revised version of original v2 with UTF-8 character support
  /// and inclusion of the null terminator with the password.
  $2a._('2a'),

  /// This is the bug-fixed version of OpenBSD implementation of bcrypt, which
  /// fixes the support for password longer than 255 characters.
  $2b._('2b'),

  /// This was introduced by PHP `crypt_blowfish` implementation to mark hashes
  /// generated with a bug in their implementation.
  ///
  /// The bug is not emulated: `$2x` is hashed like the other versions, so it
  /// matches PHP only for passwords without bytes of 0x80 or above.
  $2x._('2x'),

  /// This was introduced by PHP `crypt_blowfish` implementation to mark hashes
  /// generated after fixing the bug in their implementation.
  $2y._('2y');

  /// The name of this version
  final String name;

  const BcryptVersion._(this.name);

  /// Gets the version from string name
  static BcryptVersion fromName(String name) => switch (name) {
        '2a' => BcryptVersion.$2a,
        '2b' => BcryptVersion.$2b,
        '2x' => BcryptVersion.$2x,
        '2y' => BcryptVersion.$2y,
        _ => throw FormatException('Invalid version'),
      };
}

/// The HashDigest for Bcrypt with [BcryptContext]
///
/// {@category Password hashing}
final class BcryptHashDigest extends HashDigest {
  /// The Bcrypt configuration that produced this digest.
  final BcryptContext ctx;

  /// Creates a [BcryptHashDigest] from the [ctx] and the raw output [bytes].
  const BcryptHashDigest(this.ctx, super.bytes);

  @override
  String toString() => encoded();

  /// Gets a PHC-compliant encoded string
  String encoded() => ctx.toEncoded(bytes);
}

// The problem with [cost], or null when it is valid.
String? _checkCost(int cost) {
  if (cost < 0) return 'The cost must be at least 0';
  if (cost > 31) return 'The cost must be at most 31';
  return null;
}

/// The configuration used by the [Bcrypt] algorithm
///
/// {@category Password hashing}
final class BcryptContext {
  /// The BCrypt version
  final BcryptVersion version;

  /// Number of rounds in terms of power of 2
  final int cost;

  /// 16-byte salt
  final Uint8List salt;

  const BcryptContext._({
    required this.salt,
    required this.version,
    required this.cost,
  });

  /// Creates an [BcryptContext] instance from encoded string.
  ///
  /// Parameters:
  /// - [version] : The BcryptVersion to use. Default `BcryptVersion.$2b`.
  /// - [salt] : An uniquely and randomly generated string.
  /// - [cost] : Number of rounds in terms of power of 2, from 0 to 31. Other
  ///   implementations require at least 4, so a hash with a lower cost may
  ///   not verify elsewhere.
  ///
  /// Throws:
  /// - [ArgumentError] if [cost] is outside 0 to 31 or [salt] is not 16
  ///   bytes long.
  factory BcryptContext({
    required int cost,
    List<int>? salt,
    BcryptVersion version = BcryptVersion.$2b,
  }) {
    // validate parameters
    final error = _checkCost(cost);
    if (error != null) {
      throw ArgumentError(error);
    }
    salt ??= randomBytes(16);
    if (salt.length != 16) {
      throw ArgumentError('The salt must be exactly 16-bytes');
    }
    return BcryptContext._(
      cost: cost,
      version: version,
      salt: salt is Uint8List ? salt : Uint8List.fromList(salt),
    );
  }

  /// Creates an [BcryptContext] instance from encoded string.
  ///
  /// The encoded string may look like this:
  /// `$2a$12$WApznUOJfkEGSmYRfnkrPOr466oFDCaj4b6HY3EXGvfxm43seyhgC`
  ///
  /// The encoded cost sets the time spent. To bound it for a hash you did not
  /// make, pass [maxCost]; `null` sets no limit.
  ///
  /// Throws:
  /// - [FormatException] if the cost is missing, is not a number from 0 to
  ///   31, or is above [maxCost].
  factory BcryptContext.fromEncoded(CryptData data, {int? maxCost}) {
    var version = BcryptVersion.fromName(data.id);
    var cost = int.tryParse(data.salt ?? '');
    if (cost == null) {
      throw FormatException('Invalid cost');
    }
    if (maxCost != null && cost > maxCost) {
      throw FormatException('cost=$cost is above limit: $maxCost');
    }
    final error = _checkCost(cost);
    if (error != null) {
      throw FormatException(error);
    }
    Uint8List? salt;
    var hash = data.hash;
    if (hash != null) {
      if (hash.length != 22 && hash.length != 53) {
        throw FormatException('Invalid hash');
      }
      salt = fromBase64(
        hash.substring(0, 22),
        codec: Base64Codec.bcrypt,
      );
    }
    return BcryptContext(
      salt: salt,
      cost: cost,
      version: version,
    );
  }

  /// Gets a PHC-compliant encoded string
  String toEncoded([Uint8List? hashBytes]) {
    var hash = toBase64(salt, codec: Base64Codec.bcrypt);
    if (hashBytes != null) {
      hash += toBase64(hashBytes, codec: Base64Codec.bcrypt);
    }
    return toCrypt(
      CryptDataBuilder(version.name)
          .salt('$cost'.padLeft(2, '0'))
          .hash(hash)
          .build(),
    );
  }

  /// Make the 72-byte key from the password: the password bytes and a zero
  /// terminator, repeated to fill 72 bytes. It is the same for every
  /// [BcryptVersion]; a password longer than 72 bytes is truncated.
  Uint32List makePassword(List<int> password) {
    int i, j;
    var long32 = Uint32List(18);
    var long = Uint8List.view(long32.buffer);
    var pass8 = Uint8List.fromList(password);
    for (i = 0; i < 72 && i < pass8.length; i++) {
      long[i] = pass8[i];
    }
    wipe(pass8);
    if (i < 72) {
      long[i++] = 0;
    }
    for (j = 0; i < 72; i++, j++) {
      long[i] = long[j];
    }
    for (i = 0; i < 18; ++i) {
      j = long32[i];
      j = ((j << 24) & 0xff000000) |
          ((j << 8) & 0x00ff0000) |
          ((j >>> 8) & 0x0000ff00) |
          ((j >>> 24) & 0x000000ff);
      long32[i] = j;
    }
    return long32;
  }
}
