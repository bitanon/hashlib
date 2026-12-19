// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';
import 'dart:typed_data';

import 'package:hashlib/src/hotp.dart';
import 'package:hashlib/src/sha1.dart';

/// Throws the [ArgumentError] of [_periodMillis], kept out of line so that
/// the inlined check does not build it.
@pragma('vm:never-inline')
Never _throwPeriod(Duration period) {
  throw ArgumentError('The period must be at least 1 millisecond: $period');
}

/// Returns [period] in milliseconds, if it is at least 1.
@pragma('vm:prefer-inline')
int _periodMillis(Duration period) {
  if (period.inMilliseconds < 1) _throwPeriod(period);
  return period.inMilliseconds;
}

/// A Time-based One-Time Password (TOTP) algorithm implementation derived
/// from [rfc6238].
///
/// [rfc6238]: https://www.ietf.org/rfc/rfc6238.html
///
/// {@category One-time passwords}
final class TOTP extends HOTP {
  /// The time interval for which each generated OTP is valid.
  final Duration period;
  int _timeDelta = 0;
  final int _periodMS;
  final _controller = StreamController<int>.broadcast();
  Timer? _timer; // the [stream]'s, while it has listeners

  /// Creates an instance of the [TOTP] class with the specified parameters.
  ///
  /// Parameters:
  /// - [secret] is the shared secret as a list of bytes for generating the OTP.
  /// - [digits] is the number of digits in the generated OTP, from 4 to 10
  ///   (default is 6).
  /// - [period] is duration in seconds an OTP is valid for (default is 30).
  ///   Authenticator apps and [uri] count it in whole seconds.
  /// - [algo] is the block hash algorithm to use (default is [sha1]). Its
  ///   digest must have at least 19 bytes, as SHA-1, SHA-256 and SHA-512 do.
  /// - [label] is an optional string to identify the account or service the OTP
  ///   is associated with.
  /// - [issuer] is an optional string to specify the entity issuing the OTP.
  ///
  /// Throws:
  /// - [ArgumentError] if [digits] is not between 4 and 10, the digest of
  ///   [algo] is shorter than 19 bytes, or [period] is under 1 millisecond.
  TOTP(
    super.secret, {
    super.algo = sha1,
    super.digits = 6,
    super.label,
    super.issuer,
    this.period = const Duration(seconds: 30),
  })  : _periodMS = _periodMillis(period),
        super(counter: Uint8List(8)) {
    // setup stream controller
    _controller.onCancel = () {
      _timer?.cancel();
    };
    _controller.onListen = () {
      int d = _periodMS - (currentTime % _periodMS);
      _timer = Timer(Duration(milliseconds: d), () {
        _timer = Timer.periodic(period, (_) {
          _controller.sink.add(value());
        });
        _controller.sink.add(value());
      });
      _controller.sink.add(value());
    };
  }

  /// A broadcast stream that reports new OTP value on every [period] interval
  Stream<int> get stream => _controller.stream;

  /// A broadcast stream that reports new OTP value as string on every [period]
  /// interval
  Stream<String> get streamString =>
      _controller.stream.map((e) => e.toString().padLeft(digits, '0'));

  /// The current time in milliseconds since EPOCH with adjusted delta shift
  int get currentTime => DateTime.now().millisecondsSinceEpoch + _timeDelta;

  @override
  int value() => _valueAtMillis(currentTime);

  /// Generates the code for the period containing [at]. Uses [at] directly,
  /// independently of the system clock and [adjustClock].
  ///
  /// Throws [ArgumentError] if [at] is before the Unix epoch.
  int valueAt(DateTime at) {
    if (at.microsecondsSinceEpoch < 0) {
      throw ArgumentError('The time must be on or after the Unix epoch');
    }
    return _valueAtMillis(at.millisecondsSinceEpoch);
  }

  /// Formats [valueAt] for [at] as a string padded to [digits] with zeros.
  String valueStringAt(DateTime at) =>
      valueAt(at).toString().padLeft(digits, '0');

  @pragma('vm:prefer-inline')
  int _valueAtMillis(int millisecondsSinceEpoch) {
    _setCounter(millisecondsSinceEpoch ~/ _periodMS);
    return super.value();
  }

  /// The [Key Uri Format][kuf] URI for this generator, which authenticator
  /// apps read from a QR code: `otpauth://totp/<issuer>:<label>?secret=...`
  /// with the `issuer`, `algorithm`, `digits` and `period` parameters.
  ///
  /// Throws:
  /// - [FormatException] if [label] or [issuer] has an unpaired surrogate.
  ///
  /// [kuf]: https://github.com/google/google-authenticator/wiki/Key-Uri-Format
  @override
  String get uri => $uri('totp', 'period', '${period.inSeconds}');

  /// Checks whether [code] is the OTP of the current period or of up to
  /// [window] periods before or after it, to allow for clock drift.
  ///
  /// Every candidate period is checked: it does not stop at the first match.
  /// Parse a code typed as text with `int.parse`; leading zeros do not
  /// matter.
  ///
  /// This method does not track prior uses. To prevent replay (RFC 6238
  /// section 5.2), the server must remember every accepted code for this
  /// authenticator until it leaves the window. Check and record each use
  /// atomically before granting access.
  ///
  /// Throws:
  /// - [ArgumentError] if [window] is negative.
  bool verify(int code, {int window = 1}) {
    if (window < 0) {
      throw ArgumentError('The window must not be negative');
    }
    int t, end, match = 0;
    t = currentTime ~/ _periodMS;
    end = t + window;
    for (t -= window; t <= end; ++t) {
      _setCounter(t);
      match |= super.value() == code ? 1 : 0;
    }
    return match == 1;
  }

  /// Writes the period number [t] into [counter] as 8 big-endian bytes.
  ///
  /// It divides instead of shifting: on the web `>>>` keeps only 32 bits.
  @pragma('vm:prefer-inline')
  void _setCounter(int t) {
    for (int i = 7; i >= 0; --i, t ~/= 256) {
      counter[i] = t & 0xFF;
    }
  }

  /// Adjust the internal clock with the parameter [delta] - the difference in
  /// milliseconds between the actual clock and the current system clock.
  void adjustClock(int delta) {
    _timeDelta = delta;
  }

  /// Zeroes this object's copies of the [secret], closes [stream] and makes
  /// it unusable: later code generation and calls to [verify], [secret] and
  /// [uri] throw a [StateError]. Calling it again does nothing more.
  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
    super.dispose();
  }
}
