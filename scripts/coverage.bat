@echo off
rd /s /q "coverage" 2>nul
mkdir "coverage" || goto :error

call dart test -p vm -x node --concurrency=1 --coverage-path="./coverage/lcov.info" --file-reporter="json:./coverage/tests.json"
set status=%errorlevel%

call tojunit --input "./coverage/tests.json" --output "./coverage/junit.xml"
if not "%status%"=="0" exit /b %status%

call dart pub global run cobertura convert || goto :error
call dart pub global run cobertura show

goto :EOF

:error
echo Failed with error #%errorlevel%.
exit /b %errorlevel%
