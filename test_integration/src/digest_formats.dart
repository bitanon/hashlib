import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'common.dart';

void digestFormats() {
  section('Digest formats');
  final digest = sha256.string(text);
  show('toString', digest);
  show('hex', digest.hex());
  show('hex upper', digest.hex(true));
  show('base64', digest.base64());
  show('base64 url', digest.base64(urlSafe: true, padding: false));
  show('base32', digest.base32());
  show('base58', digest.base58());
  show('bigInt', digest.bigInt());
  show('number', digest.number());
  show('number 32-bit little', digest.number(32, Endian.little));
  show('bytes', digest.bytes);
  check('length', digest.length, 32);
  check('hex round trip', toHex(fromHex(digest.hex())), digest.hex());
  check('base64 round trip', toHex(fromBase64(digest.base64())), digest.hex());
  check('isEqual digest', digest.isEqual(sha256.string(text)), true);
  check('isEqual bytes', digest.isEqual(digest.bytes), true);
  check('isEqual hex', digest.isEqual(digest.hex()), true);
  check('== other text', digest == sha256.string(key), false);
  check('UTF-8 vs code units', sha256.string('héllo', utf8).hex(),
      sha256.convert(utf8.encode('héllo')).hex());
}
