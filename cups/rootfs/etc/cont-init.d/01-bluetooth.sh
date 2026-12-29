#!/usr/bin/with-contenv bash

BT_MAC=$(jq -r '.bluetooth_mac // empty' /data/options.json 2>/dev/null || true)
if [ -z "$BT_MAC" ]; then
    exit 0
fi

# Validate Bluetooth MAC format (XX:XX:XX:XX:XX:XX)
if ! printf '%s' "$BT_MAC" | grep -Eq '^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$'; then
    echo "Warning: invalid bluetooth_mac '${BT_MAC}'; skipping Bluetooth trust check."
    exit 0
fi

if [ ! -S /run/dbus/system_bus_socket ]; then
    echo "Info: host D-Bus socket (/run/dbus/system_bus_socket) not available; skipping Bluetooth trust check."
    exit 0
fi

if ! command -v bluetoothctl >/dev/null 2>&1; then
    echo "Warning: bluetoothctl not found; skipping Bluetooth trust check."
    exit 0
fi

export DBUS_SYSTEM_BUS_ADDRESS="unix:path=/run/dbus/system_bus_socket"

# Fast local BlueZ cache check — deliberately avoids scanning so we do not
# interfere with Home Assistant's Bluetooth integration.
bt_info=$(timeout 5 bluetoothctl info "$BT_MAC" 2>/dev/null || true)
if [ -z "$bt_info" ] || printf '%s' "$bt_info" | grep -qi "not available"; then
    echo "Info: Bluetooth printer ${BT_MAC} is not yet known to BlueZ (or powered off); continuing startup."
    exit 0
fi

if printf '%s' "$bt_info" | grep -qi "Trusted:[[:space:]]*yes"; then
    echo "Bluetooth printer ${BT_MAC} is already trusted in BlueZ."
else
    echo "Attempting to trust Bluetooth printer ${BT_MAC} in BlueZ..."
    if timeout 5 bluetoothctl trust "$BT_MAC" >/dev/null 2>&1; then
        echo "Trusted Bluetooth printer ${BT_MAC}."
    else
        echo "Info: could not trust Bluetooth printer ${BT_MAC} right now; continuing startup."
    fi
fi

exit 0
