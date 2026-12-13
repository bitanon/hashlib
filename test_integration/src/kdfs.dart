import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';

import 'harness.dart';

void keyDerivation() {
  section('Key derivation');
  argon2();
  bcryptApi();
  pbkdf2Api();
  scryptApi();
  hkdfApi();
}

/// Runs [kdf] and checks [KeyDerivatorBase]'s helpers on the result.
void kdfApi(String label, KeyDerivatorBase kdf) {
  final derived = run(label, () => kdf.convert(pw));
  if (derived == null) return;
  final ok = derived.length == kdf.derivedKeyLength &&
      kdf.hex(pw) == derived.hex() &&
      kdf.string(key).hex() == derived.hex() &&
      kdf.verify(derived.bytes, pw) &&
      !kdf.verify(derived.bytes, iv);
  if (!ok) check('$label helpers', ok, true);
}

void argon2() {
  const test = Argon2Security.test;
  final digests = <String, Argon2HashDigest Function()>{
    'argon2id': () => argon2id(pw, iv, security: test),
    'argon2i': () => argon2i(pw, iv, security: test),
    'argon2d': () => argon2d(pw, iv, security: test),
    'argon2id key+personalization': () => argon2id(pw, iv,
        hashLength: 48, key: [1, 2], personalization: [3], security: test),
  };
  digests.forEach((name, make) {
    final digest = run(name, () => make().encoded());
    // a secret key is not part of the PHC string, so only keyless verify
    if (digest != null && !name.contains('key')) {
      check('$name argon2Verify', argon2Verify(digest, pw), true);
    }
  });

  for (final type in Argon2Type.values) {
    for (final version in Argon2Version.values) {
      kdfApi(
          'Argon2 ${type.name} v${version.value.toRadixString(16)}',
          Argon2(
            type: type,
            version: version,
            parallelism: 2,
            memorySizeKB: 16,
            iterations: 1,
            hashLength: 24,
            salt: iv,
          ));
    }
  }
  kdfApi('Argon2.fromSecurity', Argon2.fromSecurity(test, salt: iv));
  final encoded = argon2id(pw, iv, security: test).encoded();
  final fromEncoded = Argon2.fromEncoded(fromCrypt(encoded));
  check('Argon2.fromEncoded', fromEncoded.encode(pw), encoded);
  run('Argon2 fields', () {
    final a = fromEncoded;
    return [
      a.name,
      a.type,
      a.version,
      a.iterations,
      a.memorySizeKB,
      a.parallelism,
      a.hashLength,
      a.salt.length,
      a.key,
      a.personalization
    ];
  });
  final ctx = Argon2Context.fromEncoded(fromCrypt(encoded));
  run(
      'Argon2Context',
      () => [
            ctx.type,
            ctx.version,
            ctx.passes,
            ctx.lanes,
            ctx.slices,
            ctx.segments,
            ctx.columns,
            ctx.midSlice,
            ctx.blocks,
            ctx.memorySizeKB,
            ctx.hashLength,
            ctx.salt.length,
            ctx.key,
            ctx.personalization
          ]);
  check(
      'Argon2Context.toEncoded',
      Argon2Context(iterations: 1, parallelism: 1, memorySizeKB: 8, salt: iv)
          .toEncoded(fromHex('00ff'))
          .startsWith(r'$argon2id$v=19$'),
      true);
  final digest = argon2id(pw, iv, security: test);
  check('Argon2HashDigest', '$digest', digest.encoded());
  check('Argon2HashDigest.ctx', digest.ctx.type, Argon2Type.argon2id);

  const presets = [
    Argon2Security.test,
    Argon2Security.little,
    Argon2Security.moderate,
    Argon2Security.good,
    Argon2Security.strong,
    Argon2Security.owasp,
    Argon2Security.owasp2,
    Argon2Security.owasp3,
    Argon2Security.owasp4,
    Argon2Security.owasp5,
  ];
  run(
      'Argon2Security presets',
      () => [for (final p in presets) '${p.name}(m=${p.m} t=${p.t} p=${p.p})']
          .join(' '));
  run('Argon2Security custom', () {
    const s = Argon2Security('custom',
        m: 8, t: 1, p: 1, type: Argon2Type.argon2i, version: Argon2Version.v10);
    return argon2i(pw, iv, security: s).encoded();
  });
  check('Argon2Type.fromName', Argon2Type.fromName('argon2d'),
      Argon2Type.argon2d);
  check('Argon2Version.fromValue', Argon2Version.fromValue(0x13),
      Argon2Version.v13);
  checkThrows<ArgumentError>(
      'Argon2Type.fromName bad', () => Argon2Type.fromName('argon3'));
  check(
      'argon2Verify limits',
      argon2Verify(encoded, pw,
          maxMemoryKB: test.m, maxIterations: test.t, maxParallelism: test.p),
      true);
  checkThrows<FormatException>('argon2Verify over maxMemoryKB',
      () => argon2Verify(encoded, pw, maxMemoryKB: test.m - 1));
  checkThrows<FormatException>('Argon2.fromEncoded over maxIterations',
      () => Argon2.fromEncoded(fromCrypt(encoded), maxIterations: test.t - 1));
  checkThrows<FormatException>(
      'Argon2Context.fromEncoded over maxParallelism',
      () => Argon2Context.fromEncoded(fromCrypt(encoded),
          maxParallelism: test.p - 1));

  // dispose zeroes the copy of the key; then the key cannot be used
  final keyed = Argon2.fromSecurity(test, salt: iv, key: [1, 2])..dispose();
  checkThrows<StateError>('Argon2 dispose', () => keyed.convert(pw));
  final keyedCtx = Argon2Context(
      iterations: 1, parallelism: 1, memorySizeKB: 8, salt: iv, key: [1, 2])
    ..dispose();
  checkThrows<StateError>('Argon2Context dispose', () => keyedCtx.key);
}

void bcryptApi() {
  const little = BcryptSecurity.little;
  final salt = run('bcryptSalt', () => bcryptSalt(security: little));
  if (salt == null) return;
  final hashed = run('bcrypt', () => bcrypt(pw, salt));
  if (hashed != null) {
    check('bcryptVerify', bcryptVerify(hashed, pw), true);
    check('bcryptVerify wrong', bcryptVerify(hashed, iv), false);
  }
  for (final version in BcryptVersion.values) {
    final digest = run('bcryptDigest ${version.name}',
        () => bcryptDigest(pw, version: version, nb: 4).encoded());
    if (digest != null) {
      check('bcryptVerify ${version.name}', bcryptVerify(digest, pw), true);
    }
  }
  final digest = bcryptDigest(pw, salt: List.filled(16, 1), security: little);
  check('BcryptHashDigest', '$digest', digest.encoded());
  check('BcryptHashDigest.ctx', digest.ctx.cost, little.nb);

  kdfApi('Bcrypt', Bcrypt(cost: 4, salt: List.filled(16, 1)));
  kdfApi('Bcrypt.fromSecurity',
      Bcrypt.fromSecurity(little, version: BcryptVersion.$2y));
  kdfApi('Bcrypt.fromEncoded', Bcrypt.fromEncoded(fromCrypt(digest.encoded())));
  final ctx = BcryptContext(cost: 4, salt: List.filled(16, 1));
  run(
      'BcryptContext',
      () => [
            ctx.version,
            ctx.cost,
            ctx.salt.length,
            ctx.makePassword(pw).length,
            ctx.toEncoded()
          ]);
  check('BcryptContext.fromEncoded',
      BcryptContext.fromEncoded(fromCrypt(digest.encoded())).cost, little.nb);

  const presets = [
    BcryptSecurity.test,
    BcryptSecurity.little,
    BcryptSecurity.moderate,
    BcryptSecurity.good,
    BcryptSecurity.strong,
    BcryptSecurity.owasp,
  ];
  run('BcryptSecurity presets',
      () => [for (final p in presets) '${p.name}(nb=${p.nb})'].join(' '));
  run('BcryptSecurity custom',
      () => bcryptSalt(security: const BcryptSecurity('custom', nb: 5)));
  check('BcryptVersion.fromName', BcryptVersion.fromName('2y'),
      BcryptVersion.$2y);
  checkThrows<FormatException>(
      'bcryptVerify bad hash', () => bcryptVerify(r'$2b$04$short', pw));
  final low = bcrypt(pw, bcryptSalt(nb: 4));
  check('bcryptVerify maxCost', bcryptVerify(low, pw, maxCost: 4), true);
  checkThrows<FormatException>(
      'bcryptVerify over maxCost', () => bcryptVerify(low, pw, maxCost: 3));
  checkThrows<FormatException>('Bcrypt.fromEncoded over maxCost',
      () => Bcrypt.fromEncoded(fromCrypt(low), maxCost: 3));
  checkThrows<FormatException>('BcryptContext.fromEncoded over maxCost',
      () => BcryptContext.fromEncoded(fromCrypt(low), maxCost: 3));
}

void pbkdf2Api() {
  run('pbkdf2', () => pbkdf2(pw, iv, 100, 32).hex());
  kdfApi('PBKDF2', PBKDF2(sha256.hmac, 100, salt: iv, keyLength: 32));
  kdfApi('PBKDF2.fromSecurity',
      PBKDF2.fromSecurity(PBKDF2Security.test, salt: iv));
  kdfApi(
      'PBKDF2.fromSecurity overrides',
      PBKDF2.fromSecurity(PBKDF2Security.test,
          salt: iv, mac: sha1.hmac, iterations: 3, keyLength: 20));
  kdfApi('BlockHashBase.pbkdf2', sha512.pbkdf2(iv, iterations: 10));
  kdfApi('MACHash.pbkdf2', blake2b256.mac.pbkdf2(iv, iterations: 10));
  final kdf = PBKDF2(sha1.hmac, 10, salt: iv, keyLength: 20);
  run(
      'PBKDF2 fields',
      () => [
            kdf.name,
            kdf.algo.name,
            kdf.iterations,
            kdf.salt.length,
            kdf.derivedKeyLength
          ]);

  const presets = [
    PBKDF2Security.test,
    PBKDF2Security.little,
    PBKDF2Security.moderate,
    PBKDF2Security.good,
    PBKDF2Security.strong,
    PBKDF2Security.owasp,
    PBKDF2Security.owasp2,
    PBKDF2Security.owasp3,
  ];
  run(
      'PBKDF2Security presets',
      () => [
            for (final p in presets)
              '${p.name}(c=${p.c} dklen=${p.dklen} '
                  '${p.mac.name})'
          ].join(' '));
  run('PBKDF2Security custom', () {
    final s = PBKDF2Security('custom', c: 2, mac: sha256.hmac, dklen: 16);
    return PBKDF2.fromSecurity(s, salt: iv).hex(pw);
  });
}

void scryptApi() {
  run('scrypt', () => scrypt(pw, iv, N: 16, r: 1, p: 1, dklen: 32).hex());
  run('scrypt r and p defaults', () => scrypt(pw, iv, N: 16).hex());
  kdfApi(
      'Scrypt',
      Scrypt(
          salt: iv,
          cost: 16,
          blockSize: 2,
          parallelism: 2,
          derivedKeyLength: 32));
  final kdf =
      Scrypt.fromSecurity(ScryptSecurity.test, salt: iv, derivedKeyLength: 16);
  kdfApi('Scrypt.fromSecurity', kdf);
  run(
      'Scrypt fields',
      () => [
            kdf.name,
            kdf.cost,
            kdf.blockSize,
            kdf.parallelism,
            kdf.salt.length,
            kdf.derivedKeyLength
          ]);

  const presets = [
    ScryptSecurity.test,
    ScryptSecurity.little,
    ScryptSecurity.moderate,
    ScryptSecurity.good,
    ScryptSecurity.strong,
    ScryptSecurity.owasp,
    ScryptSecurity.owasp2,
    ScryptSecurity.owasp3,
    ScryptSecurity.owasp4,
    ScryptSecurity.owasp5,
  ];
  run(
      'ScryptSecurity presets',
      () => [for (final p in presets) '${p.name}(N=${p.N} r=${p.r} p=${p.p})']
          .join(' '));
  run('ScryptSecurity custom', () {
    const s = ScryptSecurity('custom', N: 8, r: 1, p: 1);
    return Scrypt.fromSecurity(s, salt: iv).hex(pw);
  });
  checkThrows<ArgumentError>('Scrypt cost 1', () => Scrypt(cost: 1));
}

void hkdfApi() {
  run('hkdf', () => hkdf(pw, salt: iv, info: [1], keyLength: 42).hex());
  final kdf = HKDF(sha256.hmac, salt: iv, info: [1, 2], keyLength: 42);
  kdfApi('HKDF', kdf);
  kdfApi('BlockHashBase.hkdf', sha512.hkdf(salt: iv, keyLength: 32));
  kdfApi('MACHash.hkdf', blake2b256.mac.hkdf(salt: iv, keyLength: 16));
  final prk = run('HKDF.extract', () => kdf.extract(pw));
  if (prk != null) {
    check('HKDF.expand', kdf.expand(prk.bytes).hex(), kdf.convert(pw).hex());
  }
  run(
      'HKDF fields',
      () => [
            kdf.name,
            kdf.algo.name,
            kdf.hashLength,
            kdf.salt?.length,
            kdf.info.length,
            kdf.derivedKeyLength
          ]);
}
