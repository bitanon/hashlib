// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/wipe.dart';

/// Base class of the cryptographic block hash algorithms.
///
/// A subclass gets `hmac`, `pbkdf2` and `hkdf`, and can be passed to `HMAC`,
/// `HOTP` and `TOTP`. A non-cryptographic hash, such as xxHash or Rapidhash,
/// extends [HashBase] instead, so it cannot be used as one of these.
///
/// {@category Building blocks}
abstract class BlockHashBase<T extends BlockHashSink> extends HashBase<T> {
  /// Const constructor for subclasses and const algorithm instances.
  const BlockHashBase();
}

/// Base class used by block hash algorithm sink implementations
///
/// {@category Building blocks}
abstract class BlockHashSink extends HashDigestSink {
  /// The current position of data in the [buffer]
  int pos = 0;

  /// The message length in bytes
  int messageLength = 0;

  /// The internal block length of the algorithm in bytes
  final int blockLength;

  /// The main buffer
  final Uint8List buffer;

  /// The [buffer] as Uint32List
  late final Uint32List sbuffer = Uint32List.view(buffer.buffer);

  /// The [buffer] as ByteData
  late final ByteData bdata = buffer.buffer.asByteData();

  /// Initialize a new sink for the block hash
  ///
  /// Parameters:
  /// - [blockLength] is the length of each block in each [$update] call.
  /// - [bufferLength] is the buffer length where blocks are stored temporarily
  BlockHashSink(this.blockLength, {int? bufferLength})
      : assert(blockLength > 0, 'The block length must be at least 1'),
        assert(
            (bufferLength ?? 0) >= 0, 'The buffer length must not be negative'),
        buffer = Uint8List(bufferLength ?? blockLength);

  @override
  void reset() {
    pos = 0;
    messageLength = 0;
    super.reset();
  }

  @override
  void dispose() {
    wipe(buffer);
    pos = 0;
    messageLength = 0;
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    final buffer = this.buffer;
    final n = blockLength;
    int t = start, p = pos;
    messageLength += end - start;

    if (p > 0) {
      for (; t < end && p < n; p++, t++) {
        buffer[p] = chunk[t];
      }
      if (p < n) {
        pos = p;
        return;
      }
      $update(buffer);
      p = 0;
    }

    for (; end - t >= n; t += n) {
      $update(chunk, t);
    }

    for (; t < end; p++, t++) {
      buffer[p] = chunk[t];
    }
    pos = p;
  }

  /// Internal method to update the message-digest with a single [block].
  ///
  /// The method starts reading the block from [offset] index
  void $update(List<int> block, [int offset = 0, bool last = false]);
}

/// A [BlockHashSink] whose whole state between blocks is its [state] plus
/// [BlockHashSink.pos] and [BlockHashSink.messageLength]: the Merkle-Damgard
/// hashes with 32-bit words (MD4, MD5, SHA-1, SHA-2, SM3 and RIPEMD).
///
/// HMAC uses it to save the state after hashing a padded key once, and
/// restore it on every reset instead of hashing the key again.
///
/// {@category Building blocks}
abstract interface class ChainingStateSink {
  /// The chaining state, updated after every block.
  Uint32List get state;
}
