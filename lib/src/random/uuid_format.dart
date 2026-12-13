// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

// '0123456789abcdef' as character codes
const List<int> _hex = [
  0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, //
  0x38, 0x39, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66,
];

/// Formats four 32-bit words, most significant first, as a lowercase UUID
/// string: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`. Only the low 32 bits of
/// each word are read, so the same code runs on the VM and the web.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
String $formatUuid(int a, int b, int c, int d) {
  // In range: [out] has 36 bytes, and each index into the 16 of [_hex] is
  // masked to 4 bits.
  final out = Uint8List(36);
  out[0] = _hex[(a >>> 28) & 0xF];
  out[1] = _hex[(a >>> 24) & 0xF];
  out[2] = _hex[(a >>> 20) & 0xF];
  out[3] = _hex[(a >>> 16) & 0xF];
  out[4] = _hex[(a >>> 12) & 0xF];
  out[5] = _hex[(a >>> 8) & 0xF];
  out[6] = _hex[(a >>> 4) & 0xF];
  out[7] = _hex[a & 0xF];
  out[8] = 0x2D; // '-'
  out[9] = _hex[(b >>> 28) & 0xF];
  out[10] = _hex[(b >>> 24) & 0xF];
  out[11] = _hex[(b >>> 20) & 0xF];
  out[12] = _hex[(b >>> 16) & 0xF];
  out[13] = 0x2D; // '-'
  out[14] = _hex[(b >>> 12) & 0xF];
  out[15] = _hex[(b >>> 8) & 0xF];
  out[16] = _hex[(b >>> 4) & 0xF];
  out[17] = _hex[b & 0xF];
  out[18] = 0x2D; // '-'
  out[19] = _hex[(c >>> 28) & 0xF];
  out[20] = _hex[(c >>> 24) & 0xF];
  out[21] = _hex[(c >>> 20) & 0xF];
  out[22] = _hex[(c >>> 16) & 0xF];
  out[23] = 0x2D; // '-'
  out[24] = _hex[(c >>> 12) & 0xF];
  out[25] = _hex[(c >>> 8) & 0xF];
  out[26] = _hex[(c >>> 4) & 0xF];
  out[27] = _hex[c & 0xF];
  out[28] = _hex[(d >>> 28) & 0xF];
  out[29] = _hex[(d >>> 24) & 0xF];
  out[30] = _hex[(d >>> 20) & 0xF];
  out[31] = _hex[(d >>> 16) & 0xF];
  out[32] = _hex[(d >>> 12) & 0xF];
  out[33] = _hex[(d >>> 8) & 0xF];
  out[34] = _hex[(d >>> 4) & 0xF];
  out[35] = _hex[d & 0xF];
  return String.fromCharCodes(out);
}
