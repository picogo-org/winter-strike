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
picogo yaml2chr -o assets/winter.chr assets/winter.yaml
if errorlevel 1 goto fail
picogo yaml2pal -o assets/palette.bin assets/palette.yaml
if errorlevel 1 goto fail
picogo midi2score --format nes-apu --tracks 1,5,2 --bars 32 -o assets/winter.apu assets/winter.mid
if errorlevel 1 goto fail
rem boot.asm uploads exactly 32 palette bytes (CPX #32).
for %%A in (assets\palette.bin) do if %%~zA NEQ 32 goto palettesize
goto palettesizeok
:palettesize
echo error: assets\palette.bin size mismatch, expected 32 hardcoded in boot.asm 1>&2
goto fail
:palettesizeok
rem message.asm reads 13 screens x 32 bytes = 416 (lines 0-7 in messages, 8-12 at +256).
for %%A in (assets\messages.bin) do if %%~zA NEQ 416 goto messagesize
goto messagesizeok
:messagesize
echo error: assets\messages.bin size mismatch, expected 416 (13 screens x 32) hardcoded in message.asm 1>&2
goto fail
:messagesizeok
if exist winter-strike.nes del winter-strike.nes
picogo packer nes --mirror horizontal --chr assets/winter.chr -o winter-strike.nes main.go
set "status=%ERRORLEVEL%"
popd
exit /b %status%

:fail
popd
exit /b 1
