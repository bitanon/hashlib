// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

/// A block of zeros that [wipe] copies from. Nothing writes to it.
final _zeros = Uint8List(4096);

/// Sets every byte of [bytes] to zero, and no byte outside it.
///
/// It copies from a block of zeros with `setRange`, a memmove between typed
/// lists. On the VM that is about 7x faster than `fillRange` for a 1 KiB
/// `Uint32List` and 60x for a 4 KiB one, as `fillRange` stores each element
/// with a call. A hash state of up to 16 words is zeroed by a loop instead,
/// 3-7x faster than making the byte view `setRange` needs.
void wipe(TypedData bytes) {
  if (bytes is Uint32List && bytes.length <= 16) {
    for (int i = 0; i < bytes.length; i++) {
      bytes[i] = 0;
    }
    return;
  }
  if (bytes is! Uint8List) {
    bytes = Uint8List.view(
      bytes.buffer,
      bytes.offsetInBytes,
      bytes.lengthInBytes,
    );
  }
  final n = bytes.length;
  int i = 0;
  for (; n - i > 4096; i += 4096) {
    bytes.setRange(i, i + 4096, _zeros);
  }
  bytes.setRange(i, n, _zeros);
}
