#!/bin/sh
set -ex

dart test -p vm
mkdir -p build
dart compile exe ./benchmark/benchmark.dart -o ./build/benchmark
chmod +x ./build/benchmark
./build/benchmark --full --format=html --out=BENCHMARK.md --save=build/benchmark.jsonl

dart run tool/sync_benchmark_readme.dart
