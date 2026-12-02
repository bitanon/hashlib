// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:io';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

void main() {
  group('fileSync', () {
    late Directory dir;
    late File file;
    final data = List<int>.generate(100, (i) => (i * 37 + 11) & 0xFF);

    setUpAll(() {
      dir = Directory.systemTemp.createTempSync('hashlib_file_');
      file = File('${dir.path}/data.bin')..writeAsBytesSync(data);
    });

    tearDownAll(() {
      dir.deleteSync(recursive: true);
    });

    // The expected value hashes the byte range directly: [start, end), with
    // end capped at the file length, as `File.openRead(start, end)` reads it.
    String expected(int start, int? end) {
      final from = start < data.length ? start : data.length;
      var to = end == null || end > data.length ? data.length : end;
      if (to < from) to = from;
      return sha256.convert(data.sublist(from, to)).hex();
    }

    const ranges = [
      [0, null],
      [50, null], // used to ignore start
      [0, 10], // used to read a whole buffer past end
      [10, 90],
      [99, 100],
      [0, 100],
      [30, 1000], // end past the file: used to loop forever
      [40, 40], // empty range
      [60, 20], // start after end: empty
      [150, null], // start past the file: empty
    ];
    for (final r in ranges) {
      final start = r[0] as int;
      final end = r[1];
      for (final bufferSize in [1, 7, 64, 2048]) {
        test('start=$start end=$end bufferSize=$bufferSize', () {
          final actual = sha256
              .fileSync(file, start: start, end: end, bufferSize: bufferSize)
              .hex();
          expect(actual, expected(start, end));
        });
      }
    }

    test('matches the async file() for the same ranges', () async {
      for (final r in ranges) {
        final start = r[0] as int;
        final end = r[1];
        if (start > data.length || (end != null && end < start)) {
          continue; // openRead rejects these; fileSync returns empty input
        }
        final async = await sha256.file(file, start, end);
        final sync = sha256.fileSync(file, start: start, end: end);
        expect(sync.hex(), async.hex(), reason: 'start=$start end=$end');
      }
    });
  });
}
