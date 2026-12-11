import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';

import 'harness.dart';

// The base classes stay open so applications can add their own algorithms
// and plug them into hashlib's MACs, KDFs and streams. This section does
// that from outside the package, the way a user would.

/// FNV-1a (32-bit), four bytes per block, as a user-defined block hash.
///
/// FNV-1a is not cryptographic, so a real one would extend `HashBase`. Here it
/// stands in for a user's own cryptographic hash, to reach HMAC, PBKDF2 and
/// HKDF through `BlockHashBase`.
final class Fnv1aSink extends BlockHashSink implements ChainingStateSink {
  @override
  final Uint32List state = Uint32List(1);

  @override
  final int hashLength = 4;

  Fnv1aSink() : super(4) {
    reset();
  }

  @override
  void reset() {
    state[0] = 0x811C9DC5;
    super.reset();
  }

  int _mix(int h, int byte) => ((h ^ (byte & 0xFF)) * 0x01000193) & 0xFFFFFFFF;

  @override
  void $update(List<int> block, [int offset = 0, bool last = false]) {
    int h = state[0];
    for (int i = offset; i < offset + blockLength; i++) {
      h = _mix(h, block[i]);
    }
    state[0] = h;
  }

  @override
  Uint8List $finalize() {
    int h = state[0];
    for (int i = 0; i < pos; i++) {
      h = _mix(h, buffer[i]);
    }
    final out = Uint8List(4);
    ByteData.sublistView(out).setUint32(0, h);
    return out;
  }
}

final class Fnv1a extends BlockHashBase<Fnv1aSink> {
  const Fnv1a();

  @override
  String get name => 'FNV-1a';

  @override
  Fnv1aSink createSink() => Fnv1aSink();
}

/// A one-time code from a fixed table, as a user-defined [OTPAuth].
final class ListOTP extends OTPAuth {
  final List<int> codes;
  int _next = 0;
  ListOTP(this.codes) : super(6, label: 'list', issuer: 'test');

  @override
  int value() => codes[_next++ % codes.length];
}

/// A user-defined KDF: SHA-256 over a salted password, repeated.
final class SimpleKdf extends KeyDerivatorBase {
  final List<int> salt;
  const SimpleKdf(this.salt);

  @override
  String get name => 'SimpleKDF';

  @override
  int get derivedKeyLength => 32;

  @override
  HashDigest convert(List<int> password) {
    var d = sha256.convert([...salt, ...password]);
    for (int i = 0; i < 10; i++) {
      d = sha256.convert(d.bytes);
    }
    return d;
  }
}

Future<void> extending() async {
  section('Extending hashlib');
  const fnv = Fnv1a();
  // FNV-1a test vectors, http://www.isthe.com/chongo/tech/comp/fnv/
  check('FNV-1a "a"', fnv.string('a').hex(), 'e40c292c');
  check('FNV-1a "foobar"', fnv.string('foobar').hex(), 'bf9cf968');

  final sink = fnv.createSink()..add(data, 0, 10);
  run(
      'BlockHashSink fields',
      () => [
            sink.blockLength,
            sink.pos,
            sink.messageLength,
            sink.buffer.length,
            sink.sbuffer.length,
            sink.bdata.lengthInBytes
          ]);
  sink.$process(data, 10, data.length);
  check(r'$process', sink.digest().isEqual(fnv.convert(data)), true);

  // a user algorithm gets HMAC, PBKDF2, HKDF, streams and digests for free
  run('HMAC on a custom hash', () => fnv.hmac.by(pw).hex(data));
  run('PBKDF2 on a custom hash',
      () => fnv.pbkdf2(iv, iterations: 5, keyLength: 16).hex(pw));
  run('HKDF on a custom hash', () => fnv.hkdf(salt: iv, keyLength: 12).hex(pw));
  await runAsync(
      'stream on a custom hash',
      () async =>
          (await Stream<List<int>>.value(data).transform(fnv).single).hex());
  check('ChainingStateSink: fast HMAC reset', () {
    final hmac = fnv.hmac.by(pw).createSink()..add(data);
    final first = hmac.digest();
    hmac.reset();
    hmac.add(data);
    return hmac.digest().isEqual(first);
  }(), true);

  final otp = ListOTP([123, 456]);
  check('OTPAuth subclass', [otp.valueString(), otp.valueString()].join(' '),
      '000123 000456');
  run('OTPAuth fields', () => [otp.digits, otp.label, otp.issuer]);
  final kdf = SimpleKdf(iv);
  run('KeyDerivatorBase subclass', () => kdf.hex(pw));
  check('KeyDerivatorBase.verify', kdf.verify(kdf.convert(pw).bytes, pw), true);

  // the built-in sinks expose their state for advanced use
  final crc = crc32.createSink();
  run('CRC32Hash',
      () => [crc.polynomial, crc.seed, crc.xorOut, crc.table.length]);
  final crc16sink = crc16.createSink();
  run('CRC16Hash', () => [crc16sink.polynomial, crc16sink.table.length]);
  final crc64sink = crc64.createSink();
  run('CRC64Hash',
      () => [crc64sink.polyHigh, crc64sink.polyLow, crc64sink.table.length]);
  run('Blake2bHash state', () => Blake2bHash(32).state.length);
  run('Blake2bHash qbuffer', () => Blake2bHash(32).qbuffer.length);
  run('Blake2sHash state', () => Blake2sHash(32).state.length);
  run('Blake3Hash flags', () => Blake3Hash.keyed(List.filled(32, 1)).flags);
  run('WhirlpoolHash state', () => WhirlpoolHash().state.length);
  final poly = Poly1305Sink(Uint8List(32))..add(data);
  run('Poly1305Sink', () => poly.digest().hex());
  final sha = sha256.createSink();
  if (sha is ChainingStateSink) {
    run('SHA-256 chaining state',
        () => (sha as ChainingStateSink).state.length);
  }
  run('shake256', () => shake256.of(16).hex(data));

  // the $-members drive a sink by hand, block by block
  final manual = WhirlpoolHash()..$update(Uint8List(64));
  run(r'$update/$finalize', () => manual.$finalize().length);
  final s = StreebogHash(64)..$update(Uint8List(64));
  run(r'StreebogHash $finalize', () => s.$finalize().length);
}
