// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/algorithms/bcrypt/bcrypt.dart';
import 'package:hashlib/src/algorithms/bcrypt/common.dart';
import 'package:hashlib/src/algorithms/bcrypt/security.dart';

export 'algorithms/bcrypt/bcrypt.dart' show Bcrypt;
export 'algorithms/bcrypt/common.dart'
    show BcryptContext, BcryptHashDigest, BcryptVersion;
export 'algorithms/bcrypt/security.dart' show BcryptSecurity;

/// Generate a secure password using the [Bcrypt] algorithm.
///
/// [Bcrypt][wiki] is a password hashing algorithm based on the Blowfish cipher.
/// It uses a unique salt and a configurable cost factor to prevent rainbow
/// table attacks and remain secure as hardware improves. Bcrypt's iterative
/// hashing and expensive key setup phase ensure resistance to brute-force
/// attacks.
///
/// Parameters:
/// - [password] : The password to hash. The algorithm uses first 72 bytes, and
///   the rest are ignored.
/// - [salt] : An randomly generated 16-byte string.
/// - [nb] : Number of rounds in terms of power of 2, from 0 to 31. Other
///   implementations require at least 4, so a hash with a lower cost may not
///   verify elsewhere.
/// - [version] : The [BcryptVersion] to use. Default [BcryptVersion.$2b]
/// - [security] : The default parameter source for [nb] if not provided
///   (default is [BcryptSecurity.good]).
///
/// [wiki]: https://en.wikipedia.org/wiki/Bcrypt
///
/// {@category Password hashing}
BcryptHashDigest bcryptDigest(
  List<int> password, {
  List<int>? salt,
  BcryptVersion version = BcryptVersion.$2b,
  BcryptSecurity security = BcryptSecurity.good,
  int? nb,
}) =>
    Bcrypt(
      version: version,
      salt: salt,
      cost: nb ?? security.nb,
    ).convert(password);

/// Generate the encoded salt to be used by the [Bcrypt] algorithm.
///
/// Parameters:
/// - [nb] : Number of rounds in terms of power of 2, from 0 to 31. Other
///   implementations require at least 4, so a hash with a lower cost may not
///   verify elsewhere.
/// - [version] : The [BcryptVersion] to use. Default [BcryptVersion.$2b]
/// - [security] : The default parameter source for [nb] if not provided
///   (default is [BcryptSecurity.good]).
///
/// {@category Password hashing}
String bcryptSalt({
  int? nb,
  BcryptVersion version = BcryptVersion.$2b,
  BcryptSecurity security = BcryptSecurity.good,
}) =>
    BcryptContext(
      version: version,
      cost: nb ?? security.nb,
    ).toEncoded();

/// Generates a secure password using the [Bcrypt] algorithm, and returns a
/// 60-byte encoded string containing the version, cost, salt, and password.
///
/// Parameters:
/// - [password] : The password to hash. The algorithm uses first 72 bytes, and
///   the rest are ignored.
/// - [salt] : Encoded salt, e.g.: `$2b$04$SQe9knOzepOVKoYXo9xTte`
///   If not provided, [bcryptSalt] is used to get a random one.
///
/// **Note**: Complete encoded string is also accepted, e.g.:
///   `$2b$04$SQe9knOzepOVKoYXo9xTteNYr6MBwVz4tpriJVe3PNgYufGIsgKcW`
///
/// Throws:
/// - [FormatException] if [salt] is not a valid encoded bcrypt salt.
///
/// {@category Password hashing}
String bcrypt(List<int> password, [String? salt]) =>
    Bcrypt.fromEncoded(fromCrypt(salt ?? bcryptSalt()))
        .convert(password)
        .encoded();

/// Verifies if the [plain] password was derived from the [encoded] hash.
///
/// The encoded hash may look like this:
/// `$2b$04$SQe9knOzepOVKoYXo9xTteNYr6MBwVz4tpriJVe3PNgYufGIsgKcW`
///
/// Pass only a hash from your own store: its cost sets the time this call
/// spends, so a hash from elsewhere can ask for hours. To bound it, pass
/// [maxCost], such as the cost your own hashes use; `null` sets no limit.
///
/// Throws:
/// - [FormatException] if [encoded] is not a complete bcrypt hash: the part
///   after the cost must be 53 characters, the salt and the hash, all in the
///   crypt alphabet, and the cost from 0 to 31. Also if the cost is above
///   [maxCost].
///
/// {@category Password hashing}
bool bcryptVerify(String encoded, List<int> plain, {int? maxCost}) {
  var data = fromCrypt(encoded);
  var hash = data.hash;
  if (hash == null || hash.length != 53) {
    throw FormatException('Invalid hash');
  }
  var hashBytes = fromBase64(hash.substring(22), codec: Base64Codec.bcrypt);
  var instance = Bcrypt.fromEncoded(data, maxCost: maxCost);
  return instance.verify(hashBytes, plain);
}
