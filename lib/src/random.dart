// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'random/generators.dart';
import 'random/random.dart';

export 'random/generators.dart' show RNG;
export 'random/random.dart' show HashlibRandom;

/// Generate a list of random 8-bit numbers of size [length]
///
/// It uses [RNG.secure] unless another [generator] is given. Only [RNG.secure]
/// is cryptographically secure.
///
/// {@category Random and UUID}
@pragma('vm:prefer-inline')
Uint8List randomBytes(
  int length, {
  RNG generator = RNG.secure,
}) =>
    HashlibRandom(generator).nextBytes(length);

/// Generate a list of random 32-bit numbers of size [length]
///
/// It uses [RNG.secure] unless another [generator] is given. Only [RNG.secure]
/// is cryptographically secure.
///
/// {@category Random and UUID}
@pragma('vm:prefer-inline')
Uint32List randomNumbers(
  int length, {
  RNG generator = RNG.secure,
}) =>
    HashlibRandom(generator).nextNumbers(length);

/// Fills the [buffer] with random numbers.
///
/// Both the [start] and [length] are in bytes. A [length] past the end fills
/// to the end.
///
/// Throws [RangeError] if [start] is negative or past the end of the
/// [buffer], or [length] is negative.
///
/// It uses [RNG.secure] unless another [generator] is given. Only [RNG.secure]
/// is cryptographically secure.
///
/// {@category Random and UUID}
@pragma('vm:prefer-inline')
void fillRandom(
  ByteBuffer buffer, {
  int start = 0,
  int? length,
  RNG generator = RNG.secure,
}) =>
    HashlibRandom(generator).fill(buffer, start, length);

/// Fills the [list] with random 32-bit numbers.
///
/// Both the [start] and [length] count elements of the [list], not bytes. A
/// typed list of 8 or 16-bit elements keeps only the low bits of each number.
/// A [length] past the end fills to the end.
///
/// Throws [RangeError] if [start] is negative or past the end of the [list],
/// or [length] is negative.
///
/// It uses [RNG.secure] unless another [generator] is given. Only [RNG.secure]
/// is cryptographically secure.
///
/// {@category Random and UUID}
void fillNumbers(
  List<int> list, {
  int start = 0,
  int? length,
  RNG generator = RNG.secure,
}) {
  RangeError.checkValueInInterval(start, 0, list.length, 'start');
  if (length != null) {
    RangeError.checkNotNegative(length, 'length');
  }
  int n = length ?? list.length;
  if (n == 0) return;
  var rand = HashlibRandom(generator);
  for (; n > 0 && start < list.length; ++start, --n) {
    list[start] = rand.nextInt();
  }
}

/// Generate a list of random ASCII string of size [length].
///
/// Check the [HashlibRandom.nextString] documentation for more details.
///
/// It uses [RNG.secure] unless another [generator] is given. Only [RNG.secure]
/// is cryptographically secure.
///
/// {@category Random and UUID}
@pragma('vm:prefer-inline')
String randomString(
  int length, {
  bool? lower,
  bool? upper,
  bool? numeric,
  bool? controls,
  bool? punctuations,
  List<int>? whitelist,
  List<int>? blacklist,
  RNG generator = RNG.secure,
}) =>
    HashlibRandom(generator).nextString(
      length,
      lower: lower,
      upper: upper,
      numeric: numeric,
      controls: controls,
      punctuations: punctuations,
      whitelist: whitelist,
      blacklist: blacklist,
    );
