// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:otp/otp.dart' as otp;

import '_base.dart';

// package:otp takes the secret as base32 text and decodes it on every call,
// so hashlib decodes the same text on every call too.
const secret = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

/// One 6-digit HOTP-SHA1 code per run, for a new counter each time.
class HashlibBenchmark extends SyncBenchmark {
  int counter = 0;

  HashlibBenchmark() : super('hashlib', 0);

  @override
  dynamic run() {
    final c = ++counter;
    return HOTP(
      fromBase32(secret),
      counter: [for (int s = 56; s >= 0; s -= 8) (c >>> s) & 0xFF],
    ).value();
  }
}

class OtpBenchmark extends SyncBenchmark {
  int counter = 0;

  OtpBenchmark() : super('otp', 0);

  @override
  dynamic run() {
    return otp.OTP.generateHOTPCode(
      secret,
      ++counter,
      algorithm: otp.Algorithm.SHA1,
      isGoogle: true,
    );
  }
}

void main() async {
  print('--------- HOTP-SHA1 ----------');
  for (final b in [HashlibBenchmark(), OtpBenchmark()]) {
    final m = b.measure();
    print('${b.name}: ${m.rate.round()} codes/s');
  }
}
