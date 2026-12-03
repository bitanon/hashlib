// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:otp/otp.dart' as otp;

import '_base.dart';

// package:otp takes the secret as base32 text and decodes it on every call,
// so hashlib decodes the same text on every call too.
const secret = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

/// One 6-digit TOTP-SHA1 code for the current time per run.
class HashlibBenchmark extends SyncBenchmark {
  HashlibBenchmark() : super('hashlib', 0);

  @override
  dynamic run() => TOTP(fromBase32(secret)).value();
}

class OtpBenchmark extends SyncBenchmark {
  OtpBenchmark() : super('otp', 0);

  @override
  dynamic run() {
    return otp.OTP.generateTOTPCode(
      secret,
      DateTime.now().millisecondsSinceEpoch,
      algorithm: otp.Algorithm.SHA1,
      isGoogle: true,
    );
  }
}

void main() async {
  print('--------- TOTP-SHA1 ----------');
  for (final b in [HashlibBenchmark(), OtpBenchmark()]) {
    final m = b.measure();
    print('${b.name}: ${m.rate.round()} codes/s');
  }
}
