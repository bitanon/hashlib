// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/codecs.dart';
import 'package:hashlib/hashlib.dart';
import 'package:otp/otp.dart' as otp;

import 'package:microbench/microbench.dart';

import '_common.dart';

// package:otp takes the secret as base32 text and decodes it on every call,
// so hashlib decodes the same text on every call too.
const secret = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

/// One 6-digit TOTP-SHA1 code for the current time per run.
class HashlibBenchmark extends SyncBenchmark {
  HashlibBenchmark() : super('hashlib', 0);

  @override
  Object? run() => TOTP(fromBase32(secret)).value();
}

class OtpBenchmark extends SyncBenchmark {
  OtpBenchmark() : super('otp', 0);

  @override
  Object? run() {
    return otp.OTP.generateTOTPCode(
      secret,
      DateTime.now().millisecondsSinceEpoch,
      algorithm: otp.Algorithm.SHA1,
      isGoogle: true,
    );
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<String>(
        'TOTP',
        ['Per second'],
        (column) => column,
        {
          'TOTP-SHA1': (_) => [HashlibBenchmark(), OtpBenchmark()]
        },
        metric: Metric.rate,
      );
    });
