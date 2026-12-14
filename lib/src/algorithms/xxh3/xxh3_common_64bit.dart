// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

part of 'xxh3_64bit.dart';

// The pseudorandom default secret, taken directly from FARSH: its
// little-endian 64-bit word at each byte offset the code reads. The
// short-input paths read the default secret from these constants, not from
// memory, and [_seededSecret] builds a sink's copy from them.
const int _kSecretAt0 = 0xBE4BA423396CFEB8;
const int _kSecretAt3 = 0x81017CBE4BA42339;
const int _kSecretAt8 = 0x1CAD21F72C81017C;
const int _kSecretAt11 = 0x6DD4DE1CAD21F72C;
const int _kSecretAt16 = 0xDB979083E96DD4DE;
const int _kSecretAt19 = 0xA44072DB979083E9;
const int _kSecretAt24 = 0x1F67B3B7A4A44072;
const int _kSecretAt27 = 0xE679CB1F67B3B7A4;
const int _kSecretAt32 = 0x78E5C0CC4EE679CB;
const int _kSecretAt35 = 0xD05A8278E5C0CC4E;
const int _kSecretAt40 = 0x2172FFCC7DD05A82;
const int _kSecretAt43 = 0x4608B82172FFCC7D;
const int _kSecretAt48 = 0x8E2443F7744608B8;
const int _kSecretAt51 = 0x9035E08E2443F774;
const int _kSecretAt56 = 0x4C263A81E69035E0;
const int _kSecretAt59 = 0x52283C4C263A81E6;
const int _kSecretAt64 = 0xCB00C391BB52283C;
const int _kSecretAt67 = 0x65D088CB00C391BB;
const int _kSecretAt72 = 0xA32E531B8B65D088;
const int _kSecretAt75 = 0x486471A32E531B8B;
const int _kSecretAt80 = 0x4EF90DA297486471;
const int _kSecretAt83 = 0xEF19384EF90DA297;
const int _kSecretAt88 = 0xD8ACDEA946EF1938;
const int _kSecretAt91 = 0x76FAA8D8ACDEA946;
const int _kSecretAt96 = 0x3F349CE33F76FAA8;
const int _kSecretAt99 = 0xBBDCF93F349CE33F;
const int _kSecretAt103 = 0x4F0BC7C7BBDCF93F;
const int _kSecretAt104 = 0x1D4F0BC7C7BBDCF9;
const int _kSecretAt107 = 0xE0518A1D4F0BC7C7;
const int _kSecretAt111 = 0x59B4CD4BE0518A1D;
const int _kSecretAt112 = 0x3159B4CD4BE0518A;
const int _kSecretAt119 = 0x7378D9C97E9FC831;
const int _kSecretAt120 = 0x647378D9C97E9FC8;
const int _kSecretAt127 = 0xEBD33483ACC5EA64;
const int _kSecretAt128 = 0xC3EBD33483ACC5EA;
const int _kSecretAt136 = 0xEB6313FAFFA081C5;
const int _kSecretAt144 = 0x49DAF0B751DD0D17;
const int _kSecretAt152 = 0x9E68D429265516D3;
const int _kSecretAt160 = 0xFCA1477D58BE162B;
const int _kSecretAt168 = 0xCE31D07AD1B8F88F;
const int _kSecretAt176 = 0x280416958F3ACB45;
const int _kSecretAt184 = 0x7E404BBBCAFBD7AF;

/// The default secret as little-endian 64-bit words, with [seed] added to
/// its even words and subtracted from its odd words, and one zero word
/// after its end for [_wordAt]. Each sink builds its own, so the library
/// keeps none in memory: storing the constant words one by one takes half
/// the time of a loop over a constant list.
Uint64List _seededSecret(int seed) {
  final words = Uint64List(25);
  words[0] = _kSecretAt0 + seed;
  words[1] = _kSecretAt8 - seed;
  words[2] = _kSecretAt16 + seed;
  words[3] = _kSecretAt24 - seed;
  words[4] = _kSecretAt32 + seed;
  words[5] = _kSecretAt40 - seed;
  words[6] = _kSecretAt48 + seed;
  words[7] = _kSecretAt56 - seed;
  words[8] = _kSecretAt64 + seed;
  words[9] = _kSecretAt72 - seed;
  words[10] = _kSecretAt80 + seed;
  words[11] = _kSecretAt88 - seed;
  words[12] = _kSecretAt96 + seed;
  words[13] = _kSecretAt104 - seed;
  words[14] = _kSecretAt112 + seed;
  words[15] = _kSecretAt120 - seed;
  words[16] = _kSecretAt128 + seed;
  words[17] = _kSecretAt136 - seed;
  words[18] = _kSecretAt144 + seed;
  words[19] = _kSecretAt152 - seed;
  words[20] = _kSecretAt160 + seed;
  words[21] = _kSecretAt168 - seed;
  words[22] = _kSecretAt176 + seed;
  words[23] = _kSecretAt184 - seed;
  return words;
}

/// [ArgumentError] kept out of line so that inlined check does not build it
@pragma('vm:never-inline')
Never _throwShortSecret() {
  throw ArgumentError('The secret length must be at least $_minSecretSize');
}

/// A copy of a custom [secret] as little-endian 64-bit words, whose last
/// word is padded with zeros, and one zero word after it for [_wordAt].
///
/// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
Uint64List _customSecret(List<int> secret) {
  if (secret.length < _minSecretSize) {
    _throwShortSecret();
  }
  final words = Uint64List((secret.length >>> 3) + 1);
  final bytes = Uint8List.view(words.buffer);
  for (int i = 0; i < secret.length; i++) {
    bytes[i] = secret[i];
  }
  return words;
}

/// The little-endian 64-bit word at byte [offset] of the secret [words],
/// for any [offset]: [words] holds one more word after the last one read.
@pragma('vm:prefer-inline')
int _wordAt(Uint64List words, int offset) {
  final i = offset >>> 3;
  final r = (offset & 7) << 3;
  // On the VM, shifting left by 64 gives 0.
  return (words[i] >>> r) | (words[i + 1] << (64 - r));
}

/// The last stripe of a secret of [length] bytes, as words: they scramble
/// the accumulators after each block.
Uint64List _lastStripe(Uint64List words, int length) {
  final key = Uint64List(_stripeLen >>> 3);
  for (int i = 0, t = length - _stripeLen; i < key.length; i++, t += 8) {
    key[i] = _wordAt(words, t);
  }
  return key;
}

/// The little-endian 64-bit word at byte [offset] of [key], or [standard],
/// the same word of the default secret, when [key] is null. Callers pass a
/// constant [standard], which the compiler puts in the code.
@pragma('vm:prefer-inline')
int _secretWord(ByteData? key, int offset, int standard) =>
    key == null ? standard : key.getUint64(offset, Endian.little);

/// [_secretWord] for the 32-bit word at byte [offset].
@pragma('vm:prefer-inline')
int _secretHalf(ByteData? key, int offset, int standard) =>
    key == null ? standard : key.getUint32(offset, Endian.little);

/// A copy of [bytes]; a loop is faster than `Uint8List.fromList` here.
Uint8List _copyBytes(List<int> bytes) {
  final copy = Uint8List(bytes.length);
  for (int i = 0; i < bytes.length; i++) {
    copy[i] = bytes[i];
  }
  return copy;
}

/// [bytes] as [ByteData]: a view of a [Uint8List] in place, otherwise a
/// copy, whose bytes keep the low 8 bits of each value as a sink's buffer
/// does.
@pragma('vm:prefer-inline')
ByteData _bytesData(List<int> bytes) {
  if (bytes is Uint8List) {
    return bytes.buffer.asByteData(bytes.offsetInBytes, bytes.length);
  }
  return _copyBytes(bytes).buffer.asByteData();
}

/// A custom [secret] as [ByteData] for the short-input paths, which read it
/// only during the call: a [Uint8List] is read in place.
///
/// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
@pragma('vm:prefer-inline')
ByteData _secretData(List<int> secret) {
  if (secret.length < _minSecretSize) {
    _throwShortSecret();
  }
  return _bytesData(secret);
}
