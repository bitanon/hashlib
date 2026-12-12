import 'dart:convert' show latin1;
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'harness.dart';

void digestFormats() {
  section('Digest formats');
  final digest = sha256.string(text);
  final formats = <String, Object Function()>{
    'toString': () => '$digest',
    'hex': () => digest.hex(),
    'hex upper': () => digest.hex(true),
    'binary': () => digest.binary(),
    'octal': () => digest.octal(),
    'base32': () => digest.base32(),
    'base32 lower, no padding': () =>
        digest.base32(upper: false, padding: false),
    'base36': () => digest.base36(),
    'base45': () => digest.base45(),
    'base58': () => digest.base58(),
    'base62': () => digest.base62(),
    'base64': () => digest.base64(),
    'base64 url, no padding': () =>
        digest.base64(urlSafe: true, padding: false),
    'base85': () => digest.base85(),
    'bech32': () => digest.bech32('hash'),
    'multibase': () => digest.multibase(),
    'bigInt': () => digest.bigInt(),
    'bigInt little-endian': () => digest.bigInt(endian: Endian.little),
    'number': () => digest.number(),
    'number 32-bit little-endian': () => digest.number(32, Endian.little),
    'bytes': () => digest.bytes,
    'buffer': () => digest.buffer.lengthInBytes,
    'latin1': () => digest.to(latin1).length,
  };
  formats.forEach((name, format) => run(name, format));

  check('length', digest.length, 32);
  check('hex round trip', toHex(fromHex(digest.hex())), digest.hex());
  check('base64 round trip', toHex(fromBase64(digest.base64())), digest.hex());
  check('isEqual digest', digest.isEqual(sha256.string(text)), true);
  check('isEqual bytes', digest.isEqual(digest.bytes), true);
  check('isEqual hex', digest.isEqual(digest.hex()), true);
  check('isEqual other', digest.isEqual(sha256.string(key)), false);
  check('==', digest == sha256.string(text), true);
  check('hashCode', digest.hashCode, sha256.string(text).hashCode);
  check('HashDigest()', HashDigest(digest.bytes).hex(), digest.hex());
  final derived = sha256.hmac.byString(key).string(text)..dispose();
  check('dispose zeroes the bytes', derived.bytes.every((b) => b == 0), true);

  // text input: code units by default, or any Encoding
  final ascii = HashDigest(Uint8List.fromList(text.codeUnits));
  check('ascii', ascii.ascii(), text);
  check('utf8', ascii.utf8(), text);
}
