import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';

import 'harness.dart';
import 'hashes/registry.dart';

/// 1 MiB arriving in 4 KiB chunks, asynchronously, like a network body.
Stream<List<int>> download() async* {
  final chunk = Uint8List(4096);
  for (int i = 0; i < 256; i++) {
    chunk.fillRange(0, chunk.length, i);
    await Future<void>.delayed(Duration.zero);
    yield Uint8List.fromList(chunk);
  }
}

Uint8List downloadBytes() {
  final all = Uint8List(256 * 4096);
  for (int i = 0; i < 256; i++) {
    all.fillRange(i * 4096, (i + 1) * 4096, i);
  }
  return all;
}

Future<void> streams() async {
  section('Sinks and streams');
  final chunks = [
    data.sublist(0, 100),
    data.sublist(100, 101),
    data.sublist(101)
  ];
  var ok = 0;
  for (final algo in allAlgorithms) {
    final whole = algo.convert(data);

    final sink = algo.createSink();
    for (int i = 0; i < data.length; i += 7) {
      sink.add(data, i, i + 7 < data.length ? i + 7 : data.length);
    }
    sink.close();
    final closed = sink.closed;
    final chunked = sink.digest();
    sink.reset();
    sink.add(List<int>.of(data));

    final results = [
      closed,
      chunked.isEqual(whole),
      sink.digest().isEqual(whole),
      (await Stream<List<int>>.fromIterable(chunks).transform(algo).single)
          .isEqual(whole),
      (await algo.bind(Stream<List<int>>.fromIterable(chunks)).first)
          .isEqual(whole),
      (await algo.byteStream(Stream.fromIterable(data), 64)).isEqual(whole),
    ];
    // a sink that hashed a secret is zeroed and closed for good
    sink.dispose();
    try {
      sink.add(data);
      results.add(false);
    } on StateError {
      results.add(chunked.isEqual(whole));
    }
    if (results.every((r) => r)) {
      ok++;
    } else {
      check('${algo.name} sink/stream paths', results, 'all true');
    }
  }
  check('sink and stream paths agree', ok, allAlgorithms.length);

  // a large asynchronous body, hashed while it arrives
  final expected = sha256.convert(downloadBytes());
  await runAsync('1 MiB download, transform', () async {
    final digest = await download().transform(sha256).single;
    return digest.isEqual(expected);
  });
  await runAsync('1 MiB download, listen + sink', () async {
    final sink = blake3.createSink();
    await download().forEach(sink.add);
    return sink.digest().isEqual(blake3.convert(downloadBytes()));
  });
  await runAsync('pause and resume', () async {
    final done = Completer<HashDigest>();
    final sub = xxh3.bind(download()).listen(done.complete);
    sub.pause();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    sub.resume();
    final digest = await done.future;
    await sub.cancel();
    return digest.isEqual(xxh3.convert(downloadBytes()));
  });
  await runAsync('cancel', () async {
    final sub = sha256.bind(download()).listen((_) {});
    await sub.cancel();
    return 'cancelled';
  });
  await runAsync('error is forwarded', () async {
    final failing = Stream<List<int>>.error(StateError('network down'));
    try {
      await sha256.bind(failing).first;
      return 'no error';
    } on StateError catch (e) {
      return e.message;
    }
  });

  // text streams
  final parts = ['Happy ', 'Hash', 'ing!'];
  check(
      'stringStream',
      (await sha256.stringStream(Stream.fromIterable(parts))).hex(),
      sha256sum(text));
  check(
      'stringStream UTF-8',
      (await sha256.stringStream(
              Stream.fromIterable(['hé', 'llo']), Codecs.utf8))
          .hex(),
      sha256.string('héllo', Codecs.utf8).hex());
  check(
      'lines through utf8.encoder',
      (await Stream.fromIterable(parts)
              .transform(utf8.encoder)
              .transform(md5)
              .single)
          .hex(),
      md5sum(text, Codecs.utf8));

  // misuse is reported
  final closedSink = sha1.createSink()..close();
  checkThrows<StateError>('add after close', () => closedSink.add([1]));
  check('digest after close', closedSink.digest().isEqual(sha1.convert([])),
      true);
  checkThrows<UnsupportedError>(
      'cast', () => sha1.cast<List<int>, HashDigest>());

  await files();
}

Future<void> files() async {
  section('Files');
  final dir = Directory.systemTemp.createTempSync('hashlib_it_');
  try {
    final file = File('${dir.path}/payload.bin')
      ..writeAsBytesSync(downloadBytes());
    final expected = sha256.convert(downloadBytes());
    await runAsync(
        'file', () async => (await sha256.file(file)).isEqual(expected));
    run('fileSync', () => sha256.fileSync(file).isEqual(expected));
    run('fileSync small buffer',
        () => sha256.fileSync(file, bufferSize: 333).isEqual(expected));
    final slice = downloadBytes().sublist(1000, 5000);
    await runAsync(
        'file range',
        () async =>
            (await md5.file(file, 1000, 5000)).isEqual(md5.convert(slice)));
    run(
        'fileSync range',
        () => md5
            .fileSync(file, start: 1000, end: 5000)
            .isEqual(md5.convert(slice)));
    await runAsync(
        'openRead transform',
        () async => (await file.openRead().transform(xxh128).single)
            .isEqual(xxh128.convert(downloadBytes())));
    await runAsync(
        'HMAC of a file',
        () async => (await sha256.hmac.by(pw).file(file))
            .isEqual(sha256.hmac.by(pw).convert(downloadBytes())));
    final empty = File('${dir.path}/empty')..writeAsBytesSync([]);
    run('empty file', () => sha256.fileSync(empty).isEqual(sha256.convert([])));
  } finally {
    dir.deleteSync(recursive: true);
  }
}
