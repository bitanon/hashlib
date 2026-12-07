// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// Differential vectors from pyca/bcrypt 5.1.0 (`py -3 -I`, CPython 3.14.5):
//
//   import bcrypt
//   def pw(n): return bytes((i * 53 + n) % 255 + 1 for i in range(n))
//   def salt(n): return bytes((i * 29 + n * 7) & 0xFF for i in range(16))
//   # b64 = bcrypt's base64 (alphabet ./A-Za-z0-9, no padding)
//   cases = [("2b", 4, n) for n in range(73)]
//   cases += [(v, c, n) for v in ("2a", "2y")
//             for c, n in ((4, 0), (4, 31), (5, 72))]
//   cases += [("2b", 5, 1), ("2b", 6, 50)]
//   for v, c, n in cases:
//       s = f"${v}${c:02d}${b64(salt(n))}".encode()
//       print(n, bcrypt.hashpw(pw(n), s).decode())
//
// Passwords use bytes 1..255 (no NUL; non-ASCII included) at every length
// from 0 to 72, the most bcrypt reads.
const bcryptVectors = [
  [0, r'$2b$04$./y4T1QPpqtm/QG9VFkUquVP1ag77IqJePeooWerAdhq.WtlaE6PG'],
  [1, r'$2b$04$/wP/VlsWrbJtBAjEW2Abse8FW5Xxmw5.K83dF/wxnJoImYRUxu37u'],
  [2, r'$2b$04$BgrGXWIdtLl0Cx/LYmciuODtacNiTC0cSF/5g6DsXmLDgtU4hIpQy'],
  [3, r'$2b$04$DRHNZGkku8B7EhbSaW4pw.KPc9eaNxEgIpc5lESVbOPs/i9F71WQ6'],
  [4, r'$2b$04$FBjUa3ArwsaCGR3ZcHUwxuK1DNJ2u77uIiUTBPF1frlLa9dQ36geW'],
  [5, r'$2b$04$Gy/bcncyyc2JICTgd3w3zeEXkoT.lR6T1ZJx9yjJ/hh5/OTf3sAEa'],
  [6, r'$2b$04$IibieX450NSQJyvnfoN.1OFAyaSpPiC8jJ.tWZLSW1Q2ejc6K5yES'],
  [7, r'$2b$04$KS3pgIVA19uXLjLuhYpF3.Zm7u5BZ/h1nG9IPkog0sOqHVO9NDeYK'],
  [8, r'$2b$04$MDTwh4xH3eKeNTn1jJFM4uLK0P97BjyKLaHZc10WwK4txN5HlmIyG'],
  [9, r'$2b$04$Nzv3jpNO5OmlPED8k5hT6eD/wBahoi1.E8M5KD3A5yqGPvNUlUOe.'],
  [10, r'$2b$04$PkM.lZpV7/CsQ0gDmp9a8OJ.Z/2vP7BbaJIF5SrLVhiD5D448rTjm'],
  [11, r'$2b$04$RUoFnKFc8vezSk8KoaZh..FVxQtl71XfIIuVDwy2sT56RQgcuuQIK'],
  [12, r'$2b$04$TFEMo6hj.f66UVYRqK1o/unZQ0nEUBRi3EGkUBtYlXaBnHfXQeY/.'],
  [13, r'$2b$04$U1gTqq9qAQXBWF0Yr7RvBeLe3kwGQWYWqO8NxtT7AoWYVS.gKkBQe'],
  [14, r'$2b$04$Wl8asbZxCAzIX2Qftrt2DO/Jw14TnTxpUV4hQfSN2iIYH1rfTxWFa'],
  [15, r'$2b$04$YWYhuL14DxPPZmsmvcJ9F.JvVhxBESFza2Hc6j79tyt1ChyWZUOIG'],
  [16, r'$2b$04$aG0ov8O/FhrWbXItxMiEGugcmHXOXcmVyXlVR88G4Kl3gdD004h6m'],
  [17, r'$2b$04$b3QvxsqGHSHddHk0y9.LIenCeCLrHVOPsagYYfkoD05I5cIlsMxnW'],
  [18, r'$2b$04$dns2zdGNJCjke4A70taSKOBD9QDecpw9EsVT5fkutEA7hfsnZp/9e'],
  [19, r'$2b$04$fYI91NiUKz/rgodC2d2ZM.E9pSa2kaG3LhB5xLft9oRcarWP2p65C'],
  [20, r'$2b$04$hIlE2u.bMjbyiY5J4.SgNusWkdpGzL3SOs5oyQHS2mS52j6SLj3v6'],
  [21, r'$2b$04$i5BL4eaiOT35kJVQ5uunPemi.4iBdMgZI8u7dgYFYIaxfll3FMW1i'],
  [22, r'$2b$04$kpdS6O2pQEUAl5xX7fKuROP0aVf3ZefS4XmmEzVxZajrrn3FoBwBu'],
  [23, r'$2b$04$mZ5Z8/SwR0wHnqNe9Pm1T.xu565SBhrWrPieMlSk7YXPfwlxBck1W'],
  [24, r'$2b$04$oKVg9vu3TlMOpapl/AC8UukmUMgcEUDIo35LD2y47.WLh2Pphk0t.'],
  [25, r'$2b$04$p6xn/gL.VVoVrLFsAwfDWeADQIq3UudE7dkMQ2Uzyk2PHNUlyPL16'],
  [26, r'$2b$04$rrNuBQnFXGEcs7hzCg7KYOZ23uZR8teDhBIfobkxzgl8uyojrrQhK'],
  [27, r'$2b$04$tbp1DBDMY2gjur96ERXRa.VvsanRhcQX/8BALUV2REsUbNoKRr7Ba'],
  [28, r'$2b$04$vMF8ExfTam8qwcWBGBzYbuXJ6SvARG05iKR7j3FewcLiX3S4H8P6y'],
  [29, r'$2b$04$w8eDGh7acXYxyMyIHyPfde7ayz2Wj.kzJPC10/yVxfTzA8YOrEAuq'],
  [30, r'$2b$04$ys6KISXheH04z9OPJirmfOyehxZEukN1IOhvEyvA9Hlbq5/6VnSHm'],
  [31, r'$2b$04$0dWRKCzof4R/1tqWLTHth.KSr1UsJzTLMOoXzrIJvl/a4X6sq.ib.'],
  [32, r'$2b$04$2NyYLzPvhotG3OGdNDj0iuTWmIjsgbSsSZR8zaUsKZ3W6c3WW53te'],
  [33, r'$2b$04$3uOfNjr2jZJN5.ikO0/7kefISlCsDRf5lBTrEQFgnLLYZOfUN.d5e'],
  [34, r'$2b$04$5eqmPUH9lJlU6v.rQkcCmOKhPMUhUeoAggNo9qO79snhTuXvvkNFu'],
  [35, r'$2b$04$7PGtREkEm6Bb8faySU4Jo.WX1ZFwB3DfHkRKKz448/ojYVOC82ase'],
  [36, r'$2b$04$9/i0S1ALoqdi.P25UFUQpuli2v8G5rV3sT./pp1QWcbXtK6GO/Cwq'],
  [37, r'$2b$04$.w.7UlcSqa5pAATAV1wXreoSFzml46F5nYekegR1EuVmN5e2GGSFu'],
  [38, r'$2b$04$AgbCWV4ZsLVwBwvHXmMetOU8/6lnEaAU2eHQrq7QbuOahMfaPdu52'],
  [39, r'$2b$04$CQ3JYGUgt7x3DhLOZWolv.hpYqgrAaORiCH1Bcmz10xgu89A0FoWG'],
  [40, r'$2b$04$EBTQZ2wnvsK.FRnVbHEswuel.sfSlqUjasRFDGGzhD/.83FBiOmHO'],
  [41, r'$2b$04$FxvXbnMuxcmFHCDcc3gzyevBtUbNmdxOne/62kh50twKS3i8xAx6.'],
  [42, r'$2b$04$HiLedXo1zNCMIyfjen860OHFZ7lFc1luTXW2NGMs.x.XMZarLJl3y'],
  [43, r'$2b$04$JSnlfIE809eTKi7qgYZB2.R4hr.ASCALRW/DfEjVYwVV0YIfFEQym'],
  [44, r'$2b$04$LDDsg4hD2t6aMTXxiI1I3uxzsJMH3s9JPs/TBgeKjiBmhzBYJ7Fdu'],
  [45, r'$2b$04$Mzfzio9K4OWhODz4j5RP5edlhZFg6Tyfh3RhS23cOPE8x1NiYp72q'],
  [46, r'$2b$04$Oj76kZZR6.yoP0Q/lptW7OQiBdBasAgt/hQlXTWIe.GPfFdxGEtTK'],
  [47, r'$2b$04$QUYBmJ1Y7vOvRksGnaJd9.EwzfxNdTsZSmi5Eb2XVe42JbGZecIBi'],
  [48, r'$2b$04$SE0In6Rf9fq2TVINpKlk.u0eQFvije8TxqzDs88JRdECObRlmB8om'],
  [49, r'$2b$04$T1QPpqtm/QG9VFkUq7BrAeYESdBfpb08BhssxFTt3aivaQZo/0y1u'],
  [50, r'$2b$04$VlsWrbJtBAjEW2AbsrdyCOztdS7qTecJ8JssJCUv1K/86Z2C5LrJy'],
  [51, r'$2b$04$XWIdtLl0Cx/LYmciub55E.FKEYwviDpJTpt56WTSJMomX5os9JB5K'],
  [52, r'$2b$04$ZGkku8B7EhbSaW4pwMSAFuTwqtOlYEgFcpqwG9k5lJkd6llBv9QZK'],
  [53, r'$2b$04$a3ArwsaCGR3ZcHUwx8uHHeRXswjtTzZTYl5rPfBjyHWkpTOUCJtLm'],
  [54, r'$2b$04$cncyyc2JICTgd3w3ztKOJOjWsNcrNIt63TyNi65DnxB3mjNiU4bzO'],
  [55, r'$2b$04$eX450NSQJyvnfoN.1dmVL.A4lvLoVmLGxzccPPqsVqjS7LRX0MV02'],
  [56, r'$2b$04$gIVA19uXLjLuhYpF3.CcMur7FzbTSuXVGGfgq4kVY.D.ubynpt.3u'],
  [57, r'$2b$04$h4xH3eKeNTn1jJFM4uejOe4rMCb1kbhjYPOCRBcHnx125K.OQPzA.'],
  [58, r'$2b$04$jpNO5OmlPED8k5hT6e6qQOA3fz4DMh1mJWZQHmgyd.QJU/C0leuVi'],
  [59, r'$2b$04$lZpV7/CsQ0gDmp9a8PWxS.XXBU0elOv5kgQUPYprmmvzelRC7r8jO'],
  [60, r'$2b$04$nKFc8vezSk8KoaZh./y4Tud3vX2.ppriUdST9pIfRxKJhBT3J5TOm'],
  [61, r'$2b$04$o6hj.f66UVYRqK1o/wP/VeKgZ8a1Rp2NpGVg9aARAsoNd0KQzWq2m'],
  [62, r'$2b$04$qq9qAQXBWF0Yr7RvBgrGXObtH9.s4GnGLhLBQ.vqNQCW/dhdCRgye'],
  [63, r'$2b$04$sbZxCAzIX2Qftrt2DRHNZ.vNQZwU3J6DPbzitiwQf1V9BUifZIFm2'],
  [64, r'$2b$04$uL14DxPPZmsmvcJ9FBjUauteIgSY/mp66Q5m4Iz63h6xuKNC4Cs9a'],
  [65, r'$2b$04$v8O/FhrWbXItxMiEGy/bceNJgWLVC1fWy/gepSxnwtvXx1J6zpGCO'],
  [66, r'$2b$04$xsqGHSHddHk0y9.LIibieO//qizuG3wFWT67i7Kxw88MxKwdVT9ny'],
  [67, r'$2b$04$zdGNJCjke4A70taSKS3pg.S.blI7JX3JM.TQprH3TcsJ1L3L0sk8i'],
  [68, r'$2b$04$1NiUKz/rgodC2d2ZMDTwhuUJNx8XiCIXq2hzzOxPVe5nk20jA4S6C'],
  [69, r'$2b$04$2u.bMjbyiY5J4.SgNzv3jeirvqvywZFJAiAp/Ugosb0/RGAMH86Wa'],
  [70, r'$2b$04$4eaiOT35kJVQ5uunPkM.lOgf637jyhm1J4YTFZNSSGGvo/gR8Ptpq'],
  [71, r'$2b$04$6O2pQEUAl5xX7fKuRUoFn.Daw9EZBbX.DhJ7KReDtj0xY9uE7o2Ge'],
  [72, r'$2b$04$8/SwR0wHnqNe9Pm1TFEMouzy.5IukHQuKRAmXPgRN1A7tYrBMac4G'],
  [0, r'$2a$04$./y4T1QPpqtm/QG9VFkUquVP1ag77IqJePeooWerAdhq.WtlaE6PG'],
  [31, r'$2a$04$0dWRKCzof4R/1tqWLTHth.KSr1UsJzTLMOoXzrIJvl/a4X6sq.ib.'],
  [72, r'$2a$05$8/SwR0wHnqNe9Pm1TFEMouKKjXxPHUtoY8ToB17j0hgjZ9zS8V.9u'],
  [0, r'$2y$04$./y4T1QPpqtm/QG9VFkUquVP1ag77IqJePeooWerAdhq.WtlaE6PG'],
  [31, r'$2y$04$0dWRKCzof4R/1tqWLTHth.KSr1UsJzTLMOoXzrIJvl/a4X6sq.ib.'],
  [72, r'$2y$05$8/SwR0wHnqNe9Pm1TFEMouKKjXxPHUtoY8ToB17j0hgjZ9zS8V.9u'],
  [1, r'$2b$05$/wP/VlsWrbJtBAjEW2AbseRJtGfTu0/ncrS1V9a4Kjy14RsQKhE4a'],
  [50, r'$2b$06$VlsWrbJtBAjEW2AbsrdyCO42v4/T0JIUOz2Udp3h6VkGY59SedYlS'],
];

/// [password, encoded hash] pairs; each comment names the source.
const bcrypt2aVectors = [
  // http://cvsweb.openwall.com/cgi/cvsweb.cgi/Owl/packages/glibc/crypt_blowfish/wrapper.c?rev=HEAD
  (r"", r"$2a$06$DCq7YPn5Rq63x1Lad4cll.TV4S6ytwfsfvkgY8jIucDrjc8deX1s."),
  // https://stackoverflow.com/a/12761326/774398
  (
    r"ππππππππ",
    r"$2a$10$.TtQJ4Jr6isd4Hp.mVfZeuh6Gws4rOQ/vdBczhDx.19NFK0Y84Dle"
  ),
  // https://bitbucket.org/vadim/bcrypt.net/src/464c41416dc9/BCrypt.Net.Test/TestBCrypt.cs?fileviewer=file-view-default
  (r"", r"$2a$08$HqWuK6/Ng6sg9gQzbLrgb.Tl.ZHfXLhvt/SgVyWhQqgqcZ7ZuUtye"),
  (r"a", r"$2a$06$m0CrhHm10qJ3lXRY.5zDGO3rS2KdeeWLuGmsfGlMfOxih58VYVfxe"),
  (r"abc", r"$2a$06$If6bvum7DFjUnE9p2uDeDu0YHzrHM6tf.iqN8.yx.jNN1ILEf7h0i"),
  (
    r"abcdefghijklmnopqrstuvwxyz",
    r"$2a$06$.rCVZVOThsIa97pEDOxvGuRRgzG64bvtJ0938xuqzv18d3ZpQhstC"
  ),
  (
    r"~!@#$%^&*()      ~!@#$%^&*()PNBFRD",
    r"$2a$06$fPIsBO8qRqkjj273rfaOI.HtSV9jLDpTbZn782DC6/t7qT67P6FfO"
  ),
];

/// [password, encoded hash] pairs; each comment names the source.
const bcryptHighCostVectors = [
  (r"", r"$2a$10$k1wbIrmNyFAPwPVPSVa/zecw2BCEnBwVS2GbrmgzxFUOqW9dk4TCW"),
  (r"", r"$2a$12$k42ZFHFWqBp3vWli.nIn8uYyIkbvYRvodzbfbK18SSsY.CsIQPlxO"),
  (r"a", r"$2a$08$cfcvVd2aQ8CMvoMpP2EBfeodLEkkFJ9umNEfPD18.hUF62qqlC/V."),
  (r"a", r"$2a$10$k87L/MF28Q673VKh8/cPi.SUl7MU/rWuSiIDDFayrKk/1tBsSQu4u"),
  (r"a", r"$2a$12$8NJH3LsPrANStV6XtBakCez0cKHXVxmvxIlcz785vxAIZrihHZpeS"),
  (r"abc", r"$2a$08$Ro0CUfOqk6cXEKf3dyaM7OhSCvnwM9s4wIX9JeLapehKK5YdLxKcm"),
  (r"abc", r"$2a$10$WvvTPHKwdBJ3uk0Z37EMR.hLA2W6N9AEBhEgrAOljy2Ae5MtaSIUi"),
  (r"abc", r"$2a$12$EXRkfkdmXn2gzds2SSitu.MW9.gAVqa9eLS1//RYtYCmB1eLHg.9q"),
  (
    r"abcdefghijklmnopqrstuvwxyz",
    r"$2a$08$aTsUwsyowQuzRrDqFflhgekJ8d9/7Z3GV3UcgvzQW3J5zMyrTvlz."
  ),
  (
    r"abcdefghijklmnopqrstuvwxyz",
    r"$2a$10$fVH8e28OQRj9tqiDXs1e1uxpsjN0c7II7YPKXua2NAKYvM6iQk7dq"
  ),
  (
    r"abcdefghijklmnopqrstuvwxyz",
    r"$2a$12$D4G5f18o7aMMfwasBL7GpuQWuP3pkrZrOAnqP.bmezbMng.QwJ/pG"
  ),
  (
    r"~!@#$%^&*()      ~!@#$%^&*()PNBFRD",
    r"$2a$08$Eq2r4G/76Wv39MzSX262huzPz612MZiYHVUJe/OcOql2jo4.9UxTW"
  ),
  (
    r"~!@#$%^&*()      ~!@#$%^&*()PNBFRD",
    r"$2a$10$LgfYWkbzEvQ4JakH7rOvHe0y8pHKF9OaFgwUZ2q7W2FFZmZzJYlfS"
  ),
  (
    r"~!@#$%^&*()      ~!@#$%^&*()PNBFRD",
    r"$2a$12$WApznUOJfkEGSmYRfnkrPOr466oFDCaj4b6HY3EXGvfxm43seyhgC"
  ),
];
