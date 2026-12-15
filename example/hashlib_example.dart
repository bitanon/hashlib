import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

void main() {
  var text = "Happy Hashing!";
  print("text => $text");

  final key = "password";
  // Demo only: a fixed salt keeps the output the same on every run. For
  // real passwords, make a new random salt for each one: randomBytes(16).
  final salt = "some salt";
  print("key => $key");
  print("salt => $salt");
  print('');

  final pw = toUtf8(key);
  final iv = toUtf8(salt);

  // Example of hash-code generations
  print('XXH32 => ${xxh32code(text)}');
  print('XXH3 of bytes => ${xxh3.codeBytes(toUtf8(text))}');
  print('CRC32 => ${crc32code(text)}');
  print('CRC32 of bytes => ${crc32.codeBytes(toUtf8(text))}');
  print('Adler32 => ${adler32code(text)}');
  print('CRC16 => ${crc16code(text)}');
  print('CRC32C => ${CRC32(CRC32Params.castagnoli).code(text)}');
  print('CRC16/MODBUS => ${CRC16(CRC16Params.modbus).code(text)}');
  print('');

  // Examples of Hash generation
  print('CRC64 => ${crc64sum(text)}');
  print('XXH64 => ${xxh64sum(text)}');
  print('XXH3 => ${xxh3sum(text)}');
  print('XXH128 => ${xxh128sum(text)}');
  print('MD2 => ${md2.string(text)}');
  print('MD4 => ${md4.string(text)}');
  print('MD5 => ${md5.string(text)}');
  print('SHA-1 => ${sha1.string(text)}');
  print('SHA-224 => ${sha224.string(text)}');
  print('SHA-256 => ${sha256.string(text)}');
  print('SHA-384 => ${sha384.string(text)}');
  print('SHA-512 => ${sha512.string(text)}');
  print('SHA-512/224 => ${sha512t224.string(text)}');
  print('SHA-512/256 => ${sha512t256.string(text)}');
  print('SHA3-224 => ${sha3_224.string(text)}');
  print('SHA3-256 => ${sha3_256.string(text)}');
  print('SHA3-384 => ${sha3_384.string(text)}');
  print('SHA3-512 => ${sha3_512.string(text)}');
  print('Keccak-224 => ${keccak224.string(text)}');
  print('Keccak-256 => ${keccak256.string(text)}');
  print('Keccak-384 => ${keccak384.string(text)}');
  print('Keccak-512 => ${keccak512.string(text)}');
  print('SHAKE-128 => ${shake128.of(20).string(text)}');
  print('SHAKE-256 => ${shake256.of(20).string(text)}');
  print('BLAKE2s-256 => ${blake2s256.string(text)}');
  print('BLAKE2b-512 => ${blake2b512.string(text)}');
  print('SM3 => ${sm3.string(text)}');
  print('');

  // Examples of MAC generations
  print('HMAC/MD5 => ${md5.hmac.by(pw).string(text)}');
  print('HMAC/SHA1 => ${sha1.hmac.byString(text)}');
  print('HMAC/SHA256 => ${sha256.hmac.byString(key).string(text)}');
  print('HMAC/SHA3-256 => ${HMAC(sha3_256).by(pw).string(text)}');
  print("HMAC/BLAKE2b-256 => ${blake2b512.hmac.by(pw).string(text)}");
  print("BLAKE-2b-MAC/256 => ${blake2b256.mac.by(pw).string(text)}");
  print("BLAKE-2b-MAC/224 => ${Blake2b(28).mac.by(pw).string(text)}");
  print('');

  // Examples of key derivation and output of any length
  print('HKDF => ${hkdf(pw, salt: iv, info: toUtf8('enc'), keyLength: 32)}');
  print('BLAKE3-KDF => ${blake3.deriveKey('example 2026 keys').convert(pw)}');
  print('SHAKE-256/64 => ${shake256.of(64).string(text)}');
  print('BLAKE3/64 => ${blake3.of(64).string(text)}');
  print('');

  // Examples of OTP generation
  int nw = DateTime.now().millisecondsSinceEpoch ~/ 30000;
  var counter = fromHex(nw.toRadixString(16).padLeft(16, '0'));
  print('TOTP[time=$nw] => ${TOTP(iv).value()}');
  print('HOTP[counter=$nw] => ${HOTP(iv, counter: counter).value()}');
  var totp = TOTP(iv, label: 'alice@example.com', issuer: 'Example');
  final nextAt = DateTime.now().add(totp.period);
  print('TOTP next => ${totp.valueStringAt(nextAt)}');
  print('TOTP verify => ${totp.verify(totp.value())}');
  print('TOTP uri => ${totp.uri}');
  totp.dispose();
  print('');

  var random = randomString(16, lower: true, upper: true, numeric: true);
  print('Random => $random');
  print(
      'UUIDv5 => ${uuid.v5(namespace: Namespace.url.value, name: 'https://bitanon.dev')}');
}
