---
name: optimize
description: Measured playbook for making a hashlib hot path faster: VM/dart2js/wasm costs, what paid off, traps, proof. Read before optimizing a sink, a _32bit twin or a KDF loop, "make it faster", or "push the algorithm further".
argument-hint: "<algorithm or file>"
---

# Optimize: measured lessons, not folklore

Every claim here was measured. Each one says where it came from: **[hashlib]**
claims cite the commit; **[convertlib]** claims were measured on the sibling
codec library (AOT on x64, Dart 3.14) and transfer because they
are about the compilers, not the algorithm. Re-measure before relying on a
number, but start from these.

**Add to this file.** When an optimization lands (or fails), record what was
tried, the measured delta, and the machine, in the matching section. Most old
optimization commits here (`Optimize Blake2b for 32bit`, `Optimize HMAC
runtime`, `Add benchmarks and optimize md5`) recorded no numbers, and that
knowledge is lost. Put the numbers in the commit message too.

## 1. Workflow

1. **Know which machine you are optimizing.** A `_64bit` file runs on the VM
   only; a `_32bit` twin runs on dart2js **and dart2wasm** (the dispatchers
   pick it on `dart.library.js_interop`). VM numbers say nothing about a
   `_32bit` change. See section 5.
2. **Find the bound first.** Convert throughput to cycles per byte and
   compare with the reference C implementation's published figure. Far off
   means something is stalling: an allocation, a call that did not inline, a
   division, or a dependency chain.
3. **Prototype in a scratch harness** outside the repo that only imports
   `dart:typed_data`: the current code as `v0`, the variants, an equality
   check against the cited test vectors, then timing. Compile with
   `dart compile exe` (AOT); JIT ranks differently.
4. **Confirm in the real build** with `benchmark/<algo>.dart` compiled to an
   exe, before vs after, interleaved (benchmark skill). The harness only ranks
   ideas: whole-program AOT inlines differently (section 2).
5. **Prove identical output and keep coverage at 100%** (section 6).

## 2. What things cost on the VM (AOT, x64)

| Operation | Cost |
|---|---|
| `x ~/ d`, `d` a variable | ~1.65 ns: a hardware `idiv` [convertlib] |
| `x ~/ d`, `d` a compile-time constant | ~0.8 ns: the VM multiplies [convertlib] |
| `(x * m) >>> e`, a multiply-shift | ~0.5 ns [convertlib] |
| a call that is not inlined | several ns: it can cost more than the work [convertlib] |
| a `sublist` or new typed-data view | an allocation: never in a per-block loop [hashlib] |

- **No allocation in the loop.** scrypt got ~10x faster [hashlib, ff96e8d]
  by removing the per-block `sublist(0)` copy and the
  `buffer.asUint32List(offset, 16)` views from BlockMix, preallocating
  `inp`/`out`/`t` once and swapping the `inp`/`out` references instead of
  copying. The same rule is why `BlockHashSink` exposes reusable `sbuffer`
  and `bdata` views: use them, do not create views per block.
- **Hoist state into `int` locals** inside `$update`, run the rounds on the
  locals, and write back once. Field and list accesses in the round body are
  loads and bounds checks every time.
- **Use the widest typed list that matches the word size.** Argon2 got faster
  [hashlib, c0a8ce9] when its memory moved from a `Uint8List` to a
  `Uint64List` (with a `Uint8List` view for the byte-oriented hashing).
  But wider is not automatically faster: [convertlib] measured `Uint64List`
  limbs with fewer operations beating `Uint32List` limbs with more. Count the
  operations, compare whole algorithms.
- **Typed stores truncate, except on dart2wasm through a view.**
  `uint32list[j] = x` keeps the low 32 bits on the VM and dart2js, so it
  replaces `& 0xFFFFFFFF` on the store [convertlib]. But dart2wasm skipped the
  truncation when a `Uint8List` *view* over a `Uint32List` buffer was stored
  an out-of-range value: cipherlib's GCM `counter[15]++` carried into the
  next byte and corrupted the keystream past 1 MiB, only on wasm (cipherlib
  4c199f3). Mask explicitly when storing through a view (`bdata`, `sbuffer`,
  any `.buffer.asXxxList()`), and run `dart test -P wasm`. Rotations always
  need the mask on the intermediate value:
  `((x << n) & _mask32) | (x >>> (32 - n))`.
- **`@pragma('vm:prefer-inline')` is a hint.** It helped `dart run`
  [hashlib, bef5e57], but [convertlib] measured small helpers called from a
  large function that is itself inlined twice *not* being inlined in the full
  benchmark build while a harness inlined them (Base-58 decode 1.6 to
  1.1 Gbps at 32 B until the helpers were written out by hand). In round
  functions, write the hot code out yourself; keep the pragma for one-line
  wrappers.
- **Shift instead of dividing by a power of 2.** `x >>> k` is one
  instruction; `x ~/ (1 << k)` also corrects for the sign. Base-85 decoding
  got 7-17% faster from `~/ 256` to `>>> 8` alone [convertlib].
- **All 64 bits are usable on the VM.** `int` wraps modulo 2^64 and `>>>`
  is unsigned, so 64-bit rotations need no masking. Write 2^63 - 1 as
  `-1 >>> 1`: dart2js rejects a 64-bit literal even in code it never runs.
- **PBKDF2 is bound by the hash's compression.** PBKDF2-HMAC-SHA256 does 2
  compressions per iteration; a bare SHA-256 block costs ~640 ns, so 100k
  iterations cannot go below ~128 ms. Restoring saved HMAC states
  (`ChainingStateSink`) took it from 286 to 170 ms; restoring without
  `reset()` (which copied the IV only to overwrite it) and passing the inner
  hash to `$process` took it to 157 ms (SHA-512 226 -> 212, SHA-1
  111 -> 104). Calling `$finalize()` instead of `digest()` in the PBKDF2
  loop, to skip a `HashDigest` per hash, gained nothing [hashlib, C2].
- **64x64 -> 128 multiply: use the `mulhu` carry chain.** `rl = la*lb;
  t = ha*lb + (rl >>> 32); w = (t & m32) + la*hb; hi = ha*hb + (t >>> 32)
  + (w >>> 32); lo = (w << 32) | (rl & m32)` (no intermediate overflows)
  beat summing the three bit-32 terms into one `mid` by 9% at 5 MB and
  10% at 1 KB in rapidhash; `lo = a * b` (5 multiplies) tied. Return the
  `lo ^ hi` fold directly; do not stash `hi` in a top-level variable
  (the maintainer rejects runtime globals) [hashlib, rapidhash review].
- **Write a short digest byte by byte.** `Uint8List.fromList([h >>> 56,
  ...])` builds a growable list first; 8 stores into `Uint8List(8)` took
  rapidhash at 10 B from 670 to 1270 Mbps (AOT) [hashlib, rapidhash
  review].
- **`setRange` only between typed lists.** Copying input into the block
  buffer with `buffer.setRange(..., chunk, start)` won 5-13% at 10 B-1 KB
  when `chunk` was a `Uint8List` (memmove), but lost 16-25% to a plain
  byte loop when it was a `List<int>` (what `string()`'s `codeUnits` and
  the benchmarks pass). Branch on `chunk is Uint8List`. On dart2js it lost
  5-15% even for `Uint8List`, so the `_32bit` twin keeps the loop.
  Assembling 64-bit words straight from a `List<int>` (no copy) gained 25%
  there but cost 12% on 1 KB `Uint8List` input; rejected [hashlib,
  rapidhash review; AOT and node on Windows x64, Dart 3.14].
- **Per-instance state beats per-call setup.** HMAC creates a fresh
  `HMACSink` per `createSink()` instead of resetting a shared one, which
  also let `HMAC` become `const` [hashlib, ad16bb7]. Check where the setup
  cost sits before optimizing the loop.

## 3. Patterns for the web (`_32bit` twins)

- **Never `BigInt` in a hot path.** Argon2's web compression function used
  `BigInt` for the 64-bit multiply; replacing it with 16-bit limbs, keeping
  every intermediate below 2^53, made it ~15x faster on JS with
  byte-identical output [hashlib, 205d0f4]. Poly1305's 32-bit twin dropped
  `BigInt` the same way (bc6b75b).
- **32x32 -> 64 multiply via 16-bit limbs.** Copy `_mul32`/`_mulLow32` from
  `lib/src/core/uint64.dart`: four 16x16 partial products, all below 2^53.
  `_mul32` returns the low half and leaves the high half in a top-level
  `_mulHigh`, which avoids allocating a pair per multiply.
- **Use the `Uint64` register class, allocated once.** For SHA-512 and
  Keccak, `Uint64` registers (hi/lo fields) were ~1.5-1.9x faster on node
  than index-based helpers over a `List<int>` [hashlib, 3284544]. Allocate
  the registers as fields in the constructor, never inside `$update`.
- **Index separate lists, not one list with an `|` offset.** bcrypt read
  its four S-boxes from one 1024-word `Uint32List` as `s[0x100 | x]`; four
  256-word views read as `s1[x]` made a Blowfish harness 224 -> 57 ms on
  node (~4x) and 55 -> 52 ms on the VM. `s[0x100 + x]` was no better, and
  hoisting P into 18 locals or masking `l`/`h` to 32 bits gained nothing.
  In the real build, cost 10 went 61.4 -> 50.8 ms on the VM together with
  inlining the closure (C5) [hashlib, bcrypt review]. The round is
  latency-bound at ~10 cycles (index, load, add/xor/add, xor), so only the
  address path was left to shorten.
- **One routine with constant arguments, if it inlines.** bcrypt's key
  expansion (salt XOR) and cost rounds (no salt) now share one `_fill` that
  takes the salt words; the rounds pass `0`. Without `prefer-inline` it was
  4% slower (cost 10: 50.8 -> 52.9 ms); with it, the zero XORs and swaps fold
  away and it ties the two hand-written copies [hashlib, bcrypt review].
- **Detect dart2js with a constant:** `identical(1, 1.0)` is true only on
  dart2js and every compiler folds it, so `_isJS ? slowExact : fast`
  costs nothing on the VM.

## 4. Benchmarking traps

- **Three standard conditions, all of them matter.** `benchmark/<algo>.dart`
  runs 5MB×10, 1KB×5000 and 10B×100000. Short inputs are the real use for
  HMAC, OTP and UUIDs; a change that wins at 5MB and loses at 10B is a
  trade-off for the maintainer, not a win.
- **A single-algorithm exe is monomorphic; real programs are not.** When one
  list type reaches a loop, AOT devirtualizes `[]` and the loop looks fast.
  One call with another list type (a plain `List<int>`, `codeUnits`) made
  every `input[i]` an interface call: Base-45 encoding fell from 4.0 to
  2.2 Gbps at 1 MB [convertlib]. `$update` receives whatever the caller
  passes; add a mixed-type call before measuring.
- **A harness shifts by ~10%** when you add variants (code layout, global
  type flow) [convertlib]. Compare only within one exe, run twice, alternate
  the order.
- **Node's clock is coarse: time at least ~200 ms per measurement.** A
  10B×100000 run takes ~26 ms on node, and the rates came out in steps
  (286, 296, 308, 320 Mbps): a fake 7% Adler-32 regression. With 2,000,000
  iterations the gap was +2%, noise [hashlib, C3 review].
- **Constant inputs hide data-dependent branches.** Benchmark random data too.
- **Equality first, timing second.** A wrong constant can still produce
  correct output through a fix-up path, only slower; if a variant is
  inexplicably slow, check its constants.
- **KDF cost is set by parameters.** Benchmark Argon2, scrypt, bcrypt and
  PBKDF2 at the `security` presets users actually pick, not toy costs whose
  setup dominates.

## 5. The web is two other machines

**dart2js** (node):

- Integers are doubles: exact below 2^53; bitwise operators truncate to
  32 bits. Use `x * 2^s`, not `x << s`, once a value can pass 2^32.
- **Below 2^32, shifts are safe on the web too**, so `<<`, `|`, `&` and `>>>`
  give exact results as long as every intermediate stays under 2^32.
- **Bitwise results are unsigned.** `-1 | x` is 4294967295, not negative, so
  a `>= 0` validity test on a bitwise result passes bad values on node while
  the VM catches it. Test the bit: `(v & 0x80000000) == 0` [convertlib].
- `x ~/ d` on operands above 2^31 takes a slow path [convertlib].
- Measure with `dart compile js -O2 benchmark/<algo>.dart -o build/b.js`
  and `node build/b.js`. Leave web code alone unless node wins at every size.
- **Long unrolled loop bodies make V8 bimodal.** MD2 with its 48-byte state
  in locals and each round's 48 steps written out (18 rounds still looped)
  ran 77-83 Mbps or 44 Mbps per node process (about 1 in 3 slow), vs a steady
  63 for the plain loop; `--no-use-osr`, `--no-maglev` or
  `--no-concurrent-recompilation` each made every run fast, so it is
  concurrent OSR of the big loop body. Unrolling the 18 rounds too (no back
  edge) was 10x slower: V8 would not optimize the function. Run a node
  benchmark in 6+ separate processes before trusting one number. The VM took
  the locals version (+8-11% AOT), the web kept the loop via an
  `md2_64bit`/`md2_32bit` twin [hashlib, MD2 review].

**dart2wasm** (Chrome, `dart test -P wasm`):

- It has 64-bit integers, but the dispatchers send it to the `_32bit` twin
  (`dart.library.js_interop` is true there). Whether the `_64bit` code would
  be faster on wasm is unmeasured; measure before changing a dispatcher.
- Its numbers swing with code shape: [convertlib] saw a scan copied into a
  harness rank opposite to the same scan called from the library, and a
  dispatch moved from `=>` into an early `if` cost 36% on short input. Trust
  only end-to-end A/B runs of the public API, alternating versions.

## 6. Proving it

- **Output must be byte-identical.** Run the algorithm's vector tests, its
  `test/compare/` differential test, and for a `_32bit` change the twin test
  that compares `_32bit` against `_64bit` on the VM
  (`test/sha512_32bit_test.dart`, `keccak_32bit_test.dart`,
  `xxh_32bit_test.dart`, `poly1305_32bit_test.dart`). If the changed path has
  no such test, add one whose expected values come from the baseline build or
  a cited external implementation, never from the new code.
- **Run node and wasm for any `_32bit` change:** `dart test -p node`, then
  `dart test -P wasm` in its own command. Many vector tests are `vm-only`,
  so a green node run can be green-by-skip; `test/xxh_web_test.dart` is the
  pattern for running vectors on every platform.
- **Coverage stays at 100%.** `sh scripts/coverage.sh`, then
  `dart run tool/check_coverage.dart`. A new rare branch (a carry, a
  partial block, a fix-up) needs a fixed input that reaches it; find one by
  brute-force search with an instrumented scratch copy, and add it as a named
  test with an externally sourced expected value.
- **Windows:** `dart` is a `.bat` shim, so `cmd` mangles `^`, `!` and `>` in
  `--name` regexes. Use plain alternations of substrings.
