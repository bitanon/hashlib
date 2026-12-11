// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Helpers shared by the tests.

import 'dart:typed_data';

import 'package:hashlib/random.dart' show randomBytes;
import 'package:test/test.dart';

/// The same [bytes] in every list type an algorithm can get: a `Uint8List`,
/// views into a larger buffer at offsets 1 to 7, a growable `List<int>`, a
/// fixed-length one and an unmodifiable one. Keyed by a name for the
/// failure message.
Map<String, List<int>> inputTypes(List<int> bytes) {
  return {
    'Uint8List': Uint8List.fromList(bytes),
    for (int offset = 1; offset < 8; offset++)
      'view at offset $offset': Uint8List.view(
          (Uint8List(bytes.length + 16)..setAll(offset, bytes)).buffer,
          offset,
          bytes.length),
    'List<int>': List<int>.of(bytes),
    'fixed-length List<int>': List<int>.of(bytes, growable: false),
    'unmodifiable List<int>': List<int>.unmodifiable(bytes),
  };
}

/// Checks that [convert] gives the same result for every list type of the
/// same random bytes (see [inputTypes]), for every length up to
/// [maxLength]: past one block of every algorithm here.
void expectInputTypesAgree(
  Object? Function(List<int> input) convert, {
  int maxLength = 300,
  int step = 7,
}) {
  for (int n = 0; n <= maxLength; n += n < 20 ? 1 : step) {
    final bytes = randomBytes(n);
    final expected = convert(Uint8List.fromList(bytes));
    inputTypes(bytes).forEach((type, input) {
      expect(convert(input), expected, reason: '$type of length $n');
    });
  }
}

/// Matches a call that throws a [T] whose `toString()` matches [message], a
/// [String] or a [Matcher]. Check the message, not only the type: another
/// check that throws the same type would pass a type-only test.
Matcher throwsWith<T>(Object message) =>
    throwsA(isA<T>().having((e) => '$e', 'toString()', message));
