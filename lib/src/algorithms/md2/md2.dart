// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

export 'md2_64bit.dart'
    if (dart.library.js_interop) 'md2_32bit.dart'
    if (dart.library.js) 'md2_32bit.dart';
