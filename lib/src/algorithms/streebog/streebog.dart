// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

export 'streebog_64bit.dart'
    if (dart.library.js_interop) 'streebog_32bit.dart'
    if (dart.library.js) 'streebog_32bit.dart';
