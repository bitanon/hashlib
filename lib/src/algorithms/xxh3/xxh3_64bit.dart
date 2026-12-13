// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// XXH3 and XXH128 with 64-bit integers, for the VM: xxh3.dart exports
// this library there, and xxh3_32bit.dart on the web.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/wipe.dart';

part 'xxh3_common_64bit.dart';
part 'xxh3_64_64bit.dart';
part 'xxh3_128_64bit.dart';

const int _mask32 = 0xFFFFFFFF;

const int _stripeLen = 64;
const int _midsizeMax = 240;
const int _minSecretSize = 136;
const int _secretSize = 192;
