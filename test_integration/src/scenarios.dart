import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

import 'harness.dart';

// Flows the way applications use hashlib, end to end.
Future<void> scenarios() async {
  section('Scenarios');
  passwords();
  webhooks();
  await uploads();
  contentAddressing();
  twoFactor();
  apiKeys();
  keyHierarchy();
  identifiers();
  await isolates();
}

/// Sign-up stores an Argon2id PHC string; log-in verifies it; an old bcrypt
/// hash is verified once and upgraded.
void passwords() {
  final users = <String, String>{};
  const security = Argon2Security('app', m: 64, t: 2, p: 1);

  void signUp(String user, String password) {
    users[user] =
        argon2id(utf8.encode(password), randomBytes(16), security: security)
            .encoded();
  }

  bool logIn(String user, String password) {
    final stored = users[user];
    if (stored == null) return false;
    final plain = utf8.encode(password);
    if (stored.startsWith(r'$2')) {
      if (!bcryptVerify(stored, plain)) return false;
      signUp(user, password); // rehash with the current scheme
      return true;
    }
    return argon2Verify(stored, plain);
  }

  signUp('alice', 'correct horse battery staple');
  users['bob'] = bcrypt(
      utf8.encode('hunter2'), bcryptSalt(security: BcryptSecurity.little));
  check('login: right password', logIn('alice', 'correct horse battery staple'),
      true);
  check('login: wrong password', logIn('alice', 'Correct horse'), false);
  check('login: unknown user', logIn('carol', 'x'), false);
  check('login: legacy bcrypt', logIn('bob', 'hunter2'), true);
  check('legacy hash upgraded', users['bob']!.startsWith(r'$argon2id$'), true);
  check('login after upgrade', logIn('bob', 'hunter2'), true);
}

/// A sender signs a JSON body with HMAC-SHA256; the receiver checks the
/// header in constant time and rejects a tampered body.
void webhooks() {
  final secret = randomBytes(32);
  final body = jsonEncode({'event': 'order.paid', 'id': 42, 'amount': 9.99});
  final header =
      'sha256=${sha256.hmac.by(secret).string(body, Codecs.utf8).hex()}';

  bool accept(String body, String header) {
    final tag = fromHex(header.substring('sha256='.length));
    return sha256.hmac.by(secret).verify(tag, utf8.encode(body));
  }

  check('webhook: genuine', accept(body, header), true);
  check('webhook: tampered', accept(body.replaceAll('9.99', '0.01'), header),
      false);
}

/// A client hashes an upload while streaming it; the server stores the file
/// and compares its own digest, sent as a base64 ETag.
Future<void> uploads() async {
  final dir = Directory.systemTemp.createTempSync('hashlib_upload_');
  try {
    final payload = randomBytes(300000);
    final chunks = [
      for (int i = 0; i < payload.length; i += 65536)
        payload.sublist(
            i, i + 65536 < payload.length ? i + 65536 : payload.length)
    ];
    final clientSink = sha256.createSink();
    final stored = File('${dir.path}/upload.bin').openWrite();
    for (final chunk in chunks) {
      clientSink.add(chunk); // hash as it is sent
      stored.add(chunk);
    }
    await stored.close();
    final etag = clientSink.digest().base64();
    final serverDigest = await sha256.file(File('${dir.path}/upload.bin'));
    check('upload: ETag matches', serverDigest.base64(), etag);
    final corrupt = Uint8List.fromList(payload)..[1000] ^= 1;
    File('${dir.path}/upload.bin').writeAsBytesSync(corrupt);
    check(
        'upload: corruption detected',
        sha256.fileSync(File('${dir.path}/upload.bin')).base64() == etag,
        false);
  } finally {
    dir.deleteSync(recursive: true);
  }
}

/// Blobs stored under their BLAKE3 digest; an in-memory cache keyed by XXH3.
void contentAddressing() {
  final store = <String, List<int>>{};
  String put(List<int> blob) {
    final id = blake3.convert(blob).hex();
    store[id] = blob;
    return id;
  }

  final a = put(utf8.encode('first document'));
  final b = put(utf8.encode('second document'));
  final again = put(utf8.encode('first document'));
  check('CAS: duplicate stored once', store.length == 2 && a == again && a != b,
      true);

  final cache = <int, String>{};
  for (final word in ['alpha', 'beta', 'alpha', 'gamma', 'beta']) {
    cache.putIfAbsent(xxh3code(word), () => word);
  }
  check('XXH3 cache keys', cache.length, 3);
}

/// Enrolment shares a random secret as an otpauth:// URI; the authenticator
/// app and the server compute the same code.
void twoFactor() {
  final secret = randomBytes(20);
  final server =
      TOTP(secret, label: 'alice@example.com', issuer: 'Example App');
  final uri = Uri.parse(server.uri);
  check('2FA: otpauth uri', '${uri.scheme}://${uri.host}', 'otpauth://totp');
  final shared = fromBase32(uri.queryParameters['secret']!);
  final phone = TOTP(shared);
  check('2FA: phone code accepted', server.verify(phone.value()), true);
  check('2FA: stale code rejected',
      server.verify((phone.value() + 1) % 1000000, window: 0), false);
}

/// API keys are random strings; only their SHA-256 is stored.
void apiKeys() {
  final issued = randomString(40, lower: true, upper: true, numeric: true);
  final storedHash = sha256.string(issued).hex();
  bool authorize(String presented) =>
      sha256.string(presented).isEqual(fromHex(storedHash));
  check('API key: accepted', authorize(issued), true);
  check('API key: rejected', authorize('${issued}x'), false);
}

/// Separate encryption and signing keys derived from one master secret.
void keyHierarchy() {
  final master = randomBytes(32);
  final salt = randomBytes(16);
  final enc = hkdf(master, salt: salt, info: utf8.encode('enc'), keyLength: 32);
  final mac = hkdf(master, salt: salt, info: utf8.encode('mac'), keyLength: 32);
  final again =
      hkdf(master, salt: salt, info: utf8.encode('enc'), keyLength: 32);
  check('HKDF: keys differ by purpose', enc.isEqual(mac), false);
  check('HKDF: derivation repeats', enc.isEqual(again), true);
  final wrapped = PBKDF2
      .fromSecurity(PBKDF2Security.little, salt: salt)
      .convert(utf8.encode('user passphrase'));
  check('PBKDF2: key length', wrapped.length, PBKDF2Security.little.dklen);
}

/// Database rows keyed by time-ordered UUIDv7; stable UUIDv5 for names.
void identifiers() {
  final rows = <String>[];
  final start = DateTime.now().toUtc();
  for (int i = 0; i < 5; i++) {
    rows.add(uuid.v7(utc: start.add(Duration(milliseconds: i))));
  }
  final sorted = [...rows]..sort();
  check('UUIDv7: insertion order = sort order', sorted.join(), rows.join());
  final userId = uuid.v5(
      namespace: Namespace.url.value, name: 'https://example.com/u/alice');
  check(
      'UUIDv5: stable for a name',
      userId,
      uuid.v5(
          namespace: Namespace.url.value, name: 'https://example.com/u/alice'));
}

/// Heavy hashing moved off the main isolate.
Future<void> isolates() async {
  final payload = randomBytes(1 << 20);
  final local = sha512.convert(payload).hex();
  await runAsync('Isolate.run SHA-512', () async {
    final remote = await Isolate.run(() => sha512.convert(payload).hex());
    return remote == local;
  });
  await runAsync('Isolate.run Argon2id', () async {
    final encoded = await Isolate.run(() => argon2id(
            utf8.encode('pw'), List.filled(16, 1),
            security: Argon2Security.test)
        .encoded());
    return argon2Verify(encoded, utf8.encode('pw'));
  });
}
