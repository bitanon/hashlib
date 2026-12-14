// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/src/algorithms/hmac.dart';
import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/hash_base.dart';
import 'package:hashlib/src/core/key_copy.dart';
import 'package:hashlib/src/core/mac_base.dart';
import 'package:hashlib/src/sha256.dart';

/// The HMAC/SHA-256 algorithm
///
/// {@category Message authentication}
// ignore: constant_identifier_names
const hmac_sha256 = HMAC(sha256);

/// HMAC is a hash-based message authentication code that can be used to
/// simultaneously verify both the data integrity and authenticity of a message.
class _HMAC<T extends BlockHashBase> extends HashBase<HMACSink<T>>
    with MACHashBase<HMACSink<T>> {
  /// The algorithm for the MAC generation
  final T algo;
  final KeyCopy key;

  const _HMAC(this.algo, this.key);

  @override
  String get name => '${algo.name}/HMAC';

  @override
  HMACSink<T> createSink() => HMACSink(algo, key.bytes);

  @override
  void dispose() => key.dispose();
}

/// HMAC is a hash-based message authentication code that can be used to
/// simultaneously verify both the data integrity and authenticity of a message.
///
/// {@category Message authentication}
final class HMAC<T extends BlockHashBase> extends MACHash<HMACSink<T>> {
  /// The algorithm for the MAC generation
  final T algo;

  /// Creates an [HMAC] instance builder for the given block hash [algo].
  ///
  /// Call [by] or [byString] with a key to obtain a usable MAC instance.
  const HMAC(this.algo);

  @override
  String get name => '${algo.name}/HMAC';

  /// The [key] is copied here, once, so that each sink reads bytes; values
  /// outside 0..255 keep their low 8 bits.
  @override
  MACHashBase<HMACSink<T>> by(List<int> key) => _HMAC(algo, KeyCopy(key));
}

/// Extension on [BlockHashBase] to get an [HMAC] instance
///
/// {@category Message authentication}
extension HMAConBlockHashBase<T extends BlockHashBase> on T {
  /// Gets a [HMAC] instance builder for this algorithm.
  ///
  /// HMAC is a hash-based message authentication code that can be used to
  /// simultaneously verify both the data integrity and authenticity of a message.
  HMAC<T> get hmac => HMAC(this);
}
