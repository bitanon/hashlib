// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// `dart:js_interop` arrived in Dart 3.0, so only Dart 2.19's dart2js takes
// the loop. See `md5_unrolled.dart` for why.
export 'md5_unrolled.dart'
    if (dart.library.js_interop) 'md5_unrolled.dart'
    if (dart.library.js) 'md5_loop.dart';
