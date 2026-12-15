// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';
import 'package:hashlib/src/core/mac_base.dart';

// true only on dart2js, where a byte loop copies faster than setRange
const bool _isJS = identical(1, 1.0);

const int _mask32 = 0xFFFFFFFF;
const int _pow32 = 0x100000000;

const int _blockLen = 64;
const int _chunkBlocks = 16; // 1024-byte chunks
const int _keyLen = 32;

// Domain separation flags
const int _chunkStart = 1 << 0;
const int _chunkEnd = 1 << 1;
const int _parent = 1 << 2;
const int _root = 1 << 3;
const int _keyedHash = 1 << 4;
const int _deriveKeyContext = 1 << 5;
const int _deriveKeyMaterial = 1 << 6;

// The same initialization vector as SHA-256
const List<int> _iv = <int>[
  0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A, //
  0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19,
];

// Message word order for each of the 7 rounds: round 0 is the identity, and
// each later round applies the spec's permutation
// [2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8] to the previous one.
const List<int> _schedule = <int>[
  0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, //
  2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8,
  3, 4, 10, 12, 13, 2, 7, 14, 6, 5, 9, 0, 11, 15, 8, 1,
  10, 7, 12, 9, 14, 3, 13, 15, 4, 0, 11, 2, 5, 8, 1, 6,
  12, 13, 9, 11, 15, 10, 14, 8, 7, 2, 5, 3, 0, 1, 6, 4,
  9, 14, 11, 5, 8, 12, 15, 1, 13, 3, 0, 10, 2, 6, 4, 7,
  11, 15, 5, 0, 1, 9, 8, 6, 14, 10, 2, 12, 3, 4, 7, 13,
];

/// This implementation is derived from the [BLAKE3 specification][spec] and
/// its [reference implementation][ref].
///
/// BLAKE3 uses only 32-bit words, so the same code runs exactly on every
/// platform, including the web.
///
/// [spec]: https://github.com/BLAKE3-team/BLAKE3-specs/blob/master/blake3.pdf
/// [ref]: https://github.com/BLAKE3-team/BLAKE3/blob/master/reference_impl/reference_impl.rs
///
/// {@category Hash functions}
final class Blake3Hash extends BlockHashSink implements MACSinkBase {
  @override
  final int hashLength;

  @override
  int get derivedKeyLength => hashLength;

  /// The base domain separation flags of this mode.
  final int flags;

  final Uint32List _key;
  final Uint32List _cv = Uint32List(8);
  // A stack of chaining values; 54 entries cover 2^64 bytes of input.
  final Uint32List _stack = Uint32List(54 * 8);
  final Uint32List _block = Uint32List(16);
  final Uint32List _out = Uint32List(16);
  int _stackLen = 0;
  int _chunkCounter = 0;
  int _blocksCompressed = 0;

  Blake3Hash._(this.hashLength, this._key, this.flags) : super(_blockLen) {
    if (hashLength < 1) {
      throw ArgumentError.value(hashLength, 'outputLength', 'must be >= 1');
    }
    reset();
  }

  /// Creates a sink for the default hash mode.
  ///
  /// Parameters:
  /// - [outputLength] is the output length in bytes. Default: 32.
  factory Blake3Hash([int outputLength = 32]) =>
      Blake3Hash._(outputLength, Uint32List.fromList(_iv), 0);

  /// Creates a sink for the keyed hash mode.
  ///
  /// Parameters:
  /// - [key] must be exactly 32 bytes. A value outside 0 to 255 keeps its
  ///   low 8 bits, as in `blake3.mac.by(key)`.
  /// - [outputLength] is the output length in bytes. Default: 32.
  factory Blake3Hash.keyed(List<int> key, [int outputLength = 32]) {
    if (key.length != _keyLen) {
      throw ArgumentError.value(key.length, 'key', 'length must be 32 bytes');
    }
    return Blake3Hash._(outputLength, _toWords(key), _keyedHash);
  }

  /// Creates a sink for the key derivation mode.
  ///
  /// Parameters:
  /// - [context] is the context string, encoded as bytes.
  /// - [outputLength] is the output length in bytes. Default: 32.
  factory Blake3Hash.deriveKey(List<int> context, [int outputLength = 32]) {
    final contextSink = Blake3Hash._(
      _keyLen,
      Uint32List.fromList(_iv),
      _deriveKeyContext,
    )..add(context);
    final contextKey = contextSink.digest().bytes;
    return Blake3Hash._(
      outputLength,
      _toWords(contextKey),
      _deriveKeyMaterial,
    );
  }

  static Uint32List _toWords(List<int> key) {
    final words = Uint32List(8);
    for (int i = 0, j = 0; i < 8; i++, j += 4) {
      words[i] = (key[j] & 0xFF) |
          ((key[j + 1] & 0xFF) << 8) |
          ((key[j + 2] & 0xFF) << 16) |
          ((key[j + 3] & 0xFF) << 24);
    }
    return words;
  }

  @override
  void reset() {
    _cv.setAll(0, _key);
    _stackLen = 0;
    _chunkCounter = 0;
    _blocksCompressed = 0;
    super.reset();
  }

  @override
  void dispose() {
    wipe(_key);
    wipe(_cv);
    wipe(_stack);
    wipe(_block);
    wipe(_out);
    _stackLen = _chunkCounter = _blocksCompressed = 0;
    super.dispose();
  }

  @pragma('vm:prefer-inline')
  static int _rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & _mask32;

  /// The BLAKE3 compression function. Writes all 16 output words to [out].
  @pragma('vm:unsafe:no-bounds-checks')
  static void _compress(
    Uint32List cv,
    int cvOffset,
    Uint32List m,
    int counter,
    int blockLen,
    int flags,
    Uint32List out,
  ) {
    // In range: every caller passes 8 chaining words at [cvOffset] 0 ([_cv]
    // or [_key]), a block of 16 words ([sbuffer] over the 64-byte [buffer],
    // or [_block]) and the 16 words of [_out]; [_schedule] has 7 rows of
    // 16 entries, each below 16.
    int r, s;
    int v0 = cv[cvOffset];
    int v1 = cv[cvOffset + 1];
    int v2 = cv[cvOffset + 2];
    int v3 = cv[cvOffset + 3];
    int v4 = cv[cvOffset + 4];
    int v5 = cv[cvOffset + 5];
    int v6 = cv[cvOffset + 6];
    int v7 = cv[cvOffset + 7];
    int v8 = _iv[0];
    int v9 = _iv[1];
    int v10 = _iv[2];
    int v11 = _iv[3];
    int v12 = counter & _mask32;
    int v13 = (counter / _pow32).floor() & _mask32;
    int v14 = blockLen;
    int v15 = flags;

    for (r = 0; r < 7; r++) {
      s = r << 4;
      // Mix the columns
      v0 = (v0 + v4 + m[_schedule[s]]) & _mask32;
      v12 = _rotr(v12 ^ v0, 16);
      v8 = (v8 + v12) & _mask32;
      v4 = _rotr(v4 ^ v8, 12);
      v0 = (v0 + v4 + m[_schedule[s + 1]]) & _mask32;
      v12 = _rotr(v12 ^ v0, 8);
      v8 = (v8 + v12) & _mask32;
      v4 = _rotr(v4 ^ v8, 7);

      v1 = (v1 + v5 + m[_schedule[s + 2]]) & _mask32;
      v13 = _rotr(v13 ^ v1, 16);
      v9 = (v9 + v13) & _mask32;
      v5 = _rotr(v5 ^ v9, 12);
      v1 = (v1 + v5 + m[_schedule[s + 3]]) & _mask32;
      v13 = _rotr(v13 ^ v1, 8);
      v9 = (v9 + v13) & _mask32;
      v5 = _rotr(v5 ^ v9, 7);

      v2 = (v2 + v6 + m[_schedule[s + 4]]) & _mask32;
      v14 = _rotr(v14 ^ v2, 16);
      v10 = (v10 + v14) & _mask32;
      v6 = _rotr(v6 ^ v10, 12);
      v2 = (v2 + v6 + m[_schedule[s + 5]]) & _mask32;
      v14 = _rotr(v14 ^ v2, 8);
      v10 = (v10 + v14) & _mask32;
      v6 = _rotr(v6 ^ v10, 7);

      v3 = (v3 + v7 + m[_schedule[s + 6]]) & _mask32;
      v15 = _rotr(v15 ^ v3, 16);
      v11 = (v11 + v15) & _mask32;
      v7 = _rotr(v7 ^ v11, 12);
      v3 = (v3 + v7 + m[_schedule[s + 7]]) & _mask32;
      v15 = _rotr(v15 ^ v3, 8);
      v11 = (v11 + v15) & _mask32;
      v7 = _rotr(v7 ^ v11, 7);

      // Mix the diagonals
      v0 = (v0 + v5 + m[_schedule[s + 8]]) & _mask32;
      v15 = _rotr(v15 ^ v0, 16);
      v10 = (v10 + v15) & _mask32;
      v5 = _rotr(v5 ^ v10, 12);
      v0 = (v0 + v5 + m[_schedule[s + 9]]) & _mask32;
      v15 = _rotr(v15 ^ v0, 8);
      v10 = (v10 + v15) & _mask32;
      v5 = _rotr(v5 ^ v10, 7);

      v1 = (v1 + v6 + m[_schedule[s + 10]]) & _mask32;
      v12 = _rotr(v12 ^ v1, 16);
      v11 = (v11 + v12) & _mask32;
      v6 = _rotr(v6 ^ v11, 12);
      v1 = (v1 + v6 + m[_schedule[s + 11]]) & _mask32;
      v12 = _rotr(v12 ^ v1, 8);
      v11 = (v11 + v12) & _mask32;
      v6 = _rotr(v6 ^ v11, 7);

      v2 = (v2 + v7 + m[_schedule[s + 12]]) & _mask32;
      v13 = _rotr(v13 ^ v2, 16);
      v8 = (v8 + v13) & _mask32;
      v7 = _rotr(v7 ^ v8, 12);
      v2 = (v2 + v7 + m[_schedule[s + 13]]) & _mask32;
      v13 = _rotr(v13 ^ v2, 8);
      v8 = (v8 + v13) & _mask32;
      v7 = _rotr(v7 ^ v8, 7);

      v3 = (v3 + v4 + m[_schedule[s + 14]]) & _mask32;
      v14 = _rotr(v14 ^ v3, 16);
      v9 = (v9 + v14) & _mask32;
      v4 = _rotr(v4 ^ v9, 12);
      v3 = (v3 + v4 + m[_schedule[s + 15]]) & _mask32;
      v14 = _rotr(v14 ^ v3, 8);
      v9 = (v9 + v14) & _mask32;
      v4 = _rotr(v4 ^ v9, 7);
    }

    out[0] = v0 ^ v8;
    out[1] = v1 ^ v9;
    out[2] = v2 ^ v10;
    out[3] = v3 ^ v11;
    out[4] = v4 ^ v12;
    out[5] = v5 ^ v13;
    out[6] = v6 ^ v14;
    out[7] = v7 ^ v15;
    out[8] = v8 ^ cv[cvOffset];
    out[9] = v9 ^ cv[cvOffset + 1];
    out[10] = v10 ^ cv[cvOffset + 2];
    out[11] = v11 ^ cv[cvOffset + 3];
    out[12] = v12 ^ cv[cvOffset + 4];
    out[13] = v13 ^ cv[cvOffset + 5];
    out[14] = v14 ^ cv[cvOffset + 6];
    out[15] = v15 ^ cv[cvOffset + 7];
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    int p = pos, k;
    messageLength += end - start;
    while (start < end) {
      // A full block is compressed only when more input follows, because
      // the last block of the input needs different flags.
      if (p == _blockLen) {
        $update(buffer);
        p = 0;
      }
      k = p + end - start;
      if (k > _blockLen) k = _blockLen;
      if (!_isJS && chunk is Uint8List) {
        // a memmove between typed lists (on dart2js the loop is faster)
        buffer.setRange(p, k, chunk, start);
        start += k - p;
        p = k;
      } else {
        for (; p < k; p++, start++) {
          buffer[p] = chunk[start];
        }
      }
    }
    pos = p;
  }

  /// Compresses the full block in the buffer, which is not the last block
  /// of the input.
  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    int f = flags;
    if (_blocksCompressed == 0) f |= _chunkStart;
    if (_blocksCompressed == _chunkBlocks - 1) f |= _chunkEnd;
    _compress(_cv, 0, sbuffer, _chunkCounter, _blockLen, f, _out);
    for (int i = 0; i < 8; i++) {
      _cv[i] = _out[i];
    }
    _blocksCompressed++;
    if (_blocksCompressed == _chunkBlocks) {
      // The chunk is complete and more input follows: push its CV.
      _chunkCounter++;
      _addChunkChainingValue(_chunkCounter);
      _cv.setAll(0, _key);
      _blocksCompressed = 0;
    }
  }

  /// Pushes the chaining value in [_cv] onto the stack, first merging it
  /// with every completed subtree, as counted by [totalChunks].
  void _addChunkChainingValue(int totalChunks) {
    while (totalChunks % 2 == 0) {
      _stackLen--;
      _parentOutput(_stackLen << 3, _cv);
      _compress(_key, 0, _block, 0, _blockLen, flags | _parent, _out);
      _cv.setAll(0, Uint32List.sublistView(_out, 0, 8));
      totalChunks ~/= 2;
    }
    _stack.setAll(_stackLen << 3, _cv);
    _stackLen++;
  }

  /// Loads the parent block `stack[left] || right` into [_block].
  @pragma('vm:prefer-inline')
  void _parentOutput(int left, Uint32List right) {
    _block.setAll(0, Uint32List.sublistView(_stack, left, left + 8));
    _block.setAll(8, right);
  }

  @override
  Uint8List $finalize() {
    int i, j, k, t;

    // The last block of the last chunk, zero padded
    for (i = pos; i < _blockLen; i++) {
      buffer[i] = 0;
    }
    _block.setAll(0, sbuffer);

    // Root node parameters: the input chaining value, counter, block length
    // and flags. The message words are kept in [_block].
    Uint32List inputCv = _cv;
    int counter = _chunkCounter;
    int blockLen = pos;
    int nodeFlags = flags | _chunkEnd;
    if (_blocksCompressed == 0) nodeFlags |= _chunkStart;

    // Merge the last chunk with the subtrees on the stack, from the top
    for (i = _stackLen - 1; i >= 0; i--) {
      _compress(inputCv, 0, _block, counter, blockLen, nodeFlags, _out);
      _parentOutput(i << 3, Uint32List.sublistView(_out, 0, 8));
      inputCv = _key;
      counter = 0;
      blockLen = _blockLen;
      nodeFlags = flags | _parent;
    }

    // Root output: one compression per 64 bytes, with an increasing counter
    final result = Uint8List(hashLength);
    k = 0;
    for (t = 0; k < hashLength; t++) {
      _compress(inputCv, 0, _block, t, blockLen, nodeFlags | _root, _out);
      for (i = 0; i < 16 && k < hashLength; i++) {
        for (j = 0; j < 32 && k < hashLength; j += 8, k++) {
          result[k] = _out[i] >>> j;
        }
      }
    }
    return result;
  }
}
