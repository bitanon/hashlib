// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:math';

import 'package:hashlib/random.dart';
import 'package:test/test.dart';
import 'package:uuid/data.dart' as uuid_data;
import 'package:uuid/uuid.dart' as uuid_pkg;

// Differential tests of UUID v1, v5 and v6 against package:uuid (which has
// no v3).
void main() {
  group('uuid package comparison', () {
    final theirs = uuid_pkg.Uuid();
    final rng = Random(42);
    List<int> nodeBytes(int node) =>
        [for (int s = 40; s >= 0; s -= 8) (node ~/ (1 << s)) & 0xFF];

    test('v5 with known and random namespaces', () {
      final namespaces = [
        '6ba7b810-9dad-11d1-80b4-00c04fd430c8', // DNS
        '6ba7b811-9dad-11d1-80b4-00c04fd430c8', // URL
        for (int i = 0; i < 10; ++i) uuid.v4(),
      ];
      for (final ns in namespaces) {
        // ASCII names: before 4.3, package:uuid hashed UTF-16 code units
        for (final name in ['', 'a', 'www.example.com', 'hashlib/uuid']) {
          expect(uuid.v5(namespace: ns, name: name), theirs.v5(ns, name),
              reason: 'Namespace: $ns, name: $name');
        }
      }
    });

    test('v1 and v6 with a fixed time, node and clock sequence', () {
      for (int i = 0; i < 200; ++i) {
        // a microsecond time from 1970 to about 2100
        final micros = rng.nextInt(0x7FFFFFFF) * 2000 + rng.nextInt(1000);
        final utc = DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
        final node = rng.nextInt(1 << 24) * (1 << 24) + rng.nextInt(1 << 24);
        final clockSeq = rng.nextInt(0x4000);
        final mSecs = micros ~/ 1000;
        final nSecs = (micros % 1000) * 10;
        expect(
          uuid.v1(utc: utc, node: node, clockSeq: clockSeq),
          theirs.v1(
              config: uuid_data.V1Options(
                  clockSeq, mSecs, nSecs, nodeBytes(node), null)),
          reason: 'Time: $utc, node: $node, clock sequence: $clockSeq',
        );
        expect(
          uuid.v6(utc: utc, node: node, clockSeq: clockSeq),
          theirs.v6(
              config: uuid_data.V6Options(
                  clockSeq, mSecs, nSecs, nodeBytes(node), null)),
          reason: 'Time: $utc, node: $node, clock sequence: $clockSeq',
        );
      }
    });
  });
}
