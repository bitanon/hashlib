// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// XXH3 and XXH128 without 64-bit integers, for dart2js and dart2wasm:
// xxh3.dart exports this library there, and xxh3_64bit.dart on the VM.

import 'dart:typed_data';

import 'package:hashlib/src/core/block_hash.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/core/uint64.dart';

part 'xxh3_common_32bit.dart';
part 'xxh3_64_32bit.dart';
part 'xxh3_128_32bit.dart';
