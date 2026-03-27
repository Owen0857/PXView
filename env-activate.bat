@echo off
setlocal enabledelayedexpansion
:: PXView build environment activator
:: Usage: env-activate.bat           -> opens interactive MinGW64 shell
::        env-activate.bat cmake ... -> runs a single command and exits

set MSYS2_ROOT=D:\workspace\build-env\msys2
set MSYS2_BIN=%MSYS2_ROOT%\usr\bin

set PXVIEW_WIN_ROOT=%~dp0

if "%~1"=="" (
    :: Interactive shell
    echo [PXView] Activating MinGW64 build environment...
    "%MSYS2_ROOT%\msys2_shell.cmd" -mingw64 -no-start -here
) else (
    :: Convert Windows path to POSIX inline (D:\foo\ -> /D/foo/)
    set POSIX_ROOT=!PXVIEW_WIN_ROOT:\=/!
    set POSIX_ROOT=!POSIX_ROOT::=!
    set POSIX_ROOT=/!POSIX_ROOT!
    set MSYSTEM=MINGW64
    set PXVIEW_CMD=%*
    "!MSYS2_BIN!\bash.exe" --login -c "cd '!POSIX_ROOT!' && !PXVIEW_CMD!"
)
