// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

export 'whirlpool_64bit.dart'
    if (dart.library.js_interop) 'whirlpool_32bit.dart'
    if (dart.library.js) 'whirlpool_32bit.dart';
