// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

export 'rapidhash_64bit.dart'
    if (dart.library.js_interop) 'rapidhash_32bit.dart'
    if (dart.library.js) 'rapidhash_32bit.dart';
