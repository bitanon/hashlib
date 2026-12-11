// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:typed_data';

import 'package:convertlib/convertlib.dart';
import 'package:hashlib/src/core/hash_digest.dart';
import 'package:hashlib/src/random.dart';

const int _slices = 4;
const int _minParallelism = 1;
const int _maxParallelism = 0x7FFF;
const int _minDigestSize = 4;
const int _maxDigestSize = 0x3FFFFFF;
const int _minIterations = 1;
const int _maxIterations = 0x3FFFFFF;
const int _maxMemory = 0x3FFFFFF;
const int _minSaltSize = 8;
const int _maxSaltSize = 0x3FFFFFF;
const int _minKeySize = 1;
const int _maxKeySize = 0x3FFFFFF;
const int _minAD = 1;
const int _maxAD = 0x3FFFFFF;
const int _defaultHashLength = 32;

/// The Argon2 types
enum Argon2Type {
  /// Data-dependent memory access: fastest, but open to side channels.
  argon2d._('argon2d'),

  /// Data-independent memory access: resists side channels.
  argon2i._('argon2i'),

  /// A hybrid of [argon2i] and [argon2d]; the recommended type.
  argon2id._('argon2id');

  /// Name of this type
  final String name;

  const Argon2Type._(this.name);

  /// Gets the type from string name
  static Argon2Type fromName(String name) => switch (name) {
        'argon2d' => Argon2Type.argon2d,
        'argon2i' => Argon2Type.argon2i,
        'argon2id' => Argon2Type.argon2id,
        _ => throw ArgumentError('Unknown type'),
      };
}

/// The Argon2 versions
enum Argon2Version {
  /// Version 1.0 (`0x10`).
  v10._(0x10),

  /// Version 1.3 (`0x13`), the current one.
  v13._(0x13);

  /// The version value
  final int value;

  const Argon2Version._(this.value);

  /// Gets the version from integer value
  static Argon2Version fromValue(int value) => switch (value) {
        0x10 => Argon2Version.v10,
        0x13 => Argon2Version.v13,
        _ => throw ArgumentError('Unknown version'),
      };
}

/// The HashDigest for Argon2 with [Argon2Context]
final class Argon2HashDigest extends HashDigest {
  /// The Argon2 configuration that produced this digest.
  final Argon2Context ctx;

  /// Creates an [Argon2HashDigest] from the [ctx] and the raw output [bytes].
  const Argon2HashDigest(this.ctx, super.bytes);

  @override
  String toString() => encoded();

  /// Gets the PHC-compliant string for this [Argon2HashDigest]
  String encoded() => ctx.toEncoded(bytes);
}

/// The configuration used by the **Argon2** algorithm
final class Argon2Context {
  /// Argon2 Hash Type
  final Argon2Type type;

  /// The current version is 0x13 (decimal: 19)
  final Argon2Version version;

  /// Degree of parallelism (i.e. number of threads)
  final int lanes;

  /// Desired number of returned bytes
  final int hashLength;

  /// Amount of memory (in kibibytes) to use
  final int memorySizeKB;

  /// Number of iterations to perform
  final int passes;

  /// Salt (16 bytes recommended for password hashing)
  final List<int> salt;

  /// Optional key
  final List<int>? key;

  /// Optional arbitrary additional data
  final List<int>? personalization;

  /// Number of slices per column
  final int slices;

  /// The start index of the second half of the slices
  final int midSlice;

  /// Number of segments per lane
  final int segments;

  /// Total number of columns per lane
  final int columns;

  /// Total number of memory blocks (1024 bytes each)
  final int blocks;

  const Argon2Context._({
    required this.salt,
    required this.version,
    required this.type,
    required this.hashLength,
    required this.passes,
    required this.lanes,
    required this.memorySizeKB,
    required this.slices,
    required this.segments,
    required this.columns,
    required this.blocks,
    required this.key,
    required this.personalization,
  }) : midSlice = slices ~/ 2;

  /// Creates a context for Argon2 password hashing
  ///
  /// Required Parameters:
  /// - [iterations] Number of iterations to perform.
  /// - [parallelism] Degree of parallelism (i.e. number of threads).
  /// - [memorySizeKB] Amount of memory (in kibibytes) to use.
  ///
  /// Optional Parameters:
  /// - [salt] Salt (16 bytes recommended for password hashing). If absent, a
  ///   64 bytes random salt is generated.
  /// - [hashLength] Desired number of returned bytes. Default: 32.
  /// - [key] Additional key.
  /// - [personalization] Arbitrary additional data.
  /// - [version] Algorithm version; Default: `Argon2Version.v13`,
  /// - [type] Argon2 type; Default: `Argon2Type.argon2id`.
  factory Argon2Context({
    required int iterations,
    required int parallelism,
    required int memorySizeKB,
    List<int>? key,
    List<int>? salt,
    List<int>? personalization,
    int? hashLength,
    Argon2Version version = Argon2Version.v13,
    Argon2Type type = Argon2Type.argon2id,
  }) {
    hashLength ??= _defaultHashLength;
    if (hashLength < _minDigestSize) {
      throw ArgumentError('The tag length must be at least $_minDigestSize');
    }
    if (hashLength > _maxDigestSize) {
      throw ArgumentError('The tag length must be at most $_maxDigestSize');
    }
    if (parallelism < _minParallelism) {
      throw ArgumentError('The parallelism must be at least $_minParallelism');
    }
    if (parallelism > _maxParallelism) {
      throw ArgumentError('The parallelism must be at most $_maxParallelism');
    }
    if (iterations < _minIterations) {
      throw ArgumentError('The iterations must be at least $_minIterations');
    }
    if (iterations > _maxIterations) {
      throw ArgumentError('The iterations must be at most $_maxIterations');
    }
    if (memorySizeKB < (parallelism << 3)) {
      throw ArgumentError('The memory size must be at least 8 * parallelism');
    }
    if (memorySizeKB > _maxMemory) {
      throw ArgumentError('The memorySizeKB must be at most $_maxMemory');
    }
    salt ??= randomBytes(64);
    if (salt.length < _minSaltSize) {
      throw ArgumentError('The salt must be at least $_minSaltSize bytes long');
    }
    if (salt.length > _maxSaltSize) {
      throw ArgumentError('The salt must be at most $_maxSaltSize bytes long');
    }
    if (key != null) {
      if (key.length < _minKeySize) {
        throw ArgumentError('The key must be at least $_minKeySize bytes long');
      }
      if (key.length > _maxKeySize) {
        throw ArgumentError('The key must be at most $_maxKeySize bytes long');
      }
    }
    if (personalization != null) {
      if (personalization.length < _minAD) {
        throw ArgumentError('The extra data must be at least $_minAD bytes');
      }
      if (personalization.length > _maxAD) {
        throw ArgumentError('The extra data must be at most $_maxAD');
      }
    }

    int segments = memorySizeKB ~/ (_slices * parallelism);
    int columns = _slices * segments;
    int blocks = parallelism * _slices * segments;

    return Argon2Context._(
      salt: salt,
      version: version,
      type: type,
      hashLength: hashLength,
      passes: iterations,
      slices: _slices,
      lanes: parallelism,
      memorySizeKB: memorySizeKB,
      columns: columns,
      segments: segments,
      blocks: blocks,
      key: key,
      personalization: personalization,
    );
  }

  /// Creates an [Argon2Context] instance from an encoded PHC-compliant string.
  ///
  /// The encoded string may look like this:
  /// `$argon2i$v=19$m=16,t=2,p=1$c29tZSBzYWx0$u1eU6mZFG4/OOoTdAtM5SQ`
  ///
  /// If the string has no `$v=` part, the version is 1.0 (`0x10`), as in the
  /// Argon2 reference implementation.
  ///
  /// The encoded parameters set the memory and time spent. To bound them for
  /// a hash you did not make, pass [maxMemoryKB], [maxIterations] or
  /// [maxParallelism]; `null` sets no limit.
  ///
  /// Throws:
  /// - [FormatException] if `m`, `t` or `p` is above its limit.
  factory Argon2Context.fromEncoded(
    CryptData data, {
    List<int>? key,
    List<int>? personalization,
    int? maxMemoryKB,
    int? maxIterations,
    int? maxParallelism,
  }) {
    var type = Argon2Type.fromName(data.id);
    // A string without `$v=` is version 1.0, as in the reference decoder.
    var version = data.version == null
        ? Argon2Version.v10
        : Argon2Version.fromValue(int.tryParse(data.version!) ?? 0);
    if (data.params == null) {
      throw ArgumentError('No parameters');
    }
    var m = data.params!['m'];
    if (m == null) {
      throw ArgumentError('Missing parameter: m');
    }
    var t = data.params!['t'];
    if (t == null) {
      throw ArgumentError('Missing parameter: t');
    }
    var p = data.params!['p'];
    if (p == null) {
      throw ArgumentError('Missing parameter: p');
    }
    final memorySizeKB = int.parse(m);
    final iterations = int.parse(t);
    final parallelism = int.parse(p);
    if (maxMemoryKB != null && memorySizeKB > maxMemoryKB) {
      throw FormatException('m=$memorySizeKB is above limit: $maxMemoryKB');
    }
    if (maxIterations != null && iterations > maxIterations) {
      throw FormatException('t=$iterations is above limit: $maxIterations');
    }
    if (maxParallelism != null && parallelism > maxParallelism) {
      throw FormatException('p=$parallelism is above limit: $maxParallelism');
    }
    return Argon2Context(
      type: type,
      version: version,
      iterations: iterations,
      parallelism: parallelism,
      memorySizeKB: memorySizeKB,
      salt: data.saltBytes(),
      hashLength: data.hashBytes()?.lengthInBytes,
      key: key,
      personalization: personalization,
    );
  }

  /// Gets the PHC-compliant string for this [Argon2HashDigest]
  String toEncoded(Uint8List hashBytes) {
    return toCrypt(
      CryptDataBuilder(type.name)
          .version('${version.value}')
          .param('m', memorySizeKB)
          .param('t', passes)
          .param('p', lanes)
          .saltBytes(salt)
          .hashBytes(hashBytes)
          .build(),
    );
  }
}
