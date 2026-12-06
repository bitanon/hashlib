import 'dart:typed_data';

// Shared inputs and helpers of the integration test.
//
// This package is a plain Dart application that depends on hashlib the way a
// user's project does. It proves that every public feature resolves,
// compiles and runs: each call must finish without throwing and return
// output of the right shape. Correctness is the job of the unit tests in
// ../test, so no published vectors are checked here.

const text = 'Happy Hashing!';
const key = 'password';
const salt = 'some salt';

final pw = key.codeUnits;
final iv = salt.codeUnits;

/// 337 bytes: several blocks of every block size, ending in a partial block.
final data = Uint8List.fromList(
  List<int>.generate(337, (i) => (i * 167 + 13) & 0xFF),
);

final failures = <String>[];
int _checks = 0;

/// Number of checks run so far.
int get checkCount => _checks;

void section(String title) {
  print('');
  print('---------- $title ----------');
}

/// Runs [body], prints its result, and records a failure if it throws.
T? run<T>(String label, T Function() body) {
  _checks++;
  try {
    final value = body();
    print('$label => $value');
    return value;
  } catch (e, s) {
    print('$label => THREW $e\n$s');
    failures.add(label);
    return null;
  }
}

/// Async [run].
Future<T?> runAsync<T>(String label, Future<T> Function() body) async {
  _checks++;
  try {
    final value = await body();
    print('$label => $value');
    return value;
  } catch (e, s) {
    print('$label => THREW $e\n$s');
    failures.add(label);
    return null;
  }
}

/// Records a failure unless [actual] equals [expected].
void check(String label, Object? actual, Object? expected) {
  _checks++;
  final ok = actual == expected;
  print('$label => $actual${ok ? '' : '  [MISMATCH: expected $expected]'}');
  if (!ok) failures.add(label);
}

/// Records a failure unless [body] throws a [T].
void checkThrows<T extends Object>(String label, void Function() body) {
  _checks++;
  try {
    body();
  } on T catch (e) {
    print('$label => throws ${e.runtimeType}');
    return;
  } catch (e) {
    print('$label => threw ${e.runtimeType}  [MISMATCH: expected $T]');
    failures.add(label);
    return;
  }
  print('$label => returned  [MISMATCH: expected $T]');
  failures.add(label);
}
