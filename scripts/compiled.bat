@echo off
REM Runs the matching test file (if any), compiles the given Dart file to an
REM exe in build\, and runs it with the remaining arguments.
REM Usage: scripts\compiled.bat benchmark\<file>.dart [args...]
setlocal

set "file=%~1"
set "name=%~n1"
set "exe_name=build\%name%.exe"

if exist "test\%name%_test.dart" (
  call dart test -p vm "test\%name%_test.dart" || goto :error
)

if not exist "build" mkdir build || goto :error
call dart compile exe "%file%" -o "%exe_name%" || goto :error

shift
set "args="
:collect
if "%~1"=="" goto :run
set "args=%args% %1"
shift
goto :collect

:run
call "%exe_name%" %args% || goto :error

goto :EOF

:error
echo Failed with error #%errorlevel%.
exit /b %errorlevel%
