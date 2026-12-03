import 'src/block_hashes.dart';
import 'src/checksums.dart';
import 'src/codecs.dart';
import 'src/common.dart';
import 'src/digest_formats.dart';
import 'src/key_derivation.dart';
import 'src/macs.dart';
import 'src/otp.dart';
import 'src/random_uuid.dart';
import 'src/rapidhash.dart';
import 'src/seeded_hashes.dart';
import 'src/streaming.dart';

// A public-API smoke test: every algorithm and entry point is called the way
// a package user would call it. Values that depend on the clock or on a random
// source are printed; everything else is checked against a published vector
// or against another path through the API, and the run throws at the end if
// any check failed.

Future<void> main() async {
  show('text', text);
  show('key', key);
  show('salt', salt);

  checksums();
  blockHashes();
  digestFormats();
  await streaming();
  seededHashes();
  rapidhashApi();
  macs();
  keyDerivation();
  otp();
  randomAndUuid();
  codecs();

  print('');
  if (failures.isNotEmpty) {
    throw StateError('${failures.length} checks failed: $failures');
  }
  print('All checks passed.');
}
