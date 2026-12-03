import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'common.dart';

void macs() {
  section('MACs');
  show('HMAC/MD5', md5.hmac.by(pw).string(text));
  show('HMAC/SHA-1', sha1.hmac.byString(key).string(text));
  show('HMAC/SHA-512', HMAC(sha512).by(pw).string(text));
  show('HMAC/SHA3-256', HMAC(sha3_256).by(pw).string(text));
  show('HMAC/BLAKE2b-512', blake2b512.hmac.by(pw).string(text));
  show('BLAKE2b-MAC/256', blake2b256.mac.by(pw).string(text));
  show('BLAKE2b-MAC/224', Blake2b(28).mac.by(pw).string(text));
  show('BLAKE2s-MAC/256', blake2s256.mac.by(pw).string(text));

  // BLAKE3 test_vectors.json, keyed_hash, input_len 0
  final b3key = 'whats the Elvish word for friend'.codeUnits;
  check('BLAKE3 keyed', blake3.mac.by(b3key).convert([]).hex(),
      '92b2b75604ed3c761f9d6f62392c8a9227ad0ea3f09573e783f1498a4ed60d26');

  // RFC 4231, test case 2
  final jefe = 'Jefe'.codeUnits;
  final message = 'what do ya want for nothing?'.codeUnits;
  final tag = sha256.hmac.by(jefe).convert(message);
  check('HMAC/SHA-256 RFC 4231', tag.hex(),
      '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843');
  check('HMAC sign', sha256.hmac.sign(jefe, message).isEqual(tag), true);
  check('HMAC verify', sha256.hmac.by(jefe).verify(tag.bytes, message), true);
  check('HMAC verify wrong key', sha256.hmac.verify(pw, tag.bytes, message),
      false);

  // RFC 8439, section 2.5.2
  final keypair = fromHex(
      '85d6be7857556d337f4452fe42d506a80103808afb0db2fd4abff6af4149f51b');
  final forum = 'Cryptographic Forum Research Group'.codeUnits;
  const poly = 'a8061dc1305136c6c22b8baf0c0127a9';
  check('Poly1305 RFC 8439', poly1305.by(keypair).convert(forum).hex(), poly);
  check('poly1305auth', poly1305auth(forum, keypair).hex(), poly);
  final pair = poly1305.pair(keypair.sublist(0, 16), keypair.sublist(16));
  check('Poly1305 pair', pair.convert(forum).hex(), poly);
}
