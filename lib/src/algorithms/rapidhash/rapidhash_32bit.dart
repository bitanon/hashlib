// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/uint64.dart';

// rapid_secret, as high and low 32-bit halves
const List<int> _sh = [
  0x2d358dcc, 0x8bb84b93, 0x4b33a62e, 0x4d5a2da5, //
  0xa0761d64, 0xe7037ed1, 0x90ed1765, 0xaaaaaaaa,
];
const List<int> _sl = [
  0xaa6c78a5, 0x962eacc9, 0xd433d4a3, 0x1de1aa47, //
  0x78bd642f, 0xa0b428db, 0x281c388c, 0xaaaaaaaa,
];

/// Length of one block of the bulk loop.
const int _block = 112;

/// Offset of the pending block in the buffer. The bytes before it keep the
/// last 16 bytes of the previous block, which the tail may read back.
const int _tail = 16;

/// Streaming rapidhash v3 for platforms without 64-bit integers (the web).
///
/// It mirrors `rapidhash_64bit.dart` operation by operation, with every
/// 64-bit word held in a [Uint64] (two 32-bit halves).
///
/// This implementation is derived from
/// https://github.com/Nicoshev/rapidhash/blob/master/rapidhash.h
final class RapidhashSink extends BlockHashSink {
  /// The 64-bit seed.
  final int seed;

  @override
  final int hashLength = 8;

  final Uint64 _seed;
  final List<Uint64> _h = List.generate(7, (_) => Uint64(), growable: false);
  final Uint64 _a = Uint64();
  final Uint64 _b = Uint64();
  final Uint64 _s = Uint64();
  final Uint64 _t = Uint64();

  /// Creates a sink with the 64-bit [seed].
  RapidhashSink(this.seed)
      : _seed = Uint64.of(seed),
        super(_block, bufferLength: _tail + _block) {
    reset();
  }

  @override
  void reset() {
    // seed ^= rapid_mix(seed ^ secret[2], secret[1])
    _a
      ..copy(_seed)
      ..xorParts(_sh[2], _sl[2]);
    _b.set(_sh[1], _sl[1]);
    Uint64.mul128fold64(_a, _b, _a, _t);
    _a.xor(_seed);
    for (int j = 0; j < 7; ++j) {
      _h[j].copy(_a);
    }
    super.reset();
  }

  @override
  void dispose() {
    for (final x in _h) {
      x.set(0, 0);
    }
    _a.set(0, 0);
    _b.set(0, 0);
    _s.set(0, 0);
    _t.set(0, 0);
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    int i;
    ByteData? view;
    messageLength += end - start;
    while (start < end) {
      if (pos == _block) {
        // the buffered block is not the last one: process it
        $update();
        for (i = 0; i < _tail; ++i) {
          buffer[i] = buffer[_block + i];
        }
        pos = 0;
      }
      if (pos == 0 && end - start > _block && chunk is Uint8List) {
        // hash whole blocks straight from the input, keeping the last one
        i = (end - start - 1) ~/ _block;
        view ??= chunk.buffer.asByteData(chunk.offsetInBytes, chunk.length);
        _rounds(view, start, i);
        start += i * _block;
        for (i = 0; i < _tail; ++i) {
          buffer[i] = chunk[start - _tail + i];
        }
      }
      for (; pos < _block && start < end; ++pos, ++start) {
        buffer[_tail + pos] = chunk[start];
      }
    }
  }

  @override
  void $update([List<int>? block, int offset = 0, bool last = false]) {
    _rounds(bdata, _tail, 1);
  }

  /// `h = rapid_mix(read(o) ^ secret[k], read(o + 8) ^ h)`
  @pragma('vm:prefer-inline')
  void _lane(ByteData data, int o, int k, Uint64 h) {
    _a
      ..read(data, o)
      ..xorParts(_sh[k], _sl[k]);
    _b
      ..read(data, o + 8)
      ..xor(h);
    Uint64.mul128fold64(_a, _b, h, _t);
  }

  /// Runs [count] blocks of the bulk loop from [data] at [offset].
  void _rounds(ByteData data, int offset, int count) {
    int j;
    for (; count > 0; --count, offset += _block) {
      for (j = 0; j < 7; ++j) {
        _lane(data, offset + (j << 4), j, _h[j]);
      }
    }
  }

  @override
  Uint8List $finalize() {
    int n = messageLength, i = pos;
    _s.copy(_h[0]);
    if (n <= 16) {
      if (n >= 8) {
        _s.xorParts(0, n);
        _a.read(bdata, _tail);
        _b.read(bdata, _tail + n - 8);
      } else if (n >= 4) {
        _s.xorParts(0, n);
        _a.set(0, bdata.getUint32(_tail, Endian.little));
        _b.set(0, bdata.getUint32(_tail + n - 4, Endian.little));
      } else if (n > 0) {
        // (p[0] << 45) | p[n - 1]
        _a.set(buffer[_tail] << 13, buffer[_tail + n - 1]);
        _b.set(0, buffer[_tail + (n >>> 1)]);
      } else {
        _a.set(0, 0);
        _b.set(0, 0);
      }
    } else {
      if (n > _block) {
        for (int j = 1; j < 7; ++j) {
          _s.xor(_h[j]);
        }
      }
      if (i > 16) {
        _lane(bdata, _tail, 2, _s);
        if (i > 32) {
          _lane(bdata, _tail + 16, 2, _s);
          if (i > 48) {
            _lane(bdata, _tail + 32, 1, _s);
            if (i > 64) {
              _lane(bdata, _tail + 48, 1, _s);
              if (i > 80) {
                _lane(bdata, _tail + 64, 2, _s);
                if (i > 96) {
                  _lane(bdata, _tail + 80, 1, _s);
                }
              }
            }
          }
        }
      }
      // the last 16 bytes, which may reach into the previous block
      _a
        ..read(bdata, _tail + i - 16)
        ..xorParts(0, i);
      _b.read(bdata, _tail + i - 8);
    }
    _a.xorParts(_sh[1], _sl[1]);
    _b.xor(_s);
    Uint64.mul128(_a, _b, _a, _b);
    _a.xorParts(_sh[7], _sl[7]);
    _b
      ..xorParts(_sh[1], _sl[1])
      ..xorParts(0, i);
    Uint64.mul128fold64(_a, _b, _a, _t);
    final out = Uint8List(8);
    _a.writeBE(out, 0);
    return out;
  }
}
