import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void otherHashes() {
  section('RIPEMD, SM3, Streebog and Whirlpool');
  hashApi(ripemd128, 16, sum: ripemd128sum);
  hashApi(ripemd160, 20, sum: ripemd160sum);
  hashApi(ripemd256, 32, sum: ripemd256sum);
  hashApi(ripemd320, 40, sum: ripemd320sum);
  hashApi(sm3, 32, sum: sm3sum);
  hashApi(streebog256, 32, sum: streebog256sum);
  hashApi(streebog512, 64, sum: streebog512sum);
  hashApi(whirlpool, 64, sum: whirlpoolsum);

  final sinks = <String, HashDigestSink>{
    'StreebogHash': StreebogHash(32),
    'WhirlpoolHash': WhirlpoolHash(),
  };
  sinks.forEach((name, sink) {
    run(name, () {
      sink.add(data);
      return sink.digest().hex();
    });
  });
}
