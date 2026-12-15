# Storing passwords

A password hash is slow on purpose. A login checks one password, so a tenth
of a second costs the user nothing, but an attacker who steals the database
has to pay that tenth of a second for every guess. A plain hash such as
`sha256` takes a microsecond, which is why it must never store a password.

hashlib has four password hashes: Argon2, scrypt, bcrypt and PBKDF2.
[Choosing an algorithm](choosing-an-algorithm.md#password-hashes) says which
to pick; prefer Argon2id.

## Store and check with Argon2id

Give each password its own random salt, hash it, and store the encoded
string:

```dart
import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

final salt = randomBytes(16);
final stored = argon2id(toUtf8(password), salt).encoded();
// $argon2id$v=19$m=65536,t=3,p=4$<salt>$<hash>
```

The encoded string holds the algorithm, the parameters, the salt and the
hash, so it is all you store. At login, check a password against it:

```dart
final ok = argon2Verify(stored, toUtf8(attempt)); // true or false
```

`argon2Verify` hashes the attempt with the same parameters and salt and
compares the two in constant time. Nothing is ever decrypted: a password
hash cannot be reversed.

Pass passwords as UTF-8 bytes, as other systems do. `password.codeUnits`
keeps only the low byte of each character, so `'ł'` and `'B'` would become
the same password.

## Security presets

The default for `argon2id` is `Argon2Security.good`. A `security:` preset
sets the memory (`m`, in KiB), the passes (`t`) and the lanes (`p`):

| Preset                    | Memory   | Passes | Lanes | Use                              |
| ------------------------- | -------- | -----: | ----: | -------------------------------- |
| `Argon2Security.test`     | 32 KiB   |      3 |     4 | tests only                       |
| `Argon2Security.little`   | 1 MiB    |      2 |     8 | low-end devices; below the OWASP minimum |
| `Argon2Security.moderate` | 8 MiB    |      2 |     4 | below the OWASP minimum          |
| `Argon2Security.good`     | 64 MiB   |      3 |     4 | the default                      |
| `Argon2Security.strong`   | 2 GiB    |      1 |     4 | servers with memory to spare     |
| `Argon2Security.owasp`    | 46 MiB   |      1 |     1 | OWASP's first choice; `owasp2` to `owasp5` trade memory for passes |

```dart
argon2id(toUtf8(password), salt, security: Argon2Security.owasp);
```

Pick the strongest preset your login time allows on your slowest server or
device. [`example/argon2_tuning.dart`](../example/argon2_tuning.dart)
searches for parameters that take a target time on the machine it runs on.
For parameters of your own, build an `Argon2`:

```dart
final argon2 = Argon2(
  type: Argon2Type.argon2id,
  salt: salt,
  hashLength: 32,
  memorySizeKB: 19456,
  iterations: 2,
  parallelism: 1,
);
final stored = argon2.encode(toUtf8(password));
argon2.dispose();
```

## Upgrade old hashes

The stored string records its parameters, so a login can tell an old hash
from a current one. When you raise the preset, check the password as usual,
and if it matches and the stored parameters are below the new ones, hash it
again and store the new string. `fromCrypt(stored)` from convertlib parses
the string, as its
[password hash strings](https://github.com/bitanon/convertlib/blob/main/guides/password-hash-strings.md)
guide shows.

## Hashes from outside

The parameters inside an encoded string decide how much memory and time a
check spends. A string from your own database is safe, but one from a user,
a file or another service can ask for gigabytes. Bound the check:

```dart
argon2Verify(stored, toUtf8(attempt),
    maxMemoryKB: 65536, maxIterations: 3, maxParallelism: 4);
bcryptVerify(stored, toUtf8(attempt), maxCost: 12);
```

A string over a limit throws before any work is done:

```text
FormatException: m=32 is above limit: 16
FormatException: cost=4 is above limit: 3
```

## bcrypt

`bcrypt` makes its own salt and returns the encoded string:

```dart
final stored = bcrypt(toUtf8(password));
final ok = bcryptVerify(stored, toUtf8(attempt));
```

For a cost other than the default, make the salt with a preset:

```dart
bcrypt(toUtf8(password), bcryptSalt(security: BcryptSecurity.good));
```

The presets set the cost, the base-2 log of the rounds: `test` 1, `little`
5, `moderate` 8, `owasp` 10, `good` 12 and `strong` 15. bcrypt reads only
the first 72 bytes of a password and ignores the rest, so two long
passwords that share their first 72 bytes are the same to it.

## scrypt and PBKDF2

`scrypt` and `pbkdf2` return the raw key, not an encoded string, so store
the salt and the parameters next to it:

```dart
final key = Scrypt.fromSecurity(ScryptSecurity.owasp, salt: salt, derivedKeyLength: 32)
    .convert(toUtf8(password)); // N = 2^17, r = 8, p = 1
final key2 = pbkdf2(toUtf8(password), salt, 600000, 32); // HMAC-SHA256
```

`Scrypt.fromSecurity` and `PBKDF2.fromSecurity` take presets like Argon2's.
For scrypt, the OWASP presets (`ScryptSecurity.owasp` to `owasp5`) and
`strong` meet OWASP's minimum; `good` and below do not. For PBKDF2, the
OWASP presets (`PBKDF2Security.owasp` to `owasp3`) and `strong` meet it;
`good` and below do not. A PBKDF2 over another hash comes from the hash
itself:

```dart
sha512.pbkdf2(salt, iterations: 210000, keyLength: 64).convert(toUtf8(password));
```

To check one of these, derive the key again from the stored salt and
parameters and compare with `isEqual`.

## Test vectors

These match the published vectors, and make a quick check of a setup:

```dart
pbkdf2(toUtf8('password'), toUtf8('salt'), 1, 32).hex();
// 120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b

scrypt(toUtf8('password'), toUtf8('NaCl'), N: 1024, r: 8, p: 16, dklen: 64).hex();
// fdbabe1c9d3472007856e7190d01e9fe... (RFC 7914)
```

[All guides](README.md) · Next: [Message authentication](macs.md)
