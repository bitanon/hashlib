# Performance and platforms

hashlib is tuned for the Dart VM first, and runs the same code, with the
same output, on the web. This guide says what a call costs, how the
platforms differ, and how to measure your own case.
[BENCHMARK.md](../BENCHMARK.md) has the full tables, measured on the VM
with native (AOT) code, against other Dart packages.

## Small inputs cost more per byte

Every call pays a fixed cost to set up a sink, pad the last block and make
the digest. On large inputs that cost disappears; on short ones it is most
of the time. SHA-256 runs at about 210 MB/s on 2 MiB in BENCHMARK.md, and
at about 21 MB/s on 10-byte messages. HMAC hashes twice, inner and outer,
so its 10-byte rate is lower still.

To hash many short values, the algorithm matters less than the number of
calls. Join values into one input where the format allows it.

## Faster algorithms

On large inputs on the VM, from BENCHMARK.md:

- **BLAKE2b** is about three times as fast as SHA-256.
- **SHA-512** is about 1.6 times as fast as SHA-256, because it works on
  64-bit words. `sha512t256` gives a 32-byte digest at the same speed.
- **XXH3**, **XXH128** and **rapidhash** are the fastest of all, for uses
  with no attacker, as
  [Checksums and fast hashes](checksums-and-fast-hashes.md) explains.

Change the algorithm only where the other side can follow: a digest that
another system checks has to be the one it expects.

## Password hashes are slow on purpose

Argon2, scrypt, bcrypt and PBKDF2 take tens to hundreds of milliseconds by
design, and Argon2 and scrypt take as much memory as their parameters ask
for: 64 MiB for `Argon2Security.good`. In a Flutter app, run them away
from the UI thread, for example with `Isolate.run`, so the app does not
freeze. [Storing passwords](passwords.md#security-presets) explains how to
pick parameters for a time budget.

## App size and memory

Importing hashlib costs nothing: a compiled app holds only the algorithms
it calls. Each algorithm you call adds its code and tables to the
executable, from a few KiB for MD5 to about 130 KiB for a password hash.
A call frees its working memory when it returns. The README's
[memory footprint](../README.md#-memory-footprint) section has the figures.

## The web

JavaScript has no 64-bit integers, so every algorithm built on 64-bit
words (SHA-512, BLAKE2b, Keccak and SHA-3, Argon2, xxHash-64, XXH3 and
others) has a second implementation on 32-bit halves. dart2js and dart2wasm
both run it. The output is the same on every platform; the tests compare the two
implementations on every change. The speeds are not: the VM ranking above
may not hold in a browser, so measure there if speed matters on the web.

Where a 64-bit value comes back as an `int`, such as `xxh64code` and
`xxh3code`, the web can lose bits above 2^53. Use the hex or the bytes
there.

## Measure your own case

Measure with your inputs, on your target, in a release build: a JIT run
or a debug build does not show the speed of the app your users run.
The [microbench](https://pub.dev/packages/microbench) package, which makes
hashlib's own tables, runs a function on native code or in node and reports
its rate with an error margin. [Benchmarking](benchmarking.md) shows how
hashlib uses it.

[All guides](README.md) · Next: [Building on hashlib](building-on-hashlib.md)
