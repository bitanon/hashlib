// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'keccak_64bit.dart' if (dart.library.js_interop) 'keccak_32bit.dart';

export 'keccak_64bit.dart' if (dart.library.js_interop) 'keccak_32bit.dart';

/// Implementation of Keccak-224 that generates a 224-bit hash.
final class Keccak224Hash extends KeccakHash {
  /// Creates a sink in its initial state.
  Keccak224Hash()
      : super(
          stateSize: 224 >>> 3,
          paddingByte: 0x01,
        );
}

/// Implementation of Keccak-256 that generates a 256-bit hash.
final class Keccak256Hash extends KeccakHash {
  /// Creates a sink in its initial state.
  Keccak256Hash()
      : super(
          stateSize: 256 >>> 3,
          paddingByte: 0x01,
        );
}

/// Implementation of Keccak-384 that generates a 384-bit hash.
final class Keccak384Hash extends KeccakHash {
  /// Creates a sink in its initial state.
  Keccak384Hash()
      : super(
          stateSize: 384 >>> 3,
          paddingByte: 0x01,
        );
}

/// Implementation of Keccak-512 that generates a 512-bit hash.
final class Keccak512Hash extends KeccakHash {
  /// Creates a sink in its initial state.
  Keccak512Hash()
      : super(
          stateSize: 512 >>> 3,
          paddingByte: 0x01,
        );
}
