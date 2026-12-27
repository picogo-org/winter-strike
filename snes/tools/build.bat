@echo off
setlocal
pushd "%~dp0.." || exit /b 1

where /q $PATH:picogo
if errorlevel 1 (
    echo error: picogo not found on PATH. Install picogo from https://picogo.org and add it to PATH. 1>&2
    popd
    exit /b 1
)
picogo tidy
if errorlevel 1 goto fail
if exist "winter-strike.sfc" del /q "winter-strike.sfc"
if exist "winter-strike.sfc" goto fail
picogo midi2score --format snes-spc --tracks 1,5,2,3,4 --bars 32 -o assets/winter-spc-data.bin assets/winter.mid
if errorlevel 1 goto fail

picogo yaml2level -o assets/route.bin assets/level.yaml
if errorlevel 1 goto fail
picogo packmsg -o assets/messages.bin assets/messages.yaml
if errorlevel 1 goto fail
picogo yaml2chr -o assets/background.chr assets/background.yaml
if errorlevel 1 goto fail
picogo yaml2chr -o assets/objects.chr assets/objects.yaml
if errorlevel 1 goto fail
picogo yaml2pal -o assets/palette.bin assets/palette.yaml
if errorlevel 1 goto fail
call :check_size assets\palette.bin 64 || goto fail
call :check_size assets\messages.bin 416 || goto fail
call :check_size assets\route.bin 2832 || goto fail
call :check_size assets\background.chr 3072 || goto fail
call :check_size assets\objects.chr 2048 || goto fail
picogo packer snes -t "WINTER STRIKE" -d 1 -o winter-strike.sfc main.go
set "status=%ERRORLEVEL%"
popd
exit /b %status%

:check_size
for %%A in ("%~1") do set "sz=%%~zA"
if not "%sz%"=="%~2" (
    echo error: %~1 is %sz% bytes, expected %~2 ^(asset size contract with asm/go^) 1>&2
    exit /b 1
)
exit /b 0

:fail
popd
exit /b 1
