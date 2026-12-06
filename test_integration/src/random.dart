import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/random.dart';

import 'harness.dart';

void randomApi() {
  section('Random');
  run('randomBytes', () => toHex(randomBytes(16)));
  run('randomNumbers', () => randomNumbers(4));
  run('randomString', () => randomString(24, lower: true, numeric: true));
  run('randomString whitelist/blacklist',
      () => randomString(16, whitelist: 'abcdef'.codeUnits, blacklist: [0x61]));
  final buffer = Uint8List(32);
  fillRandom(buffer.buffer, start: 8, length: 16);
  check('fillRandom range', buffer.sublist(0, 8).every((b) => b == 0), true);
  final numbers = List<int>.filled(8, -1);
  fillNumbers(numbers, start: 2, length: 4);
  check(
      'fillNumbers range',
      [numbers[0], numbers[1], numbers[6], numbers[7]].join(','),
      '-1,-1,-1,-1');

  for (final rng in RNG.values) {
    final random = HashlibRandom(rng, seed: 42);
    run('HashlibRandom ${rng.name}', () {
      final values = [
        random.nextInt(),
        random.nextWord(),
        random.nextByte(),
        random.nextBool(),
        random.nextDouble(),
        random.nextBetween(1, 6),
        toHex(random.nextBytes(4)),
        random.nextNumbers(2),
        random.nextString(8, upper: true),
      ];
      final b = Uint8List(4);
      random.fill(b.buffer, 1, 2);
      return [...values, b];
    });
    check('${rng.name} randomBytes', randomBytes(8, generator: rng).length, 8);
  }

  // seeded generators repeat; the secure one ignores the seed
  for (final rng in RNG.values.where((r) => r != RNG.secure)) {
    final a = HashlibRandom(rng, seed: 7).nextNumbers(4).join();
    final b = HashlibRandom(rng, seed: 7).nextNumbers(4).join();
    if (a != b) check('${rng.name} seeded repeats', a, b);
  }
  run('HashlibRandom.secure', () => HashlibRandom.secure().nextInt());
  var counter = 0;
  final custom = HashlibRandom.custom(() => counter++);
  check('HashlibRandom.custom', [custom.nextInt(), custom.nextInt()].join(','),
      '0,1');
  run('RNG.build', () => RNG.xxh64.build(1)());
  var inRange = 0;
  final dice = HashlibRandom.secure();
  for (int i = 0; i < 1000; i++) {
    final d = dice.nextBetween(1, 6);
    if (d >= 1 && d <= 6) inRange++;
  }
  check('nextBetween stays in range', inRange, 1000);
  checkThrows<StateError>('nextString empty set',
      () => randomString(4, whitelist: [], lower: false));
}

void uuidApi() {
  section('UUID');
  final shape = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-([0-9a-f])[0-9a-f]{3}-'
      r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
  final ids = <int, String Function()>{
    1: () => uuid.v1(),
    3: () => uuid.v3(),
    4: () => uuid.v4(),
    5: () => uuid.v5(),
    6: () => uuid.v6(),
    7: () => uuid.v7(),
    8: () => uuid.v8(),
  };
  ids.forEach((version, make) {
    final id = run('UUIDv$version', make);
    final m = id == null ? null : shape.firstMatch(id);
    if (m?.group(1) != '$version') {
      check('UUIDv$version shape', id, 'v$version');
    }
  });
  final when = DateTime.utc(2026, 1, 2, 3, 4, 5);
  run('v1 options',
      () => uuid.v1(utc: when, node: 0x123456789abc, clockSeq: 7));
  run('v6 options',
      () => uuid.v6(utc: when, node: 0x123456789abc, clockSeq: 7));
  run('v7 options', () => uuid.v7(utc: when));
  run('v8 nonce', () => uuid.v8(nonce: Uint8List.fromList(List.filled(16, 1))));
  for (final ns in Namespace.values) {
    final a = uuid.v5(namespace: ns.value, name: 'example.com');
    if (a != uuid.v5(namespace: ns.value, name: 'example.com')) {
      check('v5 ${ns.name} is deterministic', false, true);
    }
    run('v3/v5 ${ns.name}',
        () => '${uuid.v3(namespace: ns.value, name: 'x')} $a');
  }
  run('Namespace.time', () => Namespace.time);
  final first = uuid.v7();
  final later =
      uuid.v7(utc: DateTime.now().toUtc().add(const Duration(seconds: 1)));
  check('v7 sorts by time', first.compareTo(later) < 0, true);
  check(
      'v4 is unique', {for (int i = 0; i < 1000; i++) uuid.v4()}.length, 1000);
}
