@echo off
setlocal

set "FIRMWARE="
set "FWVERSION="

if "%~1"=="" goto usage
if not "%~3"=="" goto usage
if "%~2"=="" (
    set "COMPORT=%~1"
    goto manifestFirmware
)

set "FIRMWARE=%~1"
set "COMPORT=%~2"
goto checkFirmware

:usage
echo Usage: ESP32_FLASHER.bat [FIRMWARE_FILE] ^<COM_PORT^>
exit /b 1

:manifestFirmware
for /f "delims=" %%A in ('powershell -NoProfile -Command "$version = (Get-Content -Raw Latest-Firmware.json | ConvertFrom-Json).Configurations[0].Version; if ($version -match '^[0-9]+(\.[0-9]+)*$') { $version }"') do set "FWVERSION=%%A"
if not defined FWVERSION (
    echo Could not read a valid firmware version from Latest-Firmware.json.
    exit /b 1
)
set "FWVERSION=%FWVERSION:.=_%"
set "FIRMWARE=Firmware\Binaries\GNSSDO_Firmware_v%FWVERSION%.bin"

:checkFirmware
if not exist "%FIRMWARE%" (
    echo Firmware file not found: %FIRMWARE%
    exit /b 1
)

set "ESPTOOL=esptool.exe"
call "%ESPTOOL%" --chip esp32 -p "%COMPORT%" -b 460800 --before=default-reset --after=hard-reset write-flash --flash-mode dio --flash-freq 40m --flash-size 4MB 0x10000 "%FIRMWARE%"
