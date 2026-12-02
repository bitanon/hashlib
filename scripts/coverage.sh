#!/bin/sh
# Runs the test suite on the VM with coverage and writes into coverage/:
# lcov.info, cobertura.xml, and junit.xml. Run scripts/globals.sh once first.
# Then check lib/ is at 100% with: dart run tool/check_coverage.dart
set -ex
rm -rf coverage
mkdir -p coverage

# `test_with_coverage` writes coverage/lcov.info itself. It rejects `-p` in the
# forwarded test arguments, so the `coverage` preset (dart_test.yaml) keeps
# node out of the run. Keep the test status so junit.xml is still written when
# a test fails. `--concurrency=1` collects serially: parallel suites caused
# intermittent VM service connection failures.
status=0
dart pub global run coverage:test_with_coverage --platform vm -- \
  -P coverage --concurrency=1 \
  --file-reporter "json:./coverage/tests.json" || status=$?

# Run through `dart pub global run`: a bare `tojunit` is only a .bat shim on
# Windows, which Git Bash cannot execute.
dart pub global run junitreport:tojunit \
  --input "./coverage/tests.json" --output "./coverage/junit.xml"
if [ "$status" -ne 0 ]; then
  exit "$status"
fi

dart pub global run cobertura convert
dart pub global run cobertura show
