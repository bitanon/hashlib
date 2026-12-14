// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/keccak/keccak.dart';
import 'package:hashlib/src/algorithms/md5.dart';
import 'package:hashlib/src/algorithms/sha2/sha2.dart';
import 'package:hashlib/src/algorithms/sm3.dart';
import 'package:hashlib/src/algorithms/xxh64/xxh64.dart';
import 'package:hashlib/src/core/hash_base.dart';

import 'generator_vm.dart'
    if (dart.library.html) 'generator_vm.dart'
    if (dart.library.js) 'generator_js.dart'
    if (dart.library.js_interop) 'generator_vm.dart';

export 'generator_vm.dart'
    if (dart.library.html) 'generator_vm.dart'
    if (dart.library.js) 'generator_js.dart'
    if (dart.library.js_interop) 'generator_vm.dart';

const int _pow32 = 0x100000000;

/// A function that returns the next 32-bit random integer.
typedef NextIntFunction = int Function();

/// Available Random Number Generators
///
/// Only [RNG.secure] is cryptographically secure. Every other generator is
/// deterministic, for tests and simulations: anyone who knows its seed, or
/// sees enough of its output, can compute the rest. Never use them for keys,
/// salts, nonces, tokens or passwords.
///
/// A seeded generator gives the same numbers on every platform. Unseeded,
/// [RNG.system] starts from `dart:math`'s unseeded [Random], and the others
/// from [RNG.secure].
///
/// {@category Random and UUID}
enum RNG {
  /// The platform's cryptographically secure generator.
  ///
  /// It cannot be seeded and a seed is ignored if given.
  secure,

  /// `dart:math`'s [Random], seeded with the seed or a random one.
  ///
  /// **Not cryptographically secure**: two outputs give away its whole 64-bit
  /// state.
  system,

  /// Keccak-f\[1600\] permutations over a seeded state.
  ///
  /// **Not cryptographically secure**: its output is its whole state, so 200
  /// bytes of output give away everything after them.
  keccak,

  /// SHA-256 over a seeded state.
  ///
  /// **Not cryptographically secure**: each 32-byte block of output is the
  /// input of the next, so one block gives away everything after it.
  sha256,

  /// MD5 over a seeded state.
  ///
  /// **Not cryptographically secure**: each 16-byte block of output is the
  /// input of the next, so one block gives away everything after it.
  md5,

  /// XXH64 over a seeded state.
  ///
  /// **Not cryptographically secure**: each 8-byte block of output is the
  /// input of the next, so one block gives away everything after it.
  xxh64,

  /// SM3 over a seeded state.
  ///
  /// **Not cryptographically secure**: each 32-byte block of output is the
  /// input of the next, so one block gives away everything after it.
  sm3;

  /// Gets the function returning the next 32-bit integer by this RNG
  @pragma('vm:prefer-inline')
  NextIntFunction build([int? seed]) => switch (this) {
        RNG.keccak => _keccakGenerateor(seed),
        RNG.sha256 => _hashGenerator(SHA256Hash(), seed),
        RNG.md5 => _hashGenerator(MD5Hash(), seed),
        RNG.xxh64 => _hashGenerator(XXHash64Sink(111), seed),
        RNG.sm3 => _hashGenerator(SM3Hash(), seed),
        RNG.system => _systemGenerator(seed),
        RNG.secure => _secureGenerator(),
      };
}

/// Expands the seed to fill the list, or fills it from the secure generator
/// without a seed.
@pragma('vm:prefer-inline')
void _seedList(Uint32List data, [int? seed]) {
  final r = seed == null ? secureRandom() : Random(seed);
  for (int i = 0; i < data.length; i++) {
    data[i] = r.nextInt(_pow32);
  }
}

/// Returns a iterable of 32-bit integers backed by system's [Random].
@pragma('vm:prefer-inline')
NextIntFunction _secureGenerator() {
  final random = secureRandom();
  return () => random.nextInt(_pow32);
}

/// Returns a iterable of 32-bit integers backed by system's [Random].
@pragma('vm:prefer-inline')
NextIntFunction _systemGenerator([int? seed]) {
  final random = Random(seed);
  return () => random.nextInt(_pow32);
}

/// Returns a iterable of 32-bit integers generated from the [KeccakHash].
@pragma('vm:prefer-inline')
NextIntFunction _keccakGenerateor([int? seed]) {
  final sink = KeccakHash(stateSize: 64, paddingByte: 0);
  _seedList(sink.sbuffer, seed);
  final n = sink.sbuffer.length;
  int p = n; // to ensure seed does not go into output
  return () {
    if (p == n) {
      p = 0;
      sink.$update();
    }
    return sink.sbuffer[p++];
  };
}

/// Returns a iterable of 32-bit integers generated from the [sink].
@pragma('vm:prefer-inline')
NextIntFunction _hashGenerator(
  HashDigestSink sink, [
  int? seed,
]) {
  final n = sink.hashLength >>> 2;
  int p = n; // to ensure seed does not go into output
  var input32 = Uint32List(n);
  var input = Uint8List.view(input32.buffer);
  _seedList(input32, seed);
  return () {
    if (p == n) {
      p = 0;
      sink.reset();
      sink.add(input);
      input = sink.$finalize();
      input32 = Uint32List.view(input.buffer);
    }
    return input32[p++];
  };
}
