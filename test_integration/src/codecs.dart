import 'dart:convert';

import 'package:hashlib/codecs.dart';

import 'common.dart';

void codecs() {
  section('Codecs');
  final bytes = utf8.encode(text);
  show('toHex', toHex(bytes));
  show('toBase32', toBase32(bytes));
  show('toBase64', toBase64(bytes));
  // RFC 4648, section 10
  check('Base64 "foobar"', toBase64('foobar'.codeUnits), 'Zm9vYmFy');
  check('Base32 "foobar"', toBase32('foobar'.codeUnits), 'MZXW6YTBOI======');
  check('Base32 round trip', utf8.decode(fromBase32(toBase32(bytes))), text);
}
