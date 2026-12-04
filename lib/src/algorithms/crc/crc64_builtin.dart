// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

export 'crc64_builtin_64bit.dart'
    if (dart.library.js_interop) 'crc64_builtin_32bit.dart'
    if (dart.library.js) 'crc64_builtin_32bit.dart';
