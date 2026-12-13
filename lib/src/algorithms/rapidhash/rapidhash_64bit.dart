// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';

const int _mask32 = 0xFFFFFFFF;

// rapid_secret
const int _s0 = 0x2d358dccaa6c78a5;
const int _s1 = 0x8bb84b93962eacc9;
const int _s2 = 0x4b33a62ed433d4a3;
const int _s3 = 0x4d5a2da51de1aa47;
const int _s4 = 0xa0761d6478bd642f;
const int _s5 = 0xe7037ed1a0b428db;
const int _s6 = 0x90ed1765281c388c;
const int _s7 = 0xaaaaaaaaaaaaaaaa;

/// Length of one block of the bulk loop.
const int _block = 112;

/// Offset of the pending block in the buffer. The bytes before it keep the
/// last 16 bytes of the previous block, which the tail may read back.
const int _tail = 16;

/// rapid_mix: the low and high 64 bits of the 128-bit `a * b`, xored.
@pragma('vm:prefer-inline')
int _mix(int a, int b) {
  int ha = a >>> 32, la = a & _mask32;
  int hb = b >>> 32, lb = b & _mask32;
  int rl = la * lb;
  // the middle partial products, which cannot overflow 64 bits
  int t = ha * lb + (rl >>> 32);
  int w = (t & _mask32) + la * hb;
  return ((w << 32) | (rl & _mask32)) ^ (ha * hb + (t >>> 32) + (w >>> 32));
}

/// Streaming implementation of rapidhash v3 (`rapidhash_withSeed`, with the
/// default `RAPIDHASH_COMPACT` and `RAPIDHASH_FAST` settings).
///
/// The reference processes 112-byte blocks only while more than 112 bytes
/// remain, and reads the last 16 bytes of the input for the tail. So a full
/// block is held back until the next byte arrives, and the last 16 bytes of
/// every processed block are kept in front of the pending one.
///
/// This implementation is derived from
/// https://github.com/Nicoshev/rapidhash/blob/master/rapidhash.h
final class RapidhashSink extends BlockHashSink {
  /// The 64-bit seed.
  final int seed;

  @override
  final int hashLength = 8;

  /// The buffer as words: [_tail] and [_block] are multiples of 8.
  late final Uint64List _words = Uint64List.view(buffer.buffer);

  int _h0 = 0, _h1 = 0, _h2 = 0, _h3 = 0, _h4 = 0, _h5 = 0, _h6 = 0;

  /// Creates a sink with the 64-bit [seed].
  RapidhashSink(this.seed) : super(_block, bufferLength: _tail + _block) {
    reset();
  }

  @override
  void reset() {
    int s = seed ^ _mix(seed ^ _s2, _s1);
    _h0 = _h1 = _h2 = _h3 = _h4 = _h5 = _h6 = s;
    super.reset();
  }

  @override
  void dispose() {
    _h0 = _h1 = _h2 = _h3 = _h4 = _h5 = _h6 = 0;
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    int n;
    messageLength += end - start;
    while (start < end) {
      if (pos == _block) {
        // the buffered block is not the last one: process it
        $update();
        buffer.setRange(0, _tail, buffer, _block);
        pos = 0;
      }
      if (chunk is Uint8List) {
        // Hash whole blocks straight from the input, keeping the last one,
        // when it is 8-byte aligned, as a Uint64List view requires;
        // otherwise each block is copied into the buffer.
        if (pos == 0 &&
            end - start > _block &&
            ((chunk.offsetInBytes + start) & 7) == 0) {
          n = (end - start - 1) ~/ _block;
          _rounds(
            Uint64List.view(
              chunk.buffer,
              chunk.offsetInBytes + start,
              (end - start) >>> 3,
            ),
            0,
            n,
          );
          start += n * _block;
          buffer.setRange(0, _tail, chunk, start - _tail);
        }
        n = end - start;
        if (n > _block - pos) n = _block - pos;
        buffer.setRange(_tail + pos, _tail + pos + n, chunk, start);
        pos += n;
        start += n;
      } else {
        // setRange from a plain list is slower than this loop
        for (; pos < _block && start < end; ++pos, ++start) {
          buffer[_tail + pos] = chunk[start];
        }
      }
    }
  }

  @override
  @pragma('vm:prefer-inline')
  void $update([List<int>? block, int offset = 0, bool last = false]) =>
      _rounds(_words, _tail >>> 3, 1);

  /// Runs [count] blocks of the bulk loop from [data] at word [offset].
  @pragma('vm:unsafe:no-bounds-checks')
  void _rounds(Uint64List data, int offset, int count) {
    // In range: [count] blocks of 14 words follow [offset] in [data]:
    // [$update] passes the one block at word 2 of the 16 in [_words], and
    // [$process] whole blocks of a view in place, at least one byte short
    // of its end.
    int h0, h1, h2, h3, h4, h5, h6, l;
    h0 = _h0;
    h1 = _h1;
    h2 = _h2;
    h3 = _h3;
    h4 = _h4;
    h5 = _h5;
    h6 = _h6;
    l = _block >>> 3;
    for (; count > 0; --count, offset += l) {
      h0 = _mix(data[offset] ^ _s0, data[offset + 1] ^ h0);
      h1 = _mix(data[offset + 2] ^ _s1, data[offset + 3] ^ h1);
      h2 = _mix(data[offset + 4] ^ _s2, data[offset + 5] ^ h2);
      h3 = _mix(data[offset + 6] ^ _s3, data[offset + 7] ^ h3);
      h4 = _mix(data[offset + 8] ^ _s4, data[offset + 9] ^ h4);
      h5 = _mix(data[offset + 10] ^ _s5, data[offset + 11] ^ h5);
      h6 = _mix(data[offset + 12] ^ _s6, data[offset + 13] ^ h6);
    }
    _h0 = h0;
    _h1 = h1;
    _h2 = h2;
    _h3 = h3;
    _h4 = h4;
    _h5 = h5;
    _h6 = h6;
  }

  @pragma('vm:prefer-inline')
  int _read(int offset) => bdata.getUint64(offset, Endian.little);

  @override
  Uint8List $finalize() {
    int a, b, n = messageLength, i = pos, s = _h0;
    if (n <= 16) {
      if (n >= 8) {
        s ^= n;
        a = _read(_tail);
        b = _read(_tail + n - 8);
      } else if (n >= 4) {
        s ^= n;
        a = bdata.getUint32(_tail, Endian.little);
        b = bdata.getUint32(_tail + n - 4, Endian.little);
      } else if (n > 0) {
        a = (buffer[_tail] << 45) | buffer[_tail + n - 1];
        b = buffer[_tail + (n >>> 1)];
      } else {
        a = b = 0;
      }
    } else {
      if (n > _block) {
        s ^= _h1 ^ _h2 ^ _h3 ^ _h4 ^ _h5 ^ _h6;
      }
      if (i > 16) {
        s = _mix(_read(_tail) ^ _s2, _read(_tail + 8) ^ s);
        if (i > 32) {
          s = _mix(_read(_tail + 16) ^ _s2, _read(_tail + 24) ^ s);
          if (i > 48) {
            s = _mix(_read(_tail + 32) ^ _s1, _read(_tail + 40) ^ s);
            if (i > 64) {
              s = _mix(_read(_tail + 48) ^ _s1, _read(_tail + 56) ^ s);
              if (i > 80) {
                s = _mix(_read(_tail + 64) ^ _s2, _read(_tail + 72) ^ s);
                if (i > 96) {
                  s = _mix(_read(_tail + 80) ^ _s1, _read(_tail + 88) ^ s);
                }
              }
            }
          }
        }
      }
      // the last 16 bytes, which may reach into the previous block
      a = _read(_tail + i - 16) ^ i;
      b = _read(_tail + i - 8);
    }

    // rapid_mum: a, b = low, high 64 bits of (a ^ secret[1]) * (b ^ seed)
    a ^= _s1;
    b ^= s;
    int ha = a >>> 32, la = a & _mask32;
    int hb = b >>> 32, lb = b & _mask32;
    int rl = la * lb;
    int t = ha * lb + (rl >>> 32);
    int w = (t & _mask32) + la * hb;
    a = (w << 32) | (rl & _mask32);
    b = ha * hb + (t >>> 32) + (w >>> 32);
    int h = _mix(a ^ _s7, b ^ _s1 ^ i);

    final out = Uint8List(8);
    out[0] = h >>> 56;
    out[1] = h >>> 48;
    out[2] = h >>> 40;
    out[3] = h >>> 32;
    out[4] = h >>> 24;
    out[5] = h >>> 16;
    out[6] = h >>> 8;
    out[7] = h;
    return out;
  }
}
