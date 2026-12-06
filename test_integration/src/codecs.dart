import 'dart:convert';

import 'package:hashlib/codecs.dart';

import 'harness.dart';

// package:hashlib/codecs.dart re-exports convertlib, which tests itself;
// this only proves the re-export resolves in a consumer project.
void codecs() {
  section('Codecs');
  final bytes = utf8.encode(text);
  check('hex', utf8.decode(fromHex(toHex(bytes))), text);
  check('base32', utf8.decode(fromBase32(toBase32(bytes))), text);
  check('base64', utf8.decode(fromBase64(toBase64(bytes))), text);
  check('base58', utf8.decode(fromBase58(toBase58(bytes))), text);
  check('crypt', fromCrypt(r'$argon2id$v=19$m=8,t=1,p=1$c2FsdA$aGFzaA').id,
      'argon2id');
}
