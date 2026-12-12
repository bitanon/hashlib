import 'package:hashlib/hashlib.dart';

import '../harness.dart';
import 'hash_api.dart';

void checksums() {
  section('Checksums');
  hashApi(adler32, 4);
  check('adler32code', adler32code(text), adler32.string(text).number(32));

  hashApi(crc16, 2);
  hashApi(crc32, 4);
  hashApi(crc64, 8, sum: crc64sum);
  check('crc16code', crc16code(text), crc16.string(text).number(16));
  check('crc32code', crc32code(text), crc32.string(text).number(32));
  check('crc64code', crc64code(text), crc64.string(text).number());

  // the int of a byte list, without a digest
  check('Adler32.code', const Adler32().code(text), adler32code(text));
  check('adler32.codeBytes', adler32.codeBytes(data),
      adler32.convert(data).number(32));
  check(
      'crc16.codeBytes', crc16.codeBytes(data), crc16.convert(data).number(16));
  check(
      'crc32.codeBytes', crc32.codeBytes(data), crc32.convert(data).number(32));
  check('crc64.codeBytes', crc64.codeBytes(data), crc64.convert(data).number());

  // every named preset, through the class, the code and the sum functions
  final crc16Presets = [
    CRC16Params.ansi,
    CRC16Params.arc,
    CRC16Params.arinc,
    CRC16Params.arinc453,
    CRC16Params.augCcitt,
    CRC16Params.autosar,
    CRC16Params.bluetooth,
    CRC16Params.buypass,
    CRC16Params.ccitt,
    CRC16Params.ccittFalse,
    CRC16Params.cdma2000,
    CRC16Params.cms,
    CRC16Params.dds110,
    CRC16Params.dectR,
    CRC16Params.dectX,
    CRC16Params.dnp,
    CRC16Params.en13757,
    CRC16Params.genibus,
    CRC16Params.gsm,
    CRC16Params.ibm,
    CRC16Params.ibm3740,
    CRC16Params.ibmSdlc,
    CRC16Params.iso,
    CRC16Params.kermit,
    CRC16Params.lha,
    CRC16Params.lj1200,
    CRC16Params.m17,
    CRC16Params.maximDow,
    CRC16Params.mcrf4xx,
    CRC16Params.modbus,
    CRC16Params.nrsc5,
    CRC16Params.opensafetyA,
    CRC16Params.opensafetyB,
    CRC16Params.profibus,
    CRC16Params.riello,
    CRC16Params.spiFujitsu,
    CRC16Params.t10Dif,
    CRC16Params.teledisk,
    CRC16Params.tms37157,
    CRC16Params.umts,
    CRC16Params.usb,
    CRC16Params.x25,
    CRC16Params.xmodem,
  ];
  final crc32Presets = [
    CRC32Params.aal5,
    CRC32Params.adccp,
    CRC32Params.aixm,
    CRC32Params.autosar,
    CRC32Params.base91C,
    CRC32Params.base91D,
    CRC32Params.bzip2,
    CRC32Params.castagnoli,
    CRC32Params.cdRomEdc,
    CRC32Params.cksum,
    CRC32Params.dectB,
    CRC32Params.ieee,
    CRC32Params.interlaken,
    CRC32Params.iscsi,
    CRC32Params.iso,
    CRC32Params.isoHdlc,
    CRC32Params.jamcrc,
    CRC32Params.koopman,
    CRC32Params.mef,
    CRC32Params.mpeg2,
    CRC32Params.nvme,
    CRC32Params.pkzip,
    CRC32Params.posix,
    CRC32Params.v42,
    CRC32Params.xfer,
    CRC32Params.xz,
  ];
  final crc64Presets = [
    CRC64Params.ecma,
    CRC64Params.goEcma,
    CRC64Params.goIso,
    CRC64Params.iso,
    CRC64Params.jones,
    CRC64Params.ms,
    CRC64Params.nvme,
    CRC64Params.redis,
    CRC64Params.we,
    CRC64Params.xz,
  ];
  var ok = 0;
  for (final p in crc16Presets) {
    final algo = CRC16(p);
    if (algo.convert(data).length == 2 &&
        algo.codeBytes(data) == algo.convert(data).number(16) &&
        crc16code(text, params: p) == algo.code(text)) {
      ok++;
    }
  }
  for (final p in crc32Presets) {
    final algo = CRC32(p);
    if (algo.convert(data).length == 4 &&
        algo.codeBytes(data) == algo.convert(data).number(32) &&
        crc32code(text, params: p) == algo.code(text)) {
      ok++;
    }
  }
  for (final p in crc64Presets) {
    final algo = CRC64(p);
    if (algo.convert(data).length == 8 &&
        algo.codeBytes(data) == algo.convert(data).number() &&
        crc64code(text, params: p) == algo.code(text) &&
        crc64sum(text, params: p) == algo.checksum(text)) {
      ok++;
    }
  }
  check('CRC presets', ok,
      crc16Presets.length + crc32Presets.length + crc64Presets.length);

  // custom parameters
  hashApi(CRC16(CRC16Params(0x1021, seed: 0xFFFF, reversed: true)), 2);
  hashApi(CRC32(CRC32Params(0x1EDC6F41, xorOut: 0xFFFFFFFF)), 4);
  hashApi(CRC64(CRC64Params(0x1B, reversed: true)), 8);
  hashApi(
      CRC64(
          CRC64Params.hex(poly: '42f0e1eba9ea3693', seed: 'ffffffffffffffff')),
      8);
  run('CRC64Params fields', () {
    const p = CRC64Params.ecma;
    return [
      p.name,
      p.high,
      p.low,
      p.seedHigh,
      p.seedLow,
      p.xorOutHigh,
      p.xorOutLow,
      p.reversed
    ];
  });
  run('CRC32Params fields', () {
    const p = CRC32Params.castagnoli;
    return [p.name, p.poly, p.seed, p.xorOut, p.reversed];
  });
  check('CRC32.params', CRC32(CRC32Params.xz).params, CRC32Params.xz);
}
