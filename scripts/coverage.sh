#!/bin/sh
set -ex
rm -rf coverage || echo '' >/dev/null
mkdir -p coverage

status=0
dart test -p vm -x node --concurrency=1 \
  --coverage-path="./coverage/lcov.info" \
  --file-reporter="json:./coverage/tests.json" || status=$?

tojunit --input "./coverage/tests.json" --output "./coverage/junit.xml"
if [ "$status" -ne 0 ]; then
  exit "$status"
fi

dart pub global run cobertura convert
dart pub global run cobertura show
