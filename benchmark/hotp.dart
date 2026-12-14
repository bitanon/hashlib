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

/// One 6-digit HOTP-SHA1 code per run, for a new counter each time.
class HashlibBenchmark extends SyncBenchmark {
  int counter = 0;

  HashlibBenchmark() : super('hashlib', 0);

  @override
  Object? run() {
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
  Object? run() {
    return otp.OTP.generateHOTPCode(
      secret,
      ++counter,
      algorithm: otp.Algorithm.SHA1,
      isGoogle: true,
    );
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<String>(
        'HOTP',
        ['Per second'],
        (column) => column,
        {
          'HOTP-SHA1': (_) => [HashlibBenchmark(), OtpBenchmark()]
        },
        metric: Metric.rate,
      );
    });
