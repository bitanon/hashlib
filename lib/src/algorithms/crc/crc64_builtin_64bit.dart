// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'crc64_tables.dart';

/// Feeds `chunk[start..end)` to the reflected register [state] (high, low),
/// with the built-in table [builtin]: one 64-bit register on the VM.
@pragma('vm:prefer-inline')
void crc64UpdateBuiltin(
    Uint32List state, List<int> builtin, List<int> chunk, int start, int end) {
  final crc =
      _updateBuiltin64((state[0] << 32) | state[1], builtin, chunk, start, end);
  state[0] = crc >>> 32;
  state[1] = crc;
}

/// The CRC-64 of [input] with the built-in table [builtin], from the seed
/// ([seedHigh], [seedLow]) and with the output XOR ([xorOutHigh],
/// [xorOutLow]): the value `number()` reads from its digest.
@pragma('vm:prefer-inline')
int crc64CodeBuiltin(int seedHigh, int seedLow, int xorOutHigh, int xorOutLow,
        List<int> builtin, List<int> input) =>
    _updateBuiltin64(
        (seedHigh << 32) | seedLow, builtin, input, 0, input.length) ^
    ((xorOutHigh << 32) | xorOutLow);

/// The 64-bit entry [i] of a table of (high, low) 32-bit word pairs.
@pragma('vm:prefer-inline')
int _entry(List<int> table, int i) =>
    (table[i << 1] << 32) | table[(i << 1) + 1];

/// Inputs at least this long are hashed through tables built for the call.
const int _longInput = 4096;

/// The reflected 64-bit register after [crc] takes in `chunk[start..end)`,
/// with the [builtin] table and its x1..x3 tables. Needs 64-bit integers.
@pragma('vm:prefer-inline')
int _updateBuiltin64(
    int crc, List<int> builtin, List<int> chunk, int start, int end) {
  final List<int> t1, t2, t3;
  if (identical(builtin, reflected000000000000001B)) {
    t1 = reflected000000000000001Bx1;
    t2 = reflected000000000000001Bx2;
    t3 = reflected000000000000001Bx3;
  } else {
    t1 = reflected42F0E1EBA9EA3693x1;
    t2 = reflected42F0E1EBA9EA3693x2;
    t3 = reflected42F0E1EBA9EA3693x3;
  }
  if (end - start >= _longInput) {
    final t = _tables64(builtin, t1, t2, t3);
    if (chunk is Uint8List) return _sliceBy8Words(crc, t, chunk, start, end);
    return _sliceBy8(crc, t, chunk, start, end);
  }
  // Slicing-by-4: one lookup per byte of a 4-byte word, all independent
  for (; start + 4 <= end; start += 4) {
    crc ^= (chunk[start] & 0xFF) |
        ((chunk[start + 1] & 0xFF) << 8) |
        ((chunk[start + 2] & 0xFF) << 16) |
        ((chunk[start + 3] & 0xFF) << 24);
    crc = (crc >>> 32) ^
        _entry(t3, crc & 0xFF) ^
        _entry(t2, (crc >>> 8) & 0xFF) ^
        _entry(t1, (crc >>> 16) & 0xFF) ^
        _entry(builtin, (crc >>> 24) & 0xFF);
  }
  for (; start < end; start++) {
    crc = _entry(builtin, (crc ^ chunk[start]) & 0xFF) ^ (crc >>> 8);
  }
  return crc;
}

/// The eight slicing-by-8 tables as one [Int64List], table k at `k << 8`:
/// x0..x3 from the (high, low) word pairs, x4..x7 each the one before
/// advanced by a zero byte. A typed list reads each entry in one load.
Int64List _tables64(
    List<int> builtin, List<int> t1, List<int> t2, List<int> t3) {
  final t = Int64List(2048);
  int i, k, p;
  for (i = 0; i < 256; i++) {
    t[i] = _entry(builtin, i);
    t[256 + i] = _entry(t1, i);
    t[512 + i] = _entry(t2, i);
    t[768 + i] = _entry(t3, i);
  }
  for (k = 1024; k < 2048; k += 256) {
    for (i = 0; i < 256; i++) {
      p = t[k - 256 + i];
      t[k + i] = (p >>> 8) ^ t[p & 0xFF];
    }
  }
  return t;
}

/// [_sliceBy8] for a [Uint8List]: once the input is 8-byte aligned, it is
/// read as little-endian words through a view of its buffer from byte 0.
int _sliceBy8Words(int crc, Int64List t, Uint8List chunk, int start, int end) {
  final o = chunk.offsetInBytes;
  for (; start < end && ((o + start) & 7) != 0; start++) {
    crc = t[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  final data = Uint64List.view(chunk.buffer, 0, (o + end) >>> 3);
  for (int j = (o + start) >>> 3; start + 8 <= end; start += 8, j++) {
    crc ^= data[j];
    crc = t[0x700 | (crc & 0xFF)] ^
        t[0x600 | ((crc >>> 8) & 0xFF)] ^
        t[0x500 | ((crc >>> 16) & 0xFF)] ^
        t[0x400 | ((crc >>> 24) & 0xFF)] ^
        t[0x300 | ((crc >>> 32) & 0xFF)] ^
        t[0x200 | ((crc >>> 40) & 0xFF)] ^
        t[0x100 | ((crc >>> 48) & 0xFF)] ^
        t[crc >>> 56];
  }
  for (; start < end; start++) {
    crc = t[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  return crc;
}

/// The reflected 64-bit register after [crc] takes in `chunk[start..end)`,
/// by slicing-by-8 over the tables [t] from [_tables64].
@pragma('vm:prefer-inline')
int _sliceBy8(int crc, Int64List t, List<int> chunk, int start, int end) {
  for (; start + 8 <= end; start += 8) {
    crc ^= (chunk[start] & 0xFF) |
        ((chunk[start + 1] & 0xFF) << 8) |
        ((chunk[start + 2] & 0xFF) << 16) |
        ((chunk[start + 3] & 0xFF) << 24) |
        ((chunk[start + 4] & 0xFF) << 32) |
        ((chunk[start + 5] & 0xFF) << 40) |
        ((chunk[start + 6] & 0xFF) << 48) |
        ((chunk[start + 7] & 0xFF) << 56);
    crc = t[0x700 | (crc & 0xFF)] ^
        t[0x600 | ((crc >>> 8) & 0xFF)] ^
        t[0x500 | ((crc >>> 16) & 0xFF)] ^
        t[0x400 | ((crc >>> 24) & 0xFF)] ^
        t[0x300 | ((crc >>> 32) & 0xFF)] ^
        t[0x200 | ((crc >>> 40) & 0xFF)] ^
        t[0x100 | ((crc >>> 48) & 0xFF)] ^
        t[crc >>> 56];
  }
  for (; start < end; start++) {
    crc = t[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  return crc;
}
