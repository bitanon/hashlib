import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'common.dart';

void keyDerivation() {
  section('Key derivation');
  // RFC 9106, section 5.3 (Argon2id); `test` is m=32, t=3, p=4
  final argon2 = argon2id(
    List.filled(32, 1),
    List.filled(16, 2),
    hashLength: 32,
    key: List.filled(8, 3),
    personalization: List.filled(12, 4),
    security: Argon2Security.test,
  );
  check('Argon2id RFC 9106', argon2.hex(),
      '0d640df58d78766c08c037a34a8b53c9d01ef0452d75b65eb52520e96b01e659');
  const test = Argon2Security.test;
  show('Argon2i', argon2i(pw, iv, security: test));
  show('Argon2d', argon2d(pw, iv, security: test));
  final stored = argon2id(pw, iv, security: test).encoded();
  show('Argon2id encoded', stored);
  check('argon2Verify', argon2Verify(stored, pw), true);
  check('argon2Verify wrong', argon2Verify(stored, iv), false);
  check('Argon2.fromEncoded', Argon2.fromEncoded(fromCrypt(stored)).encode(pw),
      stored);

  // RFC 7914, section 12, first vector
  final scryptKey = scrypt([], [], N: 16, r: 1, p: 1, dklen: 64);
  check(
      'scrypt RFC 7914',
      scryptKey.hex(),
      '77d6576238657b203b19ca42c18a0497f16b4844e3074ae8dfdffa3fede21442'
          'fcd0069ded0948f8326a753a0fc81f17e8d3e0fb2e0d3628cf35e20c38d18906');
  final scryptKdf = Scrypt.fromSecurity(ScryptSecurity.test, salt: iv);
  check(
      'Scrypt verify', scryptKdf.verify(scryptKdf.convert(pw).bytes, pw), true);

  // https://www.openwall.com/crypt/, the crypt_blowfish wrapper.c tests
  const known = r'$2a$05$CCCCCCCCCCCCCCCCCCCCC.E5YPO9kmyuRGyh0XouQYb4YMJKvyOeW';
  check('bcryptVerify known', bcryptVerify(known, 'U*U'.codeUnits), true);
  final hashed = bcrypt(pw, bcryptSalt(security: BcryptSecurity.little));
  show('bcrypt', hashed);
  check('bcryptVerify', bcryptVerify(hashed, pw), true);
  check('bcryptVerify wrong', bcryptVerify(hashed, iv), false);
  final digest2y = bcryptDigest(pw, version: BcryptVersion.$2y, nb: 4);
  show('bcryptDigest 2y', digest2y.encoded());

  // RFC 6070, PBKDF2-HMAC-SHA1, c = 2
  final sha1Kdf = sha1.pbkdf2('salt'.codeUnits, iterations: 2, keyLength: 20);
  check('PBKDF2/SHA-1 RFC 6070', sha1Kdf.hex(pw),
      'ea6c014dc72d6f8ccd1ed92ace1d41f0d8de8957');
  show('PBKDF2/SHA-256', pbkdf2(pw, iv, 1000, 32));
  show('PBKDF2/BLAKE2b-256 HMAC',
      blake2b256.pbkdf2(iv, iterations: 100).hex(pw));
  show('PBKDF2/BLAKE2b-256 MAC',
      blake2b256.mac.pbkdf2(iv, iterations: 100).hex(pw));
  final kdf = PBKDF2(sha256.hmac, 100, salt: iv, keyLength: 32);
  check('PBKDF2 verify', kdf.verify(kdf.convert(pw).bytes, pw), true);
  check('PBKDF2 == pbkdf2()', kdf.convert(pw).hex(),
      pbkdf2(pw, iv, 100, 32).hex());
}
