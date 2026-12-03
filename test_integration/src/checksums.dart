import 'package:hashlib/hashlib.dart';

import 'common.dart';

void checksums() {
  section('Checksums');
  show('CRC16', crc16code(text));
  show('CRC16/XMODEM', crc16code(text, params: CRC16Params.xmodem));
  show('CRC32', crc32code(text));
  show('CRC32/Castagnoli', crc32code(text, params: CRC32Params.castagnoli));
  show('CRC64', crc64sum(text));
  show('Adler32', adler32code(text));
  // https://reveng.sourceforge.io/crc-catalogue/ check values of "123456789"
  check('CRC32 check', crc32code('123456789'), 0xCBF43926);
  check('CRC16/ARC check', crc16code('123456789'), 0xBB3D);
  // https://en.wikipedia.org/wiki/Adler-32#Example
  check('Adler32 "Wikipedia"', adler32code('Wikipedia'), 0x11E60398);
}
