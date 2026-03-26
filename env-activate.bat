@echo off
:: PXView build environment activator
:: Usage: env-activate.bat           -> opens interactive MinGW64 shell
::        env-activate.bat cmake ... -> runs a single command and exits

set MSYS2_ROOT=D:\workspace\build-env\msys2
set MSYS2_BIN=%MSYS2_ROOT%\usr\bin

:: Store Windows project root; cygpath converts it to POSIX at runtime
set PXVIEW_WIN_ROOT=%~dp0

if "%~1"=="" (
    :: Interactive shell
    echo [PXView] Activating MinGW64 build environment...
    "%MSYS2_ROOT%\msys2_shell.cmd" -mingw64 -no-start -here
) else (
    :: Non-interactive: pass command via env var to avoid -c string injection
    set PXVIEW_CMD=%*
    "%MSYS2_BIN%\bash.exe" --login -c ^
        "cd \"$(cygpath -u '%PXVIEW_WIN_ROOT%')\" && $PXVIEW_CMD"
)
