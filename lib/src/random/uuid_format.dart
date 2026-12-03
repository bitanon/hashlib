// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

// '0123456789abcdef' as character codes
const List<int> _hex = [
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
];

/// Formats 16 bytes as a lowercase UUID string:
/// `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.
String $formatUuid(List<int> bytes) {
  int i, j, x;
  final out = Uint8List(36);
  for (i = j = 0; i < 16; ++i) {
    if (i == 4 || i == 6 || i == 8 || i == 10) {
      out[j++] = 0x2D; // '-'
    }
    x = bytes[i];
    out[j++] = _hex[(x >>> 4) & 0xF];
    out[j++] = _hex[x & 0xF];
  }
  return String.fromCharCodes(out);
}
