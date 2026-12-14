// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

void main() {
  const text = 'Happy Hashing!';

  print('Fingerprints of "$text"');
  print('  sha256     ${sha256.string(text)}');
  print('  sha3_256   ${sha3_256.string(text)}');
  print('  blake3     ${blake3.string(text)}');
  print('  xxh3       ${xxh3.string(text)}  (fast, not secure)');
  print('  crc32      ${crc32code(text)}  (checksum)');
  print('');

  print('A message signed with a key');
  final mac = sha256.hmac.byString('shared key');
  final tag = mac.string('transfer 100 coins');
  print('  hmac       $tag');
  print('  verified   ${mac.verify(tag.bytes, toUtf8('transfer 100 coins'))}');
  mac.dispose();
  print('');

  print('A password, stored and checked');
  // Demo only: a fixed salt and the `test` preset keep the output the same
  // and fast. For real passwords: randomBytes(16) and a stronger preset.
  final stored = argon2id(
    toUtf8('correct horse'),
    toUtf8('saltsalt'),
    security: Argon2Security.test,
  ).encoded();
  print('  argon2id   $stored');
  print('  right      ${argon2Verify(stored, toUtf8('correct horse'))}');
  print('  wrong      ${argon2Verify(stored, toUtf8('wrong horse'))}');
  print('');

  print('Keys and codes');
  final okm = hkdf(toUtf8('input key material'),
      salt: toUtf8('salt'), info: toUtf8('aes key'), keyLength: 16);
  print('  hkdf       $okm');
  final secret = toUtf8('12345678901234567890');
  final counter = fromNumber(1, 8, msbFirst: true);
  print('  hotp       ${HOTP(secret, counter: counter).value()}  (RFC 4226)');
  final id =
      uuid.v5(namespace: Namespace.url.value, name: 'https://bitanon.dev');
  print('  uuid v5    $id');
}
