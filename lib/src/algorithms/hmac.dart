// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/core/wipe.dart';

/// This implementation is derived from the RFC document
/// [HMAC: Keyed-Hashing for Message Authentication][rfc2104].
///
/// [rfc2104]: https://www.ietf.org/rfc/rfc2104.html
final class HMACSink<T extends BlockHashBase> extends MACSinkBase {
  final BlockHashSink _sink;

  @override
  late final int hashLength = _sink.hashLength;

  /// The key padded to the block length, XORed with `0x36`.
  late final innerKey = Uint8List(_sink.blockLength);

  /// The key padded to the block length, XORed with `0x5c`.
  late final outerKey = Uint8List(_sink.blockLength);

  // The sink's chaining state after the inner and the outer padded key, when
  // the sink is a [ChainingStateSink]; `null` otherwise.
  Uint32List? _innerState;
  Uint32List? _outerState;
  Uint32List? _chain; // the sink's state, when it is a [ChainingStateSink]

  // Whether the sink holds the padded inner key and nothing more: from the
  // constructor and from [reset], until the next input or [$finalize].
  bool _fresh = true;

  /// Creates an HMAC sink over [algo] keyed by [key].
  HMACSink(
    T algo,
    Uint8List key,
  ) : _sink = algo.createSink() {
    final sink = _sink;
    final n = sink.blockLength;

    // Keys longer than blockLength are shortened by hashing them
    final hashed = key.length > n;
    if (hashed) {
      sink.add(key);
      key = sink.$finalize();
      sink.reset();
    }

    // Calculated padded keys for inner and outer sinks
    final inner = innerKey;
    final outer = outerKey;
    int i = 0, k;
    for (; i < key.length; i++) {
      k = key[i];
      inner[i] = k ^ 0x36;
      outer[i] = k ^ 0x5c;
    }
    for (; i < n; i++) {
      inner[i] = 0x36;
      outer[i] = 0x5c;
    }
    if (hashed) wipe(key); // our own copy

    sink.add(inner);
  }

  /// Saves the states after each padded key, if the sink is a
  /// [ChainingStateSink].
  /// Done on the first [reset], so a sink used only once pays nothing. It
  /// leaves the sink as it is after the inner key.
  void _saveStates() {
    final sink = _sink;
    if (sink is! ChainingStateSink) return;
    final chain = _chain = (sink as ChainingStateSink).state;
    // A sink that took no input still has the state after the inner key, so
    // only the outer key is hashed: a key derivation resets its sink first.
    final inner = _fresh ? Uint32List.fromList(chain) : null;
    _sink.reset();
    _sink.add(outerKey);
    _outerState = Uint32List.fromList(chain);
    if (inner != null) {
      _innerState = inner;
      _startWith(inner, innerKey);
    } else {
      _sink.reset();
      _sink.add(innerKey);
      _innerState = Uint32List.fromList(chain);
    }
    _fresh = true;
  }

  /// Puts the sink in the state it has after hashing a padded key: [state]
  /// if it was saved, otherwise by hashing [key] again.
  void _startWith(Uint32List? state, Uint8List key) {
    if (state != null) {
      // all a [ChainingStateSink] holds between blocks; no reset needed
      _chain!.setAll(0, state);
      _sink.pos = 0;
      _sink.messageLength = _sink.blockLength;
    } else {
      _sink.reset();
      _sink.add(key);
    }
  }

  @override
  void reset() {
    super.reset(); // first, so a disposed sink throws before any work
    if (_innerState == null) _saveStates();
    if (_fresh) return; // as it started: nothing to hash or restore
    _startWith(_innerState, innerKey);
    _fresh = true;
  }

  @override
  void dispose() {
    wipe(innerKey);
    wipe(outerKey);
    final inner = _innerState, outer = _outerState;
    if (inner != null) wipe(inner);
    if (outer != null) wipe(outer);
    _sink.dispose();
    super.dispose();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    _fresh = false;
    _sink.$process(chunk, start, end);
  }

  @override
  Uint8List $finalize() {
    _fresh = false;
    final hash = _sink.$finalize();
    _startWith(_outerState, outerKey);
    _sink.$process(hash, 0, hash.length);
    wipe(hash); // the inner hash; with its input, it tests a key guess
    return _sink.$finalize();
  }
}
