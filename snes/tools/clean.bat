@echo off
setlocal
pushd "%~dp0.." || exit /b 1

set "status=0"
for %%F in (
    winter-strike.sfc
    assets\route.bin
    assets\messages.bin
    assets\background.chr
    assets\objects.chr
    assets\palette.bin
    assets\winter-spc-data.bin
) do (
    if exist "%%F" del /q "%%F"
    if exist "%%F" set "status=1"
)
for /d %%D in (.picogo-build-*) do rmdir /s /q "%%D"
for /d %%D in (.picogo-build-*) do if exist "%%D" set "status=1"
popd
exit /b %status%
