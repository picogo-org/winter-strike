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
if not exist assets\messages.bin goto sizemissing
for %%F in (assets\messages.bin) do echo messages.bin size: %%~zF bytes want 416
for %%F in (assets\messages.bin) do if not %%~zF EQU 416 goto fail
picogo midi2score --format apple2e-mockingboard --tracks 1,5,2,3,4 --bars 32 -o assets/winter.ay assets/winter.mid
if errorlevel 1 goto fail
if not exist assets\winter.ay goto sizemissingay
if exist winter-strike.po del /q winter-strike.po
picogo packer apple2 -o winter-strike.po main.go
set "status=%ERRORLEVEL%"
popd
exit /b %status%

:sizemissingay
echo error: assets\winter.ay missing 1>&2
goto faildone
:sizemissing
echo error: assets\messages.bin missing 1>&2
goto faildone
:fail
echo error: build failed 1>&2
:faildone
popd
exit /b 1
