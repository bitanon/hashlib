// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/mac_base.dart';

/// This implementation is derived from the RFC document
/// [HMAC: Keyed-Hashing for Message Authentication][rfc2104].
///
/// [rfc2104]: https://www.ietf.org/rfc/rfc2104.html
class HMACSink<T extends BlockHashBase> extends MACSinkBase {
  final BlockHashSink _sink;

  @override
  late final int hashLength = _sink.hashLength;

  late final innerKey = Uint8List(_sink.blockLength);
  late final outerKey = Uint8List(_sink.blockLength);

  // The sink's chaining state after the inner and the outer padded key, when
  // the sink is a [ChainingStateSink]; `null` otherwise.
  Uint32List? _innerState;
  Uint32List? _outerState;
  Uint32List? _chain; // the sink's state, when it is a [ChainingStateSink]

  HMACSink(
    T algo,
    List<int> keyBytes,
  ) : _sink = algo.createSink() {
    var key = keyBytes is Uint8List ? keyBytes : Uint8List.fromList(keyBytes);

    // Keys longer than blockLength are shortened by hashing them
    if (key.length > _sink.blockLength) {
      _sink.reset();
      _sink.add(key);
      key = _sink.$finalize();
    }

    // Calculated padded keys for inner and outer sinks
    int i = 0;
    for (; i < key.length; i++) {
      innerKey[i] = key[i] ^ 0x36;
      outerKey[i] = key[i] ^ 0x5c;
    }
    for (; i < _sink.blockLength; i++) {
      innerKey[i] = 0x36;
      outerKey[i] = 0x5c;
    }

    _sink.reset();
    _sink.add(innerKey);
  }

  /// Saves the states after each padded key, if the sink is a
  /// [ChainingStateSink].
  /// Done on the first [reset], so a sink used only once pays nothing.
  void _saveStates() {
    final sink = _sink;
    if (sink is! ChainingStateSink) return;
    final chain = _chain = (sink as ChainingStateSink).state;
    _sink.reset();
    _sink.add(outerKey);
    _outerState = Uint32List.fromList(chain);
    _sink.reset();
    _sink.add(innerKey);
    _innerState = Uint32List.fromList(chain);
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
    if (_innerState == null) _saveStates();
    _startWith(_innerState, innerKey);
    super.reset();
  }

  @override
  void $process(List<int> chunk, int start, int end) {
    _sink.$process(chunk, start, end);
  }

  @override
  Uint8List $finalize() {
    var hash = _sink.$finalize();
    _startWith(_outerState, outerKey);
    _sink.$process(hash, 0, hash.length);
    return _sink.$finalize();
  }
}
