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
picogo yaml2level -o assets/route.bin assets/level.yaml
if errorlevel 1 goto fail
picogo packmsg -o assets/messages.bin assets/messages.yaml
if errorlevel 1 goto fail
picogo yaml2chr -o assets/tile.chr assets/chr/ground.yaml
if errorlevel 1 goto fail
picogo yaml2chr -o assets/sprite.chr assets/chr/sprites.yaml
if errorlevel 1 goto fail
picogo yaml2chr -o assets/glyph.chr assets/chr/font.yaml
if errorlevel 1 goto fail
picogo midi2score --format pce-psg --tracks 1,5,2,3,4 --bars 32 -o assets/winter.psg assets/winter.mid
if errorlevel 1 goto fail
call :assert_size assets\route.bin 2832
if errorlevel 1 goto fail
call :assert_size assets\messages.bin 416
if errorlevel 1 goto fail
call :assert_size assets\tile.chr 512
if errorlevel 1 goto fail
call :assert_size assets\sprite.chr 1536
if errorlevel 1 goto fail
call :assert_size assets\glyph.chr 512
if errorlevel 1 goto fail
call :assert_size assets\winter.psg 10195
if errorlevel 1 goto fail
if exist "winter-strike.pce" del /q "winter-strike.pce"
picogo packer pce -o winter-strike.pce main.go
set "status=%ERRORLEVEL%"
popd
exit /b %status%

:fail
popd
exit /b 1

:assert_size
set "actual="
for %%A in ("%~1") do set "actual=%%~zA"
if not "%actual%"=="%~2" (
    echo error: %~1 is %actual% bytes, expected %~2 1>&2
    exit /b 1
)
exit /b 0
