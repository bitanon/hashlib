import 'dart:typed_data';

// Shared inputs and the print/check helpers of the integration test.

const text = 'Happy Hashing!';
const key = 'password';
const salt = 'some salt';

final pw = key.codeUnits;
final iv = salt.codeUnits;

/// 337 bytes: three 112-byte Rapidhash blocks plus one, several blocks of
/// every 64- and 128-byte hash, and a partial block at the end.
final data = Uint8List.fromList(
  List<int>.generate(337, (i) => (i * 167 + 13) & 0xFF),
);

final failures = <String>[];

void show(String label, Object? value) => print('$label => $value');

/// Prints [actual] and records a failure unless it equals [expected].
void check(String label, Object? actual, Object? expected) {
  final ok = actual == expected;
  print('$label => $actual${ok ? '' : '  [MISMATCH: expected $expected]'}');
  if (!ok) failures.add(label);
}

void section(String title) {
  print('');
  print('---------- $title ----------');
}
