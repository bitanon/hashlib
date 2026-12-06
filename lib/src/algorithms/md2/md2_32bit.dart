// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/md2/md2_common.dart';

/// MD2 for the web (dart2js and dart2wasm).
///
/// It keeps the 48-byte state in [state] and loops over it. The unrolled
/// version in `md2_64bit.dart` is faster on node only in some processes:
/// V8's OSR of its long round loop makes the rest ~30% slower than this.
final class MD2Hash extends MD2HashBase {
  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    int i, j, t;
    for (i = 0; i < 16; i++) {
      state[16 + i] = block[i];
      state[32 + i] = block[i] ^ state[i];
    }
    t = 0;
    for (i = 0; i < 18; i++) {
      for (j = 0; j < 48; ++j) {
        t = state[j] ^= md2Pi[t];
      }
      t = (t + i) & 0xFF;
    }
    t = checksum[15];
    for (i = 0; i < 16; i++) {
      t = checksum[i] ^= md2Pi[block[i] ^ t];
    }
  }
}
