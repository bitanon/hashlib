// Copyright (c) 2024, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:isolate';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/src/uuid.dart';
import 'package:test/test.dart';

import 'utils.dart';

@pragma('vm:entry-point')
void runIsolate(dynamic inp) {
  final port = inp[0] as SendPort;
  switch (inp[1] as String) {
    case 'v1':
      return port.send(uuid.v1());
    case 'v3':
      return port.send(uuid.v3());
    case 'v4':
      return port.send(uuid.v4());
    case 'v5':
      return port.send(uuid.v5());
    case 'v6':
      return port.send(uuid.v6());
    case 'v7':
      return port.send(uuid.v7());
    case 'v8':
      return port.send(uuid.v8());
  }
  throw ArgumentError('Undefined version');
}

void main() {
  final matcher = matches('........-....-....-....-............');
  group('UUID known answers', () {
    test('UUID v1: known value', () {
      final time = DateTime.parse('2022-02-22T14:22:22-0500').toUtc();
      final clockSeq = 0x33C8;
      final node = 0x9F6BDECED846;
      final out = 'c232ab00-9414-11ec-b3c8-9f6bdeced846';
      final res = uuid.v1(node: node, clockSeq: clockSeq, utc: time);
      expect(res, equals(out));
    });

    test('UUID v1: a time before 1970', () {
      // 100 ns intervals since 1582-10-15 for 1600-01-01, computed outside
      // the library; the time fields were wrong for negative epoch times.
      final time = DateTime.utc(1600);
      final res = uuid.v1(node: 0, clockSeq: 0, utc: time);
      expect(res, equals('9b124000-4c58-1013-8000-000000000000'));
    });

    test('UUID v1: random node has the multicast bit set', () {
      // RFC 9562, section 6.10: the least significant bit of the first node
      // octet is 1. It used to be random, so about half missed it.
      for (int i = 0; i < 100; ++i) {
        final node = uuid.v1().split('-')[4];
        final first = int.parse(node.substring(0, 2), radix: 16);
        expect(first & 1, 1, reason: node);
      }
    });

    test('UUID v1: a given node is kept as is', () {
      final res = uuid.v1(node: 0x1E6BDECED846);
      expect(res.split('-')[4], '1e6bdeced846');
    });

    test('UUID v3: known value', () {
      final namespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';
      final name = 'www.example.com';
      final out = '5df41881-3aed-3515-88a7-2f4a814cf09e';
      final res = uuid.v3(name: name, namespace: namespace);
      expect(res, equals(out));
    });

    test('UUID v4: known value', () {
      final out = RegExp(r'........-....-4...-....-............');
      final res = uuid.v4();
      expect(res, matches(out));
      final part4 = fromHex(res.split('-')[3]).buffer.asUint8List();
      expect(part4[0] >>> 6, 2);
    });

    test('UUID v5: known value', () {
      final namespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';
      final name = 'www.example.com';
      final out = '2ed6657d-e927-568b-95e1-2665a8aea6a2';
      final res = uuid.v5(name: name, namespace: namespace);
      expect(res, equals(out));
    });

    test('UUID v3 and v5: a non-ASCII name hashes as UTF-8', () {
      // Python's uuid.uuid3 and uuid.uuid5, which encode the name as UTF-8
      final namespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';
      final name = 'bücher.example';
      expect(uuid.v3(name: name, namespace: namespace),
          '934d43af-3c3e-3fd6-8d29-da3feb0bbbf3');
      expect(uuid.v5(name: name, namespace: namespace),
          '849d4d8f-6c8e-59fa-9721-89ccba396bf9');
    });

    test('UUID v3 and v5: an unpaired surrogate in the name throws', () {
      final namespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';
      expect(
          () => uuid.v3(name: 'a\uD800b', namespace: namespace),
          throwsWith<FormatException>(
              'FormatException: Invalid surrogate pair at 2'));
      expect(
          () => uuid.v5(name: '\uDC00', namespace: namespace),
          throwsWith<FormatException>(
              'FormatException: Unpaired low surrogate at 0'));
    });

    test('UUID v6: known value', () {
      final time = DateTime.parse('2022-02-22T14:22:22-0500').toUtc();
      final clockSeq = 0x33C8;
      final node = 0x9F6BDECED846;
      final out = '1ec9414c-232a-6b00-b3c8-9f6bdeced846';
      final res = uuid.v6(node: node, clockSeq: clockSeq, utc: time);
      expect(res, equals(out));
    });

    test('UUID v6: a time before 1970', () {
      // 100 ns intervals since 1582-10-15 for 1600-01-01, computed outside
      // the library; the time fields were wrong for negative epoch times.
      final time = DateTime.utc(1600);
      final res = uuid.v6(node: 0, clockSeq: 0, utc: time);
      expect(res, equals('0134c589-b124-6000-8000-000000000000'));
    });

    test('UUID v6: random node has the multicast bit set', () {
      // RFC 9562, section 6.10: the least significant bit of the first node
      // octet is 1. It used to be random, so about half missed it.
      for (int i = 0; i < 100; ++i) {
        final node = uuid.v6().split('-')[4];
        final first = int.parse(node.substring(0, 2), radix: 16);
        expect(first & 1, 1, reason: node);
      }
    });

    test('UUID v6: a given node is kept as is', () {
      final res = uuid.v6(node: 0x1E6BDECED846);
      expect(res.split('-')[4], '1e6bdeced846');
    });

    test('UUID v7: known value', () {
      final time = DateTime.parse('2022-02-22T14:22:22-0500').toUtc();
      final out = RegExp(r'017f22e2-79b0-7...-....-............');
      final res = uuid.v7(utc: time);
      expect(res, matches(out));
      final part4 = fromHex(res.split('-')[3]).buffer.asUint8List();
      expect(part4[0] >>> 6, 2);
    });

    test('UUID v8: known value 1', () {
      final nonce = fromHex('2489E9AD2EE20E000EC932D5F69181C0');
      final out = '2489e9ad-2ee2-8e00-8ec9-32d5f69181c0';
      final res = uuid.v8(nonce: nonce);
      expect(res, equals(out));
    });

    test('UUID v8: known value 2', () {
      final nonce = fromHex('5c146b143c524afd938a375d0df1fbf6');
      final out = '5c146b14-3c52-8afd-938a-375d0df1fbf6';
      final res = uuid.v8(nonce: nonce);
      expect(res, equals(out));
    });

    test('NamespaceValue: dns', () {
      expect(Namespace.dns.value, matcher);
    });

    test('NamespaceValue: url', () {
      expect(Namespace.url.value, matcher);
    });

    test('NamespaceValue: oid', () {
      expect(Namespace.oid.value, matcher);
    });

    test('NamespaceValue: x500', () {
      expect(Namespace.x500.value, matcher);
    });

    test('NamespaceValue: nil', () {
      expect(Namespace.nil.value, matcher);
    });

    test('NamespaceValue: max', () {
      expect(Namespace.max.value, matcher);
    });

    test('NamespaceValue: time', () {
      expect(Namespace.time, matcher);
    });
  });

  group('UUID paths agree', () {
    test('UUID v1: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v1),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v1: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v1'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v3: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v3),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v3: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v3'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v4: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v4),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v4: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v4'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v5: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v5),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v5: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v5'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v6: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v6),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v6: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v6'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v7: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v7),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v7: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v7'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));

    test('UUID v8: a nonce view at offset 1 or 4 reads its own bytes', () {
      final nonce = fromHex('2489E9AD2EE20E000EC932D5F69181C0');
      final out = '2489e9ad-2ee2-8e00-8ec9-32d5f69181c0';
      for (final offset in [1, 4]) {
        final buffer = Uint8List(offset + 20)..setAll(offset, nonce);
        final view = Uint8List.sublistView(buffer, offset, offset + 16);
        expect(uuid.v8(nonce: view), equals(out), reason: 'offset: $offset');
      }
    });

    test('UUID v8: uniqueness with futures', () async {
      final seeds = await Future.wait(List.generate(
        1000,
        (_) => Future.microtask(uuid.v8),
      ));
      expect(seeds.toSet().length, 1000);
    });

    test('UUID v8: uniqueness with isolates', () async {
      final receiver = ReceivePort();
      await Future.wait(List.generate(
        100,
        (_) => Isolate.spawn(
          runIsolate,
          [receiver.sendPort, 'v8'],
          errorsAreFatal: true,
        ),
      ));
      final items = await receiver.take(100).toList();
      expect(items.toSet().length, 100);
    }, tags: ['vm-only'], timeout: Timeout(Duration(minutes: 5)));
  });

  group('UUID rejection', () {
    test('UUID v8: throws argument error on invalid nonce', () {
      for (int i = 0; i < 20; ++i) {
        final nonce = Uint8List(i);
        if (i == 16) {
          uuid.v8(nonce: nonce);
        } else {
          expect(
            () => uuid.v8(nonce: nonce),
            throwsWith<ArgumentError>(
                'Invalid argument(s): Nonce length must be 16-byte'),
            reason: 'length: $i',
          );
        }
      }
    });
  });
}
