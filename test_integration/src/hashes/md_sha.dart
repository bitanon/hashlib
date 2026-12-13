import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void mdAndSha() {
  section('MD and SHA-1/SHA-2');
  hashApi(md2, 16, sum: md2sum);
  hashApi(md4, 16, sum: md4sum);
  hashApi(md5, 16, sum: md5sum);
  hashApi(sha1, 20, sum: sha1sum);
  hashApi(sha224, 28, sum: sha224sum);
  hashApi(sha256, 32, sum: sha256sum);
  hashApi(sha384, 48, sum: sha384sum);
  hashApi(sha512, 64, sum: sha512sum);
  hashApi(sha512t224, 28, sum: sha512t224sum);
  hashApi(sha512t256, 32, sum: sha512t256sum);
  check('md5sum uppercase', md5sum(text, Codecs.utf8, true),
      md5sum(text).toUpperCase());
}
