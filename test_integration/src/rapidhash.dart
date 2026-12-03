import 'dart:convert';

import 'package:hashlib/hashlib.dart';

import 'common.dart';

void rapidhashApi() {
  section('Rapidhash');
  // rapidhash.h @ 1ae7842 (v3); see test/fixures/rapidhash_vectors.dart
  check('empty', rapidhashSum(''), '338dc4be2cecdae'); // no leading zero
  check('empty digest', rapidhash.convert([]).hex(), '0338dc4be2cecdae');
  check('UTF-8', rapidhashSum('Hello, World!', utf8), '75bff66af6ba4d5b');
  check('337 bytes', rapidhash.convert(data).hex(), 'ff813c213a6713ec');
  check('337 bytes, seed=0x9E3779B1', Rapidhash(0x9E3779B1).convert(data).hex(),
      'd9bd179eb0fd5940');
  check('code', rapidhashCode(text), rapidhash.string(text).number());
  check('name', rapidhash.name, 'Rapidhash');
}
