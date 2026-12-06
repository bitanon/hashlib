// Copyright (c) 2025, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:js_interop';

/// Node's `crypto` module.
@JS()
@staticInterop
class Crypto {}

extension on Crypto {
  external int randomInt(final int max);
}

/// Node's `require`, to load the `crypto` module.
@JS('require')
external Crypto require(final String id);

/// For Node.js environment + dart2js compiler
abstract class CryptoRandom {
  Crypto? _crypto;

  /// Returns a uniform random integer in `[0, max)` from Node's
  /// `crypto.randomInt`.
  int cryptoRandomInt(final int max) {
    _crypto ??= require('crypto');
    return _crypto!.randomInt(max);
  }
}
