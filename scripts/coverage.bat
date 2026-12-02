@echo off
REM Runs the test suite on the VM with coverage and writes into coverage\:
REM lcov.info, cobertura.xml, and junit.xml. Run scripts\globals.bat once first.
REM Then check lib\ is at 100% with: dart run tool/check_coverage.dart
rd /s /q "coverage" 2>nul
mkdir "coverage" || goto :error

REM test_with_coverage writes coverage\lcov.info itself. It rejects -p in the
REM forwarded test arguments, so the "coverage" preset (dart_test.yaml) keeps
REM node out of the run. Keep the test status so junit.xml is still written
REM when a test fails. --concurrency=1 collects serially: parallel suites
REM caused intermittent VM service connection failures.
call dart pub global run coverage:test_with_coverage --platform vm -- -P coverage --concurrency=1 --file-reporter "json:./coverage/tests.json"
set status=%errorlevel%

call dart pub global run junitreport:tojunit --input "./coverage/tests.json" --output "./coverage/junit.xml"
if not "%status%"=="0" exit /b %status%

call dart pub global run cobertura convert || goto :error
call dart pub global run cobertura show

goto :EOF

:error
echo Failed with error #%errorlevel%.
exit /b %errorlevel%
