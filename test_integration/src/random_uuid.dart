import 'package:hashlib/codecs.dart';
import 'package:hashlib/random.dart';

import 'common.dart';

void randomAndUuid() {
  section('Random and UUID');
  show('randomBytes', toHex(randomBytes(16)));
  show('randomNumbers', randomNumbers(4));
  show('randomString',
      randomString(16, lower: true, upper: true, numeric: true));
  for (final rng in RNG.values) {
    final random = HashlibRandom(rng, seed: 42);
    show('HashlibRandom ${rng.name}',
        '${random.nextInt()} ${random.nextBetween(1, 6)} ${random.nextDouble()}');
  }
  show('UUIDv1', uuid.v1());
  show('UUIDv3', uuid.v3());
  show('UUIDv4', uuid.v4());
  show('UUIDv5', uuid.v5());
  show('UUIDv6', uuid.v6());
  show('UUIDv7', uuid.v7());
  show('UUIDv8', uuid.v8());
  check('randomBytes length', randomBytes(24).length, 24);
  final v4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
  check('UUIDv4 format', v4.hasMatch(uuid.v4()), true);
  check('seeded RNG repeats', HashlibRandom(RNG.xxh64, seed: 7).nextInt(),
      HashlibRandom(RNG.xxh64, seed: 7).nextInt());
}
