import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';

import 'harness.dart';

void macs() {
  section('MACs');
  final key32 = List<int>.generate(32, (i) => i);
  final instances = <String, MACHashBase>{
    'HMAC/MD5': md5.hmac.by(pw),
    'HMAC/SHA-1': sha1.hmac.byString(key),
    'HMAC/SHA-256': hmac_sha256.by(pw),
    'HMAC/SHA-512': HMAC(sha512).by(pw),
    'HMAC/SHA3-256': HMAC(sha3_256).by(pw),
    'HMAC/BLAKE2b-512': blake2b512.hmac.by(pw),
    'HMAC/RIPEMD-160': ripemd160.hmac.by(pw),
    'HMAC/SM3': sm3.hmac.by(pw),
    'HMAC/Streebog-256': streebog256.hmac.by(pw),
    'HMAC/Whirlpool': whirlpool.hmac.by(pw),
    'BLAKE2b MAC': blake2b256.mac.by(pw),
    'BLAKE2b MAC salt+aad': Blake2bMAC(32)
        .by(pw, salt: List.filled(16, 1), aad: List.filled(16, 2)),
    'BLAKE2s MAC': blake2s256.mac.by(pw),
    'BLAKE2s MAC salt+aad':
        Blake2sMAC(32).by(pw, salt: List.filled(8, 1), aad: List.filled(8, 2)),
    'BLAKE3 MAC': blake3.mac.by(key32),
    'BLAKE3/64 MAC': Blake3MAC(64).by(key32),
    'Poly1305': poly1305.by(key32),
    'Poly1305 pair': poly1305.pair(key32.sublist(0, 16), key32.sublist(16)),
    'Poly1305 class': Poly1305(Uint8List.fromList(key32)),
  };
  instances.forEach((name, mac) {
    final tag = run(name, () => mac.convert(data).hex());
    if (tag == null) return;
    final signed = mac.sign(data);
    final ok = signed.hex() == tag &&
        mac.verify(signed.bytes, data) &&
        !mac.verify(signed.bytes, iv) &&
        switch (mac.createSink()) {
          MACSinkBase sink => sink.derivedKeyLength == signed.length,
          _ => false,
        };
    if (!ok) check('$name sign/verify', ok, true);
  });

  // MACHash: the algorithm-level helpers that take the key per call
  final macHashes = <MACHash>[
    sha256.hmac,
    HMAC(sha1),
    blake2b256.mac,
    Blake2sMAC(16),
    Blake3MAC(32),
    poly1305,
  ];
  for (final algo in macHashes) {
    final k = algo is Blake3MAC || identical(algo, poly1305) ? key32 : pw;
    run('${algo.name} sign/verify', () {
      final tag = algo.sign(k, data);
      return algo.verify(k, tag.bytes, data) &&
          algo.by(k).convert(data).isEqual(tag);
    });
  }
  check('byString', sha256.hmac.byString(key).hex(data),
      sha256.hmac.by(pw).hex(data));
  check('HMAC.algo', HMAC(sha256).algo.name, sha256.name);
  run('poly1305auth', () => poly1305auth(data, key32).hex());
  run('Poly1305.keypair', () => Poly1305(Uint8List.fromList(key32)).keypair);

  // dispose zeroes the copy of the key an instance made; then it throws.
  // `Poly1305(keypair)` keeps the caller's list, so it has nothing to zero.
  instances.forEach((name, mac) {
    mac.dispose();
    if (name == 'Poly1305 class') {
      run('$name after dispose', () => mac.convert(data).hex());
    } else {
      checkThrows<StateError>('$name after dispose', () => mac.convert(data));
    }
  });
}
