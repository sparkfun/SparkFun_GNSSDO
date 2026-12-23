#!/bin/bash

# Check if the serial port is provided, with an optional firmware file
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: ./ESP32_FLASHER.sh [FIRMWARE_FILE] <COM_PORT>"
    exit 1
fi

if [ "$#" -eq 1 ]; then
    PORT=$1
    MANIFEST=Latest-Firmware.json
    if [ ! -f "$MANIFEST" ]; then
        echo "Firmware manifest not found: $MANIFEST"
        exit 1
    fi

    VERSION=$(sed -n 's/.*"Version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$MANIFEST")
    if [[ ! "$VERSION" =~ ^[0-9]+(\.[0-9]+)*$ ]]; then
        echo "Could not read a valid firmware version from $MANIFEST."
        exit 1
    fi

    FIRMWARE="Firmware/Binaries/GNSSDO_Firmware_v${VERSION//./_}.bin"
    if [ ! -f "$FIRMWARE" ]; then
        echo "Firmware from manifest not found: $FIRMWARE"
        exit 1
    fi
else
    FIRMWARE=$1
    PORT=$2
    if [ ! -f "$FIRMWARE" ]; then
        echo "Firmware file not found: $FIRMWARE"
        exit 1
    fi
fi

echo "========================================"
echo "      ESP32 Batch Programming Mode      "
echo "========================================"
echo "Firmware : $FIRMWARE"
echo "Port     : $PORT"
echo "========================================"
echo ""


# Wait for the user to press any key
read -n 1 -s -r -p "Connect to the CONFIG ESP32 USB slot; then, press ANY KEY to start flashing..."
echo ""
echo "Flashing board..."

./esptool --chip esp32 --port "$PORT" --baud 460800 --before default-reset --after hard-reset write-flash -z --flash-mode dio --flash-freq 40m --flash-size 4MB 0x10000 "$FIRMWARE"

# Check if the esptool command was successful
if [ $? -eq 0 ]; then
    echo -e "\n✅ Flashing SUCCESSFUL."
else
    echo -e "\n❌ Flashing FAILED. Please check the connection."
fi

echo "Disconnect the board."
echo "----------------------------------------"
