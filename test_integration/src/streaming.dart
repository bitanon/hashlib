import 'dart:convert';

import 'package:hashlib/hashlib.dart';

import 'common.dart';

Future<void> streaming() async {
  section('Streaming');
  final algorithms = <String, HashBase>{
    'MD5': md5,
    'SHA-1': sha1,
    'SHA-256': sha256,
    'SHA-512': sha512,
    'SHA3-256': sha3_256,
    'SHAKE-128/20': shake128.of(20),
    'BLAKE2s-256': blake2s256,
    'BLAKE2b-512': blake2b512,
    'RIPEMD-160': ripemd160,
    'SM3': sm3,
    'XXH32': xxh32,
    'XXH64': xxh64,
    'XXH3': xxh3,
    'XXH128': xxh128,
    'Rapidhash': rapidhash,
    'CRC32': crc32,
    'CRC64': crc64,
    'Adler32': adler32,
    'HMAC/SHA-256': sha256.hmac.by(pw),
    'Poly1305': poly1305.by(List<int>.generate(32, (i) => i)),
  };
  final chunks = [
    data.sublist(0, 112),
    data.sublist(112, 113),
    data.sublist(113),
  ];
  for (final entry in algorithms.entries) {
    final algo = entry.value;
    final whole = algo.convert(data);

    // odd-sized chunks into one sink, as start/end ranges of one list
    final sink = algo.createSink();
    for (int i = 0; i < data.length; i += 7) {
      sink.add(data, i, i + 7 < data.length ? i + 7 : data.length);
    }
    final chunked = sink.digest();

    // a reset sink starts over; a plain list hashes like a Uint8List
    sink.reset();
    sink.add(List<int>.of(data));
    final reused = sink.digest();

    final bound = await algo.bind(Stream.fromIterable(chunks)).first;
    final bytewise = await algo.byteStream(Stream.fromIterable(data), 100);

    check(
      '${entry.key} chunks, reset, bind, byteStream',
      [chunked, reused, bound, bytewise].every(whole.isEqual),
      true,
    );
  }

  final parts = ['Happy ', 'Hash', 'ing!'];
  final joined = await sha256.stringStream(Stream.fromIterable(parts));
  check('stringStream', joined.hex(), sha256sum(text));
  final encoded =
      await sha256.stringStream(Stream.fromIterable(['hé', 'llo']), utf8);
  check(
      'stringStream UTF-8', encoded.hex(), sha256.string('héllo', utf8).hex());
}
