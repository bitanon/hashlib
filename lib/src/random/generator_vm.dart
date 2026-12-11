// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math' show Random;

/// Returns a secure random generator
@pragma('vm:prefer-inline')
Random secureRandom() => Random.secure();
