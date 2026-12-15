import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';

import 'harness.dart';

Future<void> otp() async {
  section('One-time passwords');
  final secret = '12345678901234567890'.codeUnits;

  for (final algo in <BlockHashBase>[sha1, sha256, sha512, ripemd160]) {
    for (final digits in [4, 6, 8, 10]) {
      final hotp = HOTP(secret,
          counter: Uint8List(8)..[7] = 9, algo: algo, digits: digits);
      final code =
          run('HOTP ${hotp.name} $digits digits', () => hotp.valueString());
      if (code != null && code.length != digits) {
        check('HOTP ${hotp.name} code length', code.length, digits);
      }
    }
  }
  checkThrows<ArgumentError>('HOTP with MD5 (16-byte digest)',
      () => HOTP(secret, counter: Uint8List(8), algo: md5));
  checkThrows<ArgumentError>(
      'TOTP period under 1 ms', () => TOTP(secret, period: Duration.zero));
  final hotp = HOTP(secret,
      counter: Uint8List(8), label: 'alice@example.com', issuer: 'ACME Co');
  run('HOTP uri', () => hotp.uri);
  run(
      'HOTP fields',
      () => [
            hotp.name,
            hotp.algo.name,
            hotp.digits,
            hotp.label,
            hotp.issuer,
            hotp.secret.length,
            hotp.counter.length
          ]);
  run(r'HOTP $uri', () => hotp.$uri('hotp', 'counter', '7'));
  check('HOTP value/valueString', hotp.value().toString().padLeft(6, '0'),
      hotp.valueString());

  final totp =
      TOTP(secret, algo: sha256, digits: 8, label: 'bob', issuer: 'ACME Co');
  final now = run('TOTP', () => totp.value());
  if (now != null) check('TOTP verify', totp.verify(now), true);
  check('TOTP verify wrong', totp.verify(12345678, window: 0), false);
  run('TOTP uri', () => totp.uri);
  run('TOTP fields', () => [totp.period, totp.currentTime > 0]);
  totp.adjustClock(-totp.period.inMilliseconds);
  run('TOTP adjustClock: previous code', () => totp.valueString());
  totp.adjustClock(0);
  final at = DateTime.now().toUtc().add(totp.period);
  final next = run('TOTP at an explicit time', () => totp.valueAt(at));
  final nextString =
      run('TOTP string at an explicit time', () => totp.valueStringAt(at));
  if (next != null) {
    check('TOTP valueAt/valueStringAt',
        next.toString().padLeft(totp.digits, '0'), nextString);
  }
  totp.dispose();

  // codes arrive on the stream at every period boundary
  final fast = TOTP(secret, period: const Duration(seconds: 1));
  await runAsync('TOTP stream',
      () => fast.stream.first.timeout(const Duration(seconds: 3)));
  await runAsync('TOTP streamString',
      () => fast.streamString.first.timeout(const Duration(seconds: 3)));

  // dispose zeroes the copies of the secret and closes the stream
  final done = fast.stream.length;
  fast.dispose();
  await runAsync('TOTP dispose closes the stream', () => done);
  checkThrows<StateError>('TOTP after dispose', () => fast.verify(0));
  hotp.dispose();
  checkThrows<StateError>('HOTP after dispose', () => hotp.value());
}
