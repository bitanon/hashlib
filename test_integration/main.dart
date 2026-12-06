import 'src/codecs.dart';
import 'src/digest.dart';
import 'src/extending.dart';
import 'src/harness.dart';
import 'src/hashes/blake.dart';
import 'src/hashes/checksums.dart';
import 'src/hashes/fast.dart';
import 'src/hashes/md_sha.dart';
import 'src/hashes/others.dart';
import 'src/hashes/sha3.dart';
import 'src/kdfs.dart';
import 'src/macs.dart';
import 'src/otp.dart';
import 'src/random.dart';
import 'src/scenarios.dart';
import 'src/streams.dart';

// Integration test: a plain Dart application that depends on hashlib like a
// user's project does, and runs every public feature of
// package:hashlib/hashlib.dart and package:hashlib/random.dart. It proves the
// package resolves, compiles and works; it does not prove the algorithms
// correct (the unit tests in ../test do). The run throws at the end if any
// call threw or returned output of the wrong shape.
//
//   dart pub get && dart run main.dart

Future<void> main() async {
  final watch = Stopwatch()..start();

  // features, in README order
  mdAndSha();
  sha3AndKeccak();
  blake();
  otherHashes();
  fastHashes();
  checksums();
  macs();
  keyDerivation();
  await otp();
  digestFormats();
  await streams();
  randomApi();
  uuidApi();
  codecs();

  // how applications combine and extend them
  await scenarios();
  await extending();

  print('');
  print('$checkCount checks in ${watch.elapsedMilliseconds} ms');
  if (failures.isNotEmpty) {
    throw StateError('${failures.length} checks failed: $failures');
  }
  print('All checks passed.');
}
