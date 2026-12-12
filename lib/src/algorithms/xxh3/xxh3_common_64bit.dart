// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

const int _stripeLen = 64;
const int _minSecretSize = 136;

// Pseudorandom secret taken directly from FARSH, as little-endian 64-bit words
const List<int> _kSecret64 = <int>[
  0xBE4BA423396CFEB8, 0x1CAD21F72C81017C, 0xDB979083E96DD4DE, //
  0x1F67B3B7A4A44072, 0x78E5C0CC4EE679CB, 0x2172FFCC7DD05A82,
  0x8E2443F7744608B8, 0x4C263A81E69035E0, 0xCB00C391BB52283C,
  0xA32E531B8B65D088, 0x4EF90DA297486471, 0xD8ACDEA946EF1938,
  0x3F349CE33F76FAA8, 0x1D4F0BC7C7BBDCF9, 0x3159B4CD4BE0518A,
  0x647378D9C97E9FC8, 0xC3EBD33483ACC5EA, 0xEB6313FAFFA081C5,
  0x49DAF0B751DD0D17, 0x9E68D429265516D3, 0xFCA1477D58BE162B,
  0xCE31D07AD1B8F88F, 0x280416958F3ACB45, 0x7E404BBBCAFBD7AF,
];

/// The default secret with [seed] added to its even words and subtracted
/// from its odd words, built from [_kSecret64]: filling 24 words is much
/// faster than copying 192 bytes from a constant list.
Uint8List _seededSecret(int seed) {
  final words = Uint64List(24);
  for (int i = 0; i < 24; i += 2) {
    words[i] = _kSecret64[i] + seed;
    words[i + 1] = _kSecret64[i + 1] - seed;
  }
  return words.buffer.asUint8List();
}

/// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
@pragma('vm:prefer-inline')
void _checkSecret(List<int> secret) {
  if (secret.length < _minSecretSize) {
    throw ArgumentError('The secret length must be at least $_minSecretSize');
  }
}

/// A secret prepared once for the 64-bit XXH3 sinks, with the views they
/// read it through. The sinks never write to it, so one instance serves
/// every sink with the same secret: [standard] is built only once.
final class XXH3Secret {
  /// The secret bytes.
  final Uint8List bytes;

  /// The number of stripes in one block: `(secret length - 64) / 8`.
  final int rounds;

  /// The [bytes] viewed as 64-bit words.
  final Uint64List words;

  /// The [bytes] viewed as [ByteData], for unaligned reads.
  final ByteData data;

  /// The last stripe of [bytes] as words, which scramble the accumulators:
  /// the secret's length need not be a multiple of 8, so [words] cannot
  /// reach it.
  final Uint64List scramble;

  XXH3Secret._(this.bytes)
      : rounds = (bytes.lengthInBytes - _stripeLen) >>> 3,
        words = Uint64List.view(bytes.buffer),
        data = bytes.buffer.asByteData(),
        scramble = Uint64List(_stripeLen >>> 3)
          ..buffer.asUint8List().setRange(
                0,
                _stripeLen,
                bytes,
                bytes.lengthInBytes - _stripeLen,
              );

  /// The default secret, shared by every unseeded sink.
  static final XXH3Secret standard = XXH3Secret._(_seededSecret(0));

  /// The default secret derived for a non-zero [seed].
  factory XXH3Secret.seeded(int seed) => XXH3Secret._(_seededSecret(seed));

  /// A copy of a custom [secret].
  ///
  /// Throws [ArgumentError] if [secret] is shorter than 136 bytes.
  factory XXH3Secret.custom(List<int> secret) {
    _checkSecret(secret);
    return XXH3Secret._(_copyBytes(secret));
  }
}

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
ByteData bytesData(List<int> bytes) {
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
ByteData secretData(List<int> secret) {
  _checkSecret(secret);
  return bytesData(secret);
}
