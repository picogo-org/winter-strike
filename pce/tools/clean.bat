@echo off
setlocal
pushd "%~dp0.." || exit /b 1

set "status=0"
for %%F in (
    main.bin
    winter-strike.pce
    main.bin.publish.lock
    assets\route.bin
    assets\messages.bin
    assets\tile.chr
    assets\sprite.chr
    assets\glyph.chr
    assets\winter.psg
    assets\bowed-wave.bin
) do (
    if exist "%%F" del /q "%%F"
    if exist "%%F" set "status=1"
)
for /d %%D in (.picogo-build-*) do (
    rmdir /s /q "%%D"
    if exist "%%D" set "status=1"
)
popd
exit /b %status%
