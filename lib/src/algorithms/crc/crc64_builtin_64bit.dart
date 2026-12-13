// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

part 'crc64_tables_64bit.dart';

/// Feeds `chunk[start..end)` to the reflected register [state] (high, low),
/// with the built-in ISO polynomial if [iso] is set, else the ECMA one: one
/// 64-bit register on the VM.
@pragma('vm:prefer-inline')
void crc64UpdateBuiltin(
    Uint32List state, bool iso, List<int> chunk, int start, int end) {
  final crc =
      _updateBuiltin64((state[0] << 32) | state[1], iso, chunk, start, end);
  state[0] = crc >>> 32;
  state[1] = crc;
}

/// The CRC-64 of [input] with the built-in ISO polynomial if [iso] is set,
/// else the ECMA one, from the seed ([seedHigh], [seedLow]) and with the
/// output XOR ([xorOutHigh], [xorOutLow]): the value `number()` reads from
/// its digest.
@pragma('vm:prefer-inline')
int crc64CodeBuiltin(int seedHigh, int seedLow, int xorOutHigh, int xorOutLow,
        bool iso, List<int> input) =>
    _updateBuiltin64((seedHigh << 32) | seedLow, iso, input, 0, input.length) ^
    ((xorOutHigh << 32) | xorOutLow);

/// The reflected 64-bit register after [crc] takes in `chunk[start..end)`,
/// with the ISO polynomial if [iso] is set, else the ECMA one. Needs 64-bit
/// integers. Neither
/// polynomial keeps a table in memory: ISO needs none, and ECMA reads its
/// constant tables, or builds braid tables for one call on a long input,
/// whose typed list reads each entry in one load.
@pragma('vm:prefer-inline')
int _updateBuiltin64(int crc, bool iso, List<int> chunk, int start, int end) {
  if (iso) {
    if (chunk is Uint8List) return _isoBytes(crc, chunk, start, end);
    return _isoList(crc, chunk, start, end);
  }
  if (chunk is Uint8List) {
    if (end - start >= _buildInput) {
      return _braid4(crc, _ecmaBraid(), chunk, start, end);
    }
    if (end - start >= _braidInput) {
      return _braid4Const(crc, chunk, start, end);
    }
    return _ecmaBytes(crc, chunk, start, end);
  }
  return _ecmaList(crc, chunk, start, end);
}

// ---------------------------------------------------------------------------
// ISO: x^64 + x^4 + x^3 + x + 1, without a table
// ---------------------------------------------------------------------------

/// [s] times x^4 + x^3 + x + 1 in the reflected order, where a shift right
/// multiplies by x. It is x^64 modulo the ISO polynomial, so this reduces
/// whatever overflowed the register into [s]: when [s] has no bit below bit
/// 4, nothing overflows again.
@pragma('vm:prefer-inline')
int _isoQ(int s) => s ^ (s >>> 1) ^ (s >>> 3) ^ (s >>> 4);

/// The ISO register [v] advanced by 8 zero bytes, that is times x^64: [v]
/// times x^4 + x^3 + x + 1, with the 4 bits that overflow it (the shifts
/// left) reduced the same way. A few shifts replace 8 table lookups.
@pragma('vm:prefer-inline')
int _iso8(int v) => _isoQ(v ^ (v << 60) ^ (v << 61) ^ (v << 63));

/// The ISO register [crc] after it takes in `chunk[start..end)`: each word
/// one little-endian read through a [ByteData], which the VM compiles to a
/// single load; under 16 bytes, the one word is built from its bytes. The
/// last bytes go in steps of 4, 2 and 1: the register advanced by n bytes
/// is its bits past the n bytes, plus the n bytes reduced by [_isoQ].
@pragma('vm:prefer-inline')
int _isoBytes(int crc, Uint8List chunk, int start, int end) {
  if (end - start < 16) {
    if (start + 8 <= end) {
      crc = _iso8(crc ^
          ((chunk[start + 7] << 56) |
              (chunk[start + 6] << 48) |
              (chunk[start + 5] << 40) |
              (chunk[start + 4] << 32) |
              (chunk[start + 3] << 24) |
              (chunk[start + 2] << 16) |
              (chunk[start + 1] << 8) |
              chunk[start]));
      start += 8;
    }
  } else {
    final data = chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
    for (; start + 8 <= end; start += 8) {
      crc = _iso8(crc ^ data.getUint64(start, Endian.little));
    }
  }
  if (start + 4 <= end) {
    crc ^= (chunk[start + 3] << 24) |
        (chunk[start + 2] << 16) |
        (chunk[start + 1] << 8) |
        chunk[start];
    crc = (crc >>> 32) ^ _isoQ(crc << 32);
    start += 4;
  }
  if (start + 2 <= end) {
    crc ^= (chunk[start + 1] << 8) | chunk[start];
    crc = (crc >>> 16) ^ _isoQ(crc << 48);
    start += 2;
  }
  if (start < end) {
    crc ^= chunk[start];
    crc = (crc >>> 8) ^ _isoQ(crc << 56);
  }
  return crc;
}

/// [_isoBytes] for any list of bytes, which keep their low 8 bits.
@pragma('vm:prefer-inline')
int _isoList(int crc, List<int> chunk, int start, int end) {
  for (; start + 8 <= end; start += 8) {
    crc = _iso8(crc ^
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
    crc ^= chunk[start] & 0xFF;
    crc = (crc >>> 8) ^ _isoQ(crc << 56);
  }
  return crc;
}

// ---------------------------------------------------------------------------
// ECMA: 0x42F0E1EBA9EA3693, slicing-by-8 over constant tables
// ---------------------------------------------------------------------------

/// A [Uint8List] at least this long runs in four braids.
const int _braidInput = 64;

/// A [Uint8List] at least this long builds braid tables for the call: below
/// it, building them costs more than the constant tables cost to read.
const int _buildInput = 4096;

/// The 64-bit entry [i] of a table of (high, low) 32-bit word pairs.
@pragma('vm:prefer-inline')
int _entry(List<int> table, int i) =>
    (table[i << 1] << 32) | table[(i << 1) + 1];

/// The ECMA register [v] advanced by 8 zero bytes: one slicing-by-8 step
/// over the constant tables. Each byte is taken by a pair of shifts, which
/// compiles to fewer instructions on the VM than a shift and a mask. The
/// lookups are XORed as a tree, three deep instead of a chain of seven.
@pragma('vm:prefer-inline')
int _ecma8(int v) =>
    ((_entry(_reflected42F0E1EBA9EA3693x7, (v << 56) >>> 56) ^
            _entry(_reflected42F0E1EBA9EA3693x6, (v << 48) >>> 56)) ^
        (_entry(_reflected42F0E1EBA9EA3693x5, (v << 40) >>> 56) ^
            _entry(_reflected42F0E1EBA9EA3693x4, (v << 32) >>> 56))) ^
    ((_entry(_reflected42F0E1EBA9EA3693x3, (v << 24) >>> 56) ^
            _entry(_reflected42F0E1EBA9EA3693x2, (v << 16) >>> 56)) ^
        (_entry(_reflected42F0E1EBA9EA3693x1, (v << 8) >>> 56) ^
            _entry(_reflected42F0E1EBA9EA3693, v >>> 56)));

/// The ECMA register [crc] after it takes in the byte [x].
@pragma('vm:prefer-inline')
int _ecma1(int crc, int x) =>
    _entry(_reflected42F0E1EBA9EA3693, ((crc ^ x) << 56) >>> 56) ^ (crc >>> 8);

/// The ECMA register [crc] after it takes in `chunk[start..end)`, fewer than
/// 8 bytes: in steps of 4, 2 and 1 bytes, each byte of a step looked up in
/// the table of its distance from the end of the step.
@pragma('vm:prefer-inline')
int _ecmaTail(int crc, Uint8List chunk, int start, int end) {
  if (start + 4 <= end) {
    crc ^= (chunk[start + 3] << 24) |
        (chunk[start + 2] << 16) |
        (chunk[start + 1] << 8) |
        chunk[start];
    crc = ((crc >>> 32) ^
            _entry(_reflected42F0E1EBA9EA3693x3, (crc << 56) >>> 56)) ^
        ((_entry(_reflected42F0E1EBA9EA3693x2, (crc << 48) >>> 56) ^
                _entry(_reflected42F0E1EBA9EA3693x1, (crc << 40) >>> 56)) ^
            _entry(_reflected42F0E1EBA9EA3693, (crc << 32) >>> 56));
    start += 4;
  }
  if (start + 2 <= end) {
    crc ^= (chunk[start + 1] << 8) | chunk[start];
    crc = (crc >>> 16) ^
        _entry(_reflected42F0E1EBA9EA3693x1, (crc << 56) >>> 56) ^
        _entry(_reflected42F0E1EBA9EA3693, (crc << 48) >>> 56);
    start += 2;
  }
  if (start < end) {
    crc = _ecma1(crc, chunk[start]);
  }
  return crc;
}

/// The ECMA register [crc] after it takes in a [Uint8List] shorter than
/// [_braidInput]: under 16 bytes, its one word is built from its bytes;
/// else each word is one little-endian read through a [ByteData].
@pragma('vm:prefer-inline')
int _ecmaBytes(int crc, Uint8List chunk, int start, int end) {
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
      crc = _ecma8(crc);
      start += 8;
    }
  } else {
    final data = chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
    for (; start + 8 <= end; start += 8) {
      crc = _ecma8(crc ^ data.getUint64(start, Endian.little));
    }
  }
  return _ecmaTail(crc, chunk, start, end);
}

/// The ECMA register [crc] after it takes in `chunk[start..end)`, any list of
/// bytes, which keep their low 8 bits.
@pragma('vm:prefer-inline')
int _ecmaList(int crc, List<int> chunk, int start, int end) {
  for (; start + 8 <= end; start += 8) {
    crc = _ecma8(crc ^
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
    crc = _ecma1(crc, chunk[start]);
  }
  return crc;
}

// ---------------------------------------------------------------------------
// ECMA braids: four registers at once, for a long input
// ---------------------------------------------------------------------------

/// The ECMA braid tables, built for one call: table k at `k << 8` holds
/// byte k of a word advanced by 32 bytes, four words. A table is linear in
/// its index, so each one follows from its entries at the 8 powers of two,
/// below: twice as fast as computing it from the slicing tables.
/// Generated; do not edit the words.
Int64List _ecmaBraid() {
  final b = Int64List(2048);
  _span(
      b,
      0x000,
      0x60095B008A9EFA44,
      0xC012B601153DF488,
      0x12FDC3298575F795,
      0x25FB86530AEBEF2A,
      0x4BF70CA615D7DE54,
      0x97EE194C2BAFBCA8,
      0xBD049DB3F85167D5,
      0xE8D1944C5FACD12F);
  _span(
      b,
      0x100,
      0x437B87B31057BCDB,
      0x86F70F6620AF79B6,
      0x9F36B1E7EE50EDE9,
      0xACB5CCE473AFC557,
      0xCBB336E34851942B,
      0x05BEC2ED3FAD36D3,
      0x0B7D85DA7F5A6DA6,
      0x16FB0BB4FEB4DB4C);
  _span(
      b,
      0x200,
      0x2DF61769FD69B698,
      0x5BEC2ED3FAD36D30,
      0xB7D85DA7F5A6DA60,
      0xFD6814644443AA45,
      0x680887E327894A0F,
      0xD0110FC64F12941E,
      0x32FAB0A7312B36B9,
      0x65F5614E62566D72);
  _span(
      b,
      0x300,
      0xCBEAC29CC4ACDAE4,
      0x050D2A122657AB4D,
      0x0A1A54244CAF569A,
      0x1434A848995EAD34,
      0x2869509132BD5A68,
      0x50D2A122657AB4D0,
      0xA1A54244CAF569A0,
      0xD1922BA23AE4CDC5);
  _span(
      b,
      0x400,
      0x31FCF86FDAC7850F,
      0x63F9F0DFB58F0A1E,
      0xC7F3E1BF6B1E143C,
      0x1D3F6C55793236FD,
      0x3A7ED8AAF2646DFA,
      0x74FDB155E4C8DBF4,
      0xE9FB62ABC991B7E8,
      0x412E6A7C3C2D7155);
  _span(
      b,
      0x500,
      0x825CD4F8785AE2AA,
      0x966106DB5FBBDBD1,
      0xBE1AA29D1079A927,
      0xEEEDEA118FFD4CCB,
      0x4F037B08B0F48713,
      0x9E06F61161E90E26,
      0xAED543096CDC02C9,
      0xCF72293976B61B17);
  _span(
      b,
      0x600,
      0x0C3CFD59426228AB,
      0x1879FAB284C45156,
      0x30F3F5650988A2AC,
      0x61E7EACA13114558,
      0xC3CFD59426228AB0,
      0x15470403E34B0BE5,
      0x2A8E0807C69617CA,
      0x551C100F8D2C2F94);
  _span(
      b,
      0x700,
      0xAA38201F1A585F28,
      0xC6A8EF159BBEA0D5,
      0x1F89710098735F2F,
      0x3F12E20130E6BE5E,
      0x7E25C40261CD7CBC,
      0xFC4B8804C39AF978,
      0x6A4FBF22283BEC75,
      0xD49F7E445077D8EA);
  return b;
}

/// Fills the table at [k] of [b] from its entries [b0]..[b7] at the powers
/// of two: each entry is the XOR of the entries of its bits, so each power
/// of two doubles the filled part.
@pragma('vm:prefer-inline')
void _span(Int64List b, int k, int b0, int b1, int b2, int b3, int b4, int b5,
    int b6, int b7) {
  b[k + 1] = b0;
  _double(b, k, 2, b1);
  _double(b, k, 4, b2);
  _double(b, k, 8, b3);
  _double(b, k, 16, b4);
  _double(b, k, 32, b5);
  _double(b, k, 64, b6);
  _double(b, k, 128, b7);
}

/// Sets the [n] entries of [b] from `k + n` to the [n] entries from [k]
/// XORed with [x], the entry at `k + n`.
@pragma('vm:prefer-inline')
void _double(Int64List b, int k, int n, int x) {
  for (int i = k; i < k + n; i++) {
    b[i + n] = b[i] ^ x;
  }
}

/// The register [v] advanced by 32 zero bytes, over the braid tables [b],
/// as a tree like [_ecma8].
@pragma('vm:prefer-inline')
int _braid8(Int64List b, int v) =>
    ((b[0x700 + (v >>> 56)] ^ b[0x600 + ((v << 8) >>> 56)]) ^
        (b[0x500 + ((v << 16) >>> 56)] ^ b[0x400 + ((v << 24) >>> 56)])) ^
    ((b[0x300 + ((v << 32) >>> 56)] ^ b[0x200 + ((v << 40) >>> 56)]) ^
        (b[0x100 + ((v << 48) >>> 56)] ^ b[(v << 56) >>> 56]));

/// The ECMA register [v] advanced by 32 zero bytes, over the constant braid
/// tables, as a tree like [_ecma8].
@pragma('vm:prefer-inline')
int _braid8Const(int v) =>
    ((_entry(_reflected42F0E1EBA9EA3693b, 0x700 + (v >>> 56)) ^
            _entry(_reflected42F0E1EBA9EA3693b, 0x600 + ((v << 8) >>> 56))) ^
        (_entry(_reflected42F0E1EBA9EA3693b, 0x500 + ((v << 16) >>> 56)) ^
            _entry(_reflected42F0E1EBA9EA3693b, 0x400 + ((v << 24) >>> 56)))) ^
    ((_entry(_reflected42F0E1EBA9EA3693b, 0x300 + ((v << 32) >>> 56)) ^
            _entry(_reflected42F0E1EBA9EA3693b, 0x200 + ((v << 40) >>> 56))) ^
        (_entry(_reflected42F0E1EBA9EA3693b, 0x100 + ((v << 48) >>> 56)) ^
            _entry(_reflected42F0E1EBA9EA3693b, (v << 56) >>> 56)));

/// The ECMA register [crc] after it takes in a long [Uint8List] (at least
/// [_buildInput] bytes): its words, each one little-endian read through a
/// [ByteData], run in four braids over the braid tables [b], built for this
/// call. Each braid takes every fourth word into its own register, so the
/// four chains of table lookups overlap; [_unbraid] folds them back into one
/// register.
int _braid4(int crc, Int64List b, Uint8List chunk, int start, int end) {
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
  return _unbraid(c0, c1, c2, c3, data, chunk, start, end);
}

/// [_braid4] over the constant braid tables, for a [Uint8List] of at least
/// [_braidInput] bytes and under [_buildInput].
int _braid4Const(int crc, Uint8List chunk, int start, int end) {
  final data = chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
  // every block of 32 bytes but the last, one word per braid
  final stop = start + (((end - start) >>> 5) << 5) - 32;
  int c0 = crc, c1 = 0, c2 = 0, c3 = 0;
  for (; start < stop; start += 32) {
    c0 = _braid8Const(c0 ^ data.getUint64(start, Endian.little));
    c1 = _braid8Const(c1 ^ data.getUint64(start + 8, Endian.little));
    c2 = _braid8Const(c2 ^ data.getUint64(start + 16, Endian.little));
    c3 = _braid8Const(c3 ^ data.getUint64(start + 24, Endian.little));
  }
  return _unbraid(c0, c1, c2, c3, data, chunk, start, end);
}

/// The ECMA register after the braids [c0]..[c3] take in the last block of
/// 32 bytes from [start], each advanced to the end of the block in turn, and
/// the rest of `chunk[start..end)` after it.
@pragma('vm:prefer-inline')
int _unbraid(int c0, int c1, int c2, int c3, ByteData data, Uint8List chunk,
    int start, int end) {
  int crc = _ecma8(c0 ^ data.getUint64(start, Endian.little));
  crc = _ecma8(crc ^ c1 ^ data.getUint64(start + 8, Endian.little));
  crc = _ecma8(crc ^ c2 ^ data.getUint64(start + 16, Endian.little));
  crc = _ecma8(crc ^ c3 ^ data.getUint64(start + 24, Endian.little));
  for (start += 32; start + 8 <= end; start += 8) {
    crc = _ecma8(crc ^ data.getUint64(start, Endian.little));
  }
  return _ecmaTail(crc, chunk, start, end);
}
