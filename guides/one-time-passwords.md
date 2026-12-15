# One-time passwords

One-time passwords are the six-digit codes of authenticator apps. The
server and the app share a secret; each code is an HMAC of the secret and a
moving value, cut down to a few digits.

- **HOTP** (RFC 4226) moves a counter: each code is the next one.
- **TOTP** (RFC 6238) uses the time: the code changes every 30 seconds.

Most apps and sites use TOTP.

## Set up a user

Make a random secret for each user and keep it on the server:

```dart
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';

final secret = randomBytes(20); // 160 bits, as RFC 4226 recommends
final totp = TOTP(secret, label: 'alice@example.com', issuer: 'Example');
```

The app gets the secret from an `otpauth://` URI, which you show as a QR
code:

```dart
totp.uri;
// otpauth://totp/Example:alice@example.com?secret=...&issuer=Example&algorithm=SHA1&digits=6&period=30
```

The secret in the URI is Base32. Keep secrets at 16 bytes or more, as RFC
4226 requires.

## Check a code

```dart
final ok = totp.verify(int.parse(code)); // also accepts a code from the period before or after
```

`verify` accepts the codes of `window` periods on either side of now, 1 by
default, so a phone whose clock is a few seconds off still works. It
checks every period in the window and does not stop at the first match.

`verify` accepts the same code again while it is in the window. RFC 6238
(section 5.2) asks that a second use of an accepted code fails, so store the
last code each user signed in with, and reject it when it comes again.
Limit failed tries too: with the default window, a guess matches three of a
million codes, so an attacker with unlimited tries gets in sooner or later.

`adjustClock(delta)` corrects for a server clock that is off by a known
number of milliseconds.

## Generate a code at a supplied time

With a corrected clock, pass its time directly to `valueAt` for an integer
or `valueStringAt` for a code with leading zeros. Both use the supplied
time independently of `adjustClock`. Add one period to preview the next code.

```dart
final current = totp.valueStringAt(correctedNow);
final next = totp.valueStringAt(correctedNow.add(totp.period));
```

## Options

```dart
TOTP(secret, algo: sha256, digits: 8, period: Duration(seconds: 60));
```

Many authenticator apps support only SHA-1, 6 digits and 30 seconds, the
defaults, and some ignore other values in the URI. SHA-1 is safe here: HOTP
relies on HMAC, which needs none of the collision resistance that SHA-1
lost. Change the options only when you control both sides.

## HOTP

HOTP takes the counter as 8 big-endian bytes. These are the first codes of
RFC 4226, appendix D:

```dart
import 'package:hashlib/codecs.dart';

final secret = toUtf8('12345678901234567890');
for (var c = 0; c < 3; c++) {
  print(HOTP(secret, counter: fromNumber(c, 8, msbFirst: true)).value());
}
// 755224
// 287082
// 359152
```

The server has to keep the counter of each user and move it forward after
each accepted code.

## Live codes and cleanup

`totp.stream` emits a new code each period, for an app that shows the
current one. A `TOTP` or `HOTP` keeps its own copy of the secret; call
`dispose()` when you are done, which zeroes it and closes the stream.

[`example/otpauth_parser.dart`](../example/otpauth_parser.dart) parses an
`otpauth://` URI back into a `TOTP` or `HOTP`.

[All guides](README.md) · Next: [Random values and UUIDs](random-and-uuid.md)
