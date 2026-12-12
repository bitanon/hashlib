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

/// A [Uint8List] at least this long runs in four braids.
const int _braidInput = 64;

/// The tables of the built-in polynomials, each built once, on first use.
abstract final class _Tables64 {
  /// The slicing-by-8 tables of [reflected000000000000001B].
  static final iso = _tables64(
      reflected000000000000001B,
      reflected000000000000001Bx1,
      reflected000000000000001Bx2,
      reflected000000000000001Bx3);

  /// The slicing-by-8 tables of [reflected42F0E1EBA9EA3693].
  static final ecma = _tables64(
      reflected42F0E1EBA9EA3693,
      reflected42F0E1EBA9EA3693x1,
      reflected42F0E1EBA9EA3693x2,
      reflected42F0E1EBA9EA3693x3);

  /// The braid tables of [iso].
  static final isoBraid = _braid64(iso);

  /// The braid tables of [ecma].
  static final ecmaBraid = _braid64(ecma);
}

/// The reflected 64-bit register after [crc] takes in `chunk[start..end)`,
/// by slicing-by-8 over the tables of [builtin]. Needs 64-bit integers.
@pragma('vm:prefer-inline')
int _updateBuiltin64(
    int crc, List<int> builtin, List<int> chunk, int start, int end) {
  final iso = identical(builtin, reflected000000000000001B);
  final t = iso ? _Tables64.iso : _Tables64.ecma;
  if (chunk is Uint8List) {
    if (end - start >= _braidInput) {
      final b = iso ? _Tables64.isoBraid : _Tables64.ecmaBraid;
      return _braid4(crc, t, b, chunk, start, end);
    }
    return _sliceBy8Bytes(crc, t, chunk, start, end);
  }
  return _sliceBy8(crc, t, chunk, start, end);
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

/// The braid tables of the slicing-by-8 tables [t]: table k at `k << 8`
/// holds byte k of a word advanced by 32 bytes, four words. Byte k of a word
/// is advanced by 8 bytes in slicing table `7 - k`; the 24 bytes more are
/// three slicing steps. The rest follow by linearity from the single bits.
Int64List _braid64(Int64List t) {
  final b = Int64List(2048);
  int i, k, l;
  for (k = 0; k < 2048; k += 256) {
    for (i = 1; i < 256; i++) {
      l = i & -i; // the lowest set bit
      b[k + i] = l == i
          ? _slice8(t, _slice8(t, _slice8(t, t[0x700 - k + i])))
          : b[k + l] ^ b[k + i - l];
    }
  }
  return b;
}

/// The register [v] advanced by 8 zero bytes: one slicing-by-8 step over the
/// tables [t]. Each byte is taken by a pair of shifts, which compiles to
/// fewer instructions on the VM than a shift and a mask. The lookups are
/// XORed as a tree, three deep instead of a chain of seven, and the one at
/// 0x700 goes first: its bounds check covers the others.
@pragma('vm:prefer-inline')
int _slice8(Int64List t, int v) =>
    ((t[0x700 + ((v << 56) >>> 56)] ^ t[0x600 + ((v << 48) >>> 56)]) ^
        (t[0x500 + ((v << 40) >>> 56)] ^ t[0x400 + ((v << 32) >>> 56)])) ^
    ((t[0x300 + ((v << 24) >>> 56)] ^ t[0x200 + ((v << 16) >>> 56)]) ^
        (t[0x100 + ((v << 8) >>> 56)] ^ t[v >>> 56]));

/// The register [v] advanced by 32 zero bytes, over the braid tables [b],
/// as a tree like [_slice8].
@pragma('vm:prefer-inline')
int _braid8(Int64List b, int v) =>
    ((b[0x700 + (v >>> 56)] ^ b[0x600 + ((v << 8) >>> 56)]) ^
        (b[0x500 + ((v << 16) >>> 56)] ^ b[0x400 + ((v << 24) >>> 56)])) ^
    ((b[0x300 + ((v << 32) >>> 56)] ^ b[0x200 + ((v << 40) >>> 56)]) ^
        (b[0x100 + ((v << 48) >>> 56)] ^ b[(v << 56) >>> 56]));

/// The register [crc] after it takes in the byte [x].
@pragma('vm:prefer-inline')
int _byte(Int64List t, int crc, int x) =>
    t[((crc ^ x) << 56) >>> 56] ^ (crc >>> 8);

/// The register [crc] after it takes in `chunk[start..end)`, fewer than 8
/// bytes: in steps of 4, 2 and 1 bytes, each byte of a step looked up in
/// the table of its distance from the end of the step.
@pragma('vm:prefer-inline')
int _tail(int crc, Int64List t, Uint8List chunk, int start, int end) {
  if (start + 4 <= end) {
    crc ^= (chunk[start + 3] << 24) |
        (chunk[start + 2] << 16) |
        (chunk[start + 1] << 8) |
        chunk[start];
    crc = ((crc >>> 32) ^ t[0x300 + ((crc << 56) >>> 56)]) ^
        ((t[0x200 + ((crc << 48) >>> 56)] ^ t[0x100 + ((crc << 40) >>> 56)]) ^
            t[(crc << 32) >>> 56]);
    start += 4;
  }
  if (start + 2 <= end) {
    crc ^= (chunk[start + 1] << 8) | chunk[start];
    crc =
        (crc >>> 16) ^ t[0x100 + ((crc << 56) >>> 56)] ^ t[(crc << 48) >>> 56];
    start += 2;
  }
  if (start < end) {
    crc = _byte(t, crc, chunk[start]);
  }
  return crc;
}

/// [_sliceBy8] for a short [Uint8List]: under 16 bytes, its one word is built
/// from its bytes; else each word is one little-endian read through a
/// [ByteData], which the VM compiles to a single load.
@pragma('vm:prefer-inline')
int _sliceBy8Bytes(int crc, Int64List t, Uint8List chunk, int start, int end) {
  if (end - start < 16) {
    if (start + 8 <= end) {
      crc ^= (chunk[start + 7] << 56) |
          (chunk[start + 6] << 48) |
          (chunk[start + 5] << 40) |
          (chunk[start + 4] << 32) |
          (chunk[start + 3] << 24) |
          (chunk[start + 2] << 16) |
          (chunk[start + 1] << 8) |
          chunk[start];
      crc = _slice8(t, crc);
      start += 8;
    }
  } else {
    final data = chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
    for (; start + 8 <= end; start += 8) {
      crc = _slice8(t, crc ^ data.getUint64(start, Endian.little));
    }
  }
  return _tail(crc, t, chunk, start, end);
}

/// [_sliceBy8] for a long [Uint8List] (at least [_braidInput] bytes): its
/// words, each one little-endian read through a [ByteData], run in four
/// braids. Each braid takes every fourth word into its own register, so the
/// four chains of table lookups overlap; the last four words fold the braids
/// back into one register.
int _braid4(
    int crc, Int64List t, Int64List b, Uint8List chunk, int start, int end) {
  final data = chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
  // every block of 32 bytes but the last, one word per braid
  final stop = start + (((end - start) >>> 5) << 5) - 32;
  int c0 = crc, c1 = 0, c2 = 0, c3 = 0;
  for (; start < stop; start += 32) {
    c0 = _braid8(b, c0 ^ data.getUint64(start, Endian.little));
    c1 = _braid8(b, c1 ^ data.getUint64(start + 8, Endian.little));
    c2 = _braid8(b, c2 ^ data.getUint64(start + 16, Endian.little));
    c3 = _braid8(b, c3 ^ data.getUint64(start + 24, Endian.little));
  }
  // the last block: each braid advanced to the end of the block in turn
  crc = _slice8(t, c0 ^ data.getUint64(start, Endian.little));
  crc = _slice8(t, crc ^ c1 ^ data.getUint64(start + 8, Endian.little));
  crc = _slice8(t, crc ^ c2 ^ data.getUint64(start + 16, Endian.little));
  crc = _slice8(t, crc ^ c3 ^ data.getUint64(start + 24, Endian.little));
  for (start += 32; start + 8 <= end; start += 8) {
    crc = _slice8(t, crc ^ data.getUint64(start, Endian.little));
  }
  return _tail(crc, t, chunk, start, end);
}

/// The reflected 64-bit register after [crc] takes in `chunk[start..end)`,
/// by slicing-by-8 over the tables [t] from [_tables64].
@pragma('vm:prefer-inline')
int _sliceBy8(int crc, Int64List t, List<int> chunk, int start, int end) {
  for (; start + 8 <= end; start += 8) {
    crc = _slice8(
        t,
        crc ^
            ((chunk[start] & 0xFF) |
                ((chunk[start + 1] & 0xFF) << 8) |
                ((chunk[start + 2] & 0xFF) << 16) |
                ((chunk[start + 3] & 0xFF) << 24) |
                ((chunk[start + 4] & 0xFF) << 32) |
                ((chunk[start + 5] & 0xFF) << 40) |
                ((chunk[start + 6] & 0xFF) << 48) |
                ((chunk[start + 7] & 0xFF) << 56)));
  }
  for (; start < end; start++) {
    crc = _byte(t, crc, chunk[start]);
  }
  return crc;
}
