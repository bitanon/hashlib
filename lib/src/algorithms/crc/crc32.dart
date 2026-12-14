// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/hash_base.dart';

const int _mask32 = 0xFFFFFFFF;

/// Predefined polynomials for CRC-32.
///
/// The predefined polynomials comes from various sources:
/// - https://crccalc.com/
/// - https://pkg.go.dev/hash/crc32
/// - https://crcmod.sourceforge.net/crcmod.predefined.html
/// - https://en.wikipedia.org/wiki/Cyclic_redundancy_check
///
/// {@category Checksums and fast hashes}
final class CRC32Params {
  /// IEEE is by far and away the most common CRC-32 polynomial.
  /// Used by ethernet (IEEE 802.3), v.42, fddi, gzip, zip, png, etc.
  ///
  /// Polynomial `0x04C11DB7` (reflected). Check value: `0xCBF43926`.
  static const ieee =
      CRC32Params._('IEEE', 0x04C11DB7, 0xFFFFFFFF, true, 0xFFFFFFFF);

  /// Castagnoli's polynomial, used in iSCSI.
  /// Has better error detection characteristics than IEEE.
  /// https://dx.doi.org/10.1109/26.231911
  ///
  /// Polynomial `0x1EDC6F41` (reflected). Check value: `0xE3069283`.
  static const castagnoli =
      CRC32Params._('Castagnoli', 0x1EDC6F41, 0xFFFFFFFF, true, 0xFFFFFFFF);

  /// Koopman's polynomial.
  /// Also has better error detection characteristics than IEEE.
  /// https://dx.doi.org/10.1109/DSN.2002.1028931
  ///
  /// Polynomial `0x741B8CD7` (reflected). Check value: `0xD2C22F51`.
  static const koopman =
      CRC32Params._('Koopman', 0x741B8CD7, 0xFFFFFFFF, true, 0x00000000);

  // 0x04C11DB7 group

  /// `CRC-32/BZIP2` with polynomial `0x04C11DB7`. Check value: `0xFC891918`.
  static const bzip2 =
      CRC32Params._('BZIP2', 0x04C11DB7, 0xFFFFFFFF, false, 0xFFFFFFFF);

  /// `CRC-32/CKSUM` (POSIX) with polynomial `0x04C11DB7`. Check value: `0x765E7680`.
  static const cksum =
      CRC32Params._('CKSUM', 0x04C11DB7, 0x00000000, false, 0xFFFFFFFF);

  /// `CRC-32/JAMCRC` with polynomial `0x04C11DB7` (reflected). Check value: `0x340BC6D9`.
  static const jamcrc =
      CRC32Params._('JAMCRC', 0x04C11DB7, 0xFFFFFFFF, true, 0x00000000);

  /// `CRC-32/MPEG-2` with polynomial `0x04C11DB7`. Check value: `0x0376E6E7`.
  static const mpeg2 =
      CRC32Params._('MPEG-2', 0x04C11DB7, 0xFFFFFFFF, false, 0x00000000);

  // Others

  /// `CRC-32/AIXM` with polynomial `0x814141AB`. Check value: `0x3010BF7F`.
  static const aixm =
      CRC32Params._('AIXM', 0x814141AB, 0x00000000, false, 0x00000000);

  /// `CRC-32/AUTOSAR` with polynomial `0xF4ACFB13` (reflected). Check value: `0x1697D06A`.
  static const autosar =
      CRC32Params._('AUTOSAR', 0xF4ACFB13, 0xFFFFFFFF, true, 0xFFFFFFFF);

  /// `CRC-32/BASE91-D` with polynomial `0xA833982B` (reflected). Check value: `0x87315576`.
  static const base91D =
      CRC32Params._('BASE91-D', 0xA833982B, 0xFFFFFFFF, true, 0xFFFFFFFF);

  /// `CRC-32/CD-ROM-EDC` with polynomial `0x8001801B` (reflected). Check value: `0x6EC2EDC4`.
  static const cdRomEdc =
      CRC32Params._('CD-ROM-EDC', 0x8001801B, 0x00000000, true, 0x00000000);

  /// `CRC-32/XFER` with polynomial `0x000000AF`. Check value: `0xBD0BE338`.
  static const xfer =
      CRC32Params._('XFER', 0x000000AF, 0x00000000, false, 0x00000000);

  // aliases

  /// Alias for [ieee] (also known as `CRC-32/ISO`).
  static const iso = ieee;

  /// Alias for [ieee] (also known as `CRC-32/ISO-HDLC`).
  static const isoHdlc = ieee;

  /// Alias for [ieee] (also known as `CRC-32/ADCCP`).
  static const adccp = ieee;

  /// Alias for [ieee] (also known as `CRC-32/V-42`).
  static const v42 = ieee;

  /// Alias for [ieee] (also known as `CRC-32/XZ`).
  static const xz = ieee;

  /// Alias for [ieee] (also known as `CRC-32/PKZIP`).
  static const pkzip = ieee;

  /// Alias for [castagnoli] (also known as `CRC-32/ISCSI`).
  static const iscsi = castagnoli;

  /// Alias for [castagnoli] (also known as `CRC-32/INTERLAKEN`).
  static const interlaken = castagnoli;

  /// Alias for [castagnoli] (also known as `CRC-32/NVME`).
  static const nvme = castagnoli;

  /// Alias for [castagnoli] (also known as `CRC-32/BASE91-C`).
  static const base91C = castagnoli;

  /// Alias for [koopman] (also known as `CRC-32/MEF`).
  static const mef = koopman;

  /// Alias for [bzip2] (also known as `CRC-32/AAL5`).
  static const aal5 = bzip2;

  /// Alias for [bzip2] (also known as `CRC-32/DECT-B`).
  static const dectB = bzip2;

  /// Alias for [cksum] (also known as `CRC-32/POSIX`).
  static const posix = cksum;

  //--------------------------------------------------------------------------
  // Implementation
  //--------------------------------------------------------------------------

  /// Polynomial name
  final String name;

  /// Polynomial value
  final int poly;

  /// Initial CRC
  final int seed;

  /// Output XOR value
  final int xorOut;

  /// To use the reverse of the polynomial
  final bool reversed;

  const CRC32Params._(
    this.name,
    this.poly,
    this.seed,
    this.reversed, [
    this.xorOut = 0,
  ]);

  /// Create a custom polynomial for CRC-32
  ///
  /// Parameters:
  /// - [seed]: initial counter to start from
  /// - [xorOut]: the value to xor with the final output
  /// - [reversed]: to use reversed or reflected polynomial and input
  CRC32Params(
    this.poly, {
    this.seed = 0,
    this.xorOut = 0,
    this.reversed = false,
  }) : name = poly.toRadixString(16);
}

/// A CRC-32 code generator with a polynomial.
///
/// {@category Checksums and fast hashes}
abstract final class CRC32Hash extends HashDigestSink {
  /// The initial value of the CRC register.
  final int seed;

  /// The value to XOR with the CRC register before output.
  final int xorOut;

  /// The generator polynomial.
  final int polynomial;

  /// The precomputed 256-entry lookup table for byte-wise processing.
  late final table = _builtin == null
      ? Uint32List(256)
      : (Uint32List(256)..setRange(0, 256, _builtin!));

  /// A built-in table for a common polynomial, `null` for the others.
  List<int>? _builtin;

  int _crc;

  /// Creates a sink for generating CRC-32 Hash
  CRC32Hash(CRC32Params params)
      : seed = params.seed,
        xorOut = params.xorOut,
        polynomial = params.poly,
        _crc = params.seed {
    _builtin = _builtinTable(params);
    if (_builtin == null) $generate();
  }

  @override
  final int hashLength = 4;

  @override
  void reset() {
    _crc = seed;
    super.reset();
  }

  @override
  void dispose() {
    _crc = 0;
    super.dispose();
  }

  /// Generates the lookup table for CRC-32
  void $generate();

  /// The built-in table for [params], if there is one.
  List<int>? _builtinTable(CRC32Params params) => null;

  @override
  Uint8List $finalize() {
    _crc ^= xorOut;
    final out = Uint8List(4);
    out[0] = _crc >>> 24;
    out[1] = _crc >>> 16;
    out[2] = _crc >>> 8;
    out[3] = _crc;
    return out;
  }
}

/// A CRC-32 code generator with a polynomial.
final class CRC32NormalHash extends CRC32Hash {
  /// Creates a sink for generating CRC-32 Hash
  CRC32NormalHash(super.params);

  @override
  void $generate() => _fillNormal(table, polynomial);

  @override
  void $process(List<int> chunk, int start, int end) {
    _crc = _updateNormal(_crc, table, chunk, start, end);
  }
}

/// A CRC-32 code generator with a reversed or reflected polynomial.
final class CRC32ReverseHash extends CRC32Hash {
  /// Creates a sink for generating CRC-32 Hash
  CRC32ReverseHash(super.params);

  @override
  List<int>? _builtinTable(CRC32Params params) =>
      _hasBuiltinReflected(params) ? _Crc32.tables : null;

  @override
  void $generate() => _fillReflected(table, polynomial);

  @override
  void $process(List<int> chunk, int start, int end) {
    if (_builtin != null) {
      // [_updateReflected04C11DB7] reads [chunk] without bounds checks
      RangeError.checkValidRange(start, end, chunk.length);
      _crc = _updateReflected04C11DB7(_crc, chunk, start, end);
    } else {
      _crc = _updateReflected(_crc, table, chunk, start, end);
    }
  }
}

/// Gets the CRC-32 of [input] with [params], the value `number()` reads from
/// its digest, without creating a sink or a digest.
///
/// Parameters:
/// - [params] is the CRC-32 variant
/// - [input] is the message
int crc32Code(CRC32Params params, List<int> input) {
  int crc;
  if (!params.reversed) {
    final table = Uint32List(256);
    _fillNormal(table, params.poly);
    crc = _updateNormal(params.seed, table, input, 0, input.length);
  } else if (_hasBuiltinReflected(params)) {
    crc = _updateReflected04C11DB7(params.seed, input, 0, input.length);
  } else {
    final table = Uint32List(256);
    _fillReflected(table, params.poly);
    crc = _updateReflected(params.seed, table, input, 0, input.length);
  }
  return (crc ^ params.xorOut) & _mask32;
}

/// Whether the reflected [params] has the built-in table: the only one, as
/// [_updateReflected04C11DB7] slices with its x1..x3 tables.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
bool _hasBuiltinReflected(CRC32Params params) => params.poly == 0x04C11DB7;

/// Fills [table] for the normal polynomial [poly].
void _fillNormal(Uint32List table, int poly) {
  int i, j, r, p;
  p = poly & _mask32;
  for (i = 0; i < 256; ++i) {
    r = i << 24;
    for (j = 0; j < 8; ++j) {
      r = (((r >>> 31) & 1) * p) ^ (r << 1);
    }
    table[i] = r;
  }
}

/// Fills [table] for the reflection of the polynomial [poly].
void _fillReflected(Uint32List table, int poly) {
  int i, j, r, p;

  // reverse polynomial
  p = 0;
  for (i = 0; i < 32; ++i) {
    p ^= ((poly >>> i) & 1) << (31 - i);
  }

  // generate table
  for (i = 0; i < 256; ++i) {
    r = i;
    for (j = 0; j < 8; ++j) {
      r = ((r & 1) * p) ^ (r >>> 1);
    }
    table[i] = r;
  }
}

/// The normal register after [crc] takes in `chunk[start..end)`.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
int _updateNormal(
    int crc, Uint32List table, List<int> chunk, int start, int end) {
  for (; start < end; start++) {
    crc = table[((crc >>> 24) ^ chunk[start]) & 0xFF] ^ ((crc << 8) & _mask32);
  }
  return crc;
}

/// The reflected register after [crc] takes in `chunk[start..end)`, with a
/// generated [table].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
int _updateReflected(
    int crc, Uint32List table, List<int> chunk, int start, int end) {
  for (; start < end; start++) {
    crc = table[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  return crc;
}

/// The reflected 0x04C11DB7 register after [crc] takes in
/// `chunk[start..end)`, with the built-in tables.
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int _updateReflected04C11DB7(int crc, List<int> chunk, int start, int end) {
  // In range: callers pass 0 <= [start] <= [end] <= [chunk].length, and
  // [_Crc32.tables] has 2048 entries.
  if (!_isJS && chunk is Uint8List && end - start > 72) {
    return _chorba(chunk, start, end, crc);
  }
  // Slicing-by-8: one lookup per byte of an 8-byte word, all independent
  final t = _Crc32.tables;
  for (; start + 8 <= end; start += 8) {
    crc ^= (chunk[start] & 0xFF) |
        ((chunk[start + 1] & 0xFF) << 8) |
        ((chunk[start + 2] & 0xFF) << 16) |
        ((chunk[start + 3] & 0xFF) << 24);
    crc = t[0x700 + (crc & 0xFF)] ^
        t[0x600 + ((crc >>> 8) & 0xFF)] ^
        t[0x500 + ((crc >>> 16) & 0xFF)] ^
        t[0x400 + ((crc >>> 24) & 0xFF)] ^
        t[0x300 + (chunk[start + 4] & 0xFF)] ^
        t[0x200 + (chunk[start + 5] & 0xFF)] ^
        t[0x100 + (chunk[start + 6] & 0xFF)] ^
        t[chunk[start + 7] & 0xFF];
  }
  for (; start < end; start++) {
    crc = t[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  return crc;
}

// true only on dart2js, which has no 64-bit integers for [_chorba]
const bool _isJS = identical(1, 1.0);

/// One slicing-by-4 step of the reflected 0x04C11DB7 register [v], over the
/// tables [t].
@pragma('vm:prefer-inline')
@pragma('dart2js:prefer-inline')
@pragma('vm:unsafe:no-bounds-checks')
int _slice4(Uint32List t, int v) =>
    // In range: callers pass a 32-bit [v], and [t] has 2048 entries.
    t[0x300 + (v & 0xFF)] ^
    t[0x200 + ((v >>> 8) & 0xFF)] ^
    t[0x100 + ((v >>> 16) & 0xFF)] ^
    t[v >>> 24];

/// The reflected 0x04C11DB7 register after [crc] takes in `chunk[start..end)`
/// (more than 72 bytes), by the Chorba method: 32 bytes per step with shifts
/// and XORs only, no tables. The words it carries forward are XORed into the
/// last 40 to 72 bytes, which then run through the tables from a zero
/// register. Needs 64-bit integers.
///
/// From "Chorba: A novel CRC32 implementation" (Sam Russell, 2024,
/// arXiv:2412.16398), as in package:archive 4.7.
@pragma('vm:unsafe:no-bounds-checks')
int _chorba(Uint8List chunk, int start, int end, int crc) {
  // In range: the caller passes 0 <= [start] and [start] + 72 < [end] <=
  // [chunk].length, and [t] has 2048 entries. [data] ends at the last whole
  // word at or before byte [end] of [chunk]. Word [j] starts at byte [i],
  // and each read of k words from [j] needs [i] + 8k <= [end]: the loop
  // reads 4 while [i] + 72 < [end], which leaves [end] - [i] > 40 for the 5
  // after it, and the tail reads 1 while [i] + 8 <= [end].
  // Bytes through the table until the input is 8-byte aligned, so that the
  // rest is read as words through a view of its buffer from byte 0. At most
  // 7 bytes go, leaving more than 65: the tail below needs 40.
  final t = _Crc32.tables;
  final o = chunk.offsetInBytes;
  for (; ((o + start) & 7) != 0; start++) {
    crc = t[(crc ^ chunk[start]) & 0xFF] ^ (crc >>> 8);
  }
  final data = Uint64List.view(chunk.buffer, 0, (o + end) >>> 3);
  int n1 = crc, n2 = 0, n3 = 0, n4 = 0, n5 = 0;
  int i = start, j = (o + start) >>> 3, w, v;
  int in1, in2, in3, in4;
  int a1, a2, a3, a4, b1, b2, b3, b4, c1, c2, c3, c4, d1, d2, d3, d4;
  for (; i + 72 < end; i += 32, j += 4) {
    in1 = data[j] ^ n1;
    in2 = data[j + 1] ^ n2;
    a1 = (in1 << 17) ^ (in1 << 55);
    a2 = (in1 >>> 47) ^ (in1 >>> 9) ^ (in1 << 19);
    a3 = (in1 >>> 45) ^ (in1 << 44);
    a4 = in1 >>> 20;
    b1 = (in2 << 17) ^ (in2 << 55);
    b2 = (in2 >>> 47) ^ (in2 >>> 9) ^ (in2 << 19);
    b3 = (in2 >>> 45) ^ (in2 << 44);
    b4 = in2 >>> 20;
    in3 = data[j + 2] ^ n3 ^ a1;
    in4 = data[j + 3] ^ n4 ^ a2 ^ b1;
    c1 = (in3 << 17) ^ (in3 << 55);
    c2 = (in3 >>> 47) ^ (in3 >>> 9) ^ (in3 << 19);
    c3 = (in3 >>> 45) ^ (in3 << 44);
    c4 = in3 >>> 20;
    d1 = (in4 << 17) ^ (in4 << 55);
    d2 = (in4 >>> 47) ^ (in4 >>> 9) ^ (in4 << 19);
    d3 = (in4 >>> 45) ^ (in4 << 44);
    d4 = in4 >>> 20;
    n1 = n5 ^ a3 ^ b2 ^ c1;
    n2 = a4 ^ b3 ^ c2 ^ d1;
    n3 = b4 ^ c3 ^ d2;
    n4 = c4 ^ d3;
    n5 = d4;
  }
  // 40 < end - i <= 72: the first 40 bytes take the carried words
  w = data[j] ^ n1;
  v = _slice4(t, w & _mask32);
  v = _slice4(t, v ^ (w >>> 32));
  w = data[j + 1] ^ n2;
  v = _slice4(t, v ^ (w & _mask32));
  v = _slice4(t, v ^ (w >>> 32));
  w = data[j + 2] ^ n3;
  v = _slice4(t, v ^ (w & _mask32));
  v = _slice4(t, v ^ (w >>> 32));
  w = data[j + 3] ^ n4;
  v = _slice4(t, v ^ (w & _mask32));
  v = _slice4(t, v ^ (w >>> 32));
  w = data[j + 4] ^ n5;
  v = _slice4(t, v ^ (w & _mask32));
  v = _slice4(t, v ^ (w >>> 32));
  i += 40;
  j += 5;
  for (; i + 8 <= end; i += 8, j++) {
    w = data[j];
    v = _slice4(t, v ^ (w & _mask32));
    v = _slice4(t, v ^ (w >>> 32));
  }
  for (; i < end; i++) {
    v = t[(v ^ chunk[i]) & 0xFF] ^ (v >>> 8);
  }
  return v;
}

/// The tables of the reflected polynomial 0x04C11DB7 (IEEE, JAMCRC), built
/// on first use and then kept: a top-level or static `final` costs no
/// memory before its first read, where a `const` table is in memory from the
/// start of every program that can call it.
abstract final class _Crc32 {
  /// The slicing-by-8 tables x0..x7 at `k << 8`, 8 KiB: x0 from the
  /// polynomial, each next one the one before advanced by a zero byte.
  static final tables = _buildTables();
}

/// Builds [_Crc32.tables].
Uint32List _buildTables() {
  final t = Uint32List(2048);
  _fillReflected(t, 0x04C11DB7);
  for (int k = 256; k < 2048; k += 256) {
    for (int i = 0; i < 256; i++) {
      final p = t[k - 256 + i];
      t[k + i] = (p >>> 8) ^ t[p & 0xFF];
    }
  }
  return t;
}
