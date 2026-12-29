# CUPS Print Server (MT610)

This Home Assistant add-on runs CUPS with AirPrint/Avahi support on Debian Bookworm and includes the pre-installed **iDPRT MT610** USB thermal printer driver and PPD (`iDPRT_MT610.ppd`), plus a custom **Bluetooth RFCOMM backend** (`mt610bt`).

On `aarch64` (Raspberry Pi 4 / Home Assistant OS), the vendor's `x86_64` `raster-mt610` filter runs via `qemu-user-static` with an explicit wrapper—no host `binfmt_misc` configuration is required.

## Configuration Options

- `admin_username` / `admin_password`: Credentials for the CUPS admin web UI (defaults: `admin` / `admin`).
- `bluetooth_mac`: Bluetooth MAC address of your iDPRT MT610 (default: `""`, e.g. `AA:BB:CC:DD:EE:FF`). On startup, the add-on checks BlueZ and marks this device trusted if it is already known, without blocking CUPS startup or scanning.
- `printer_driver_deb`: Optional `.deb` driver filename in `/config` for other printers.

## Setup (USB)

1. Connect your **iDPRT MT610** printer via USB and start the add-on.
2. Open the CUPS web interface at `http://homeassistant.local:631` (or `http://<your-ha-ip>:631`).
3. Go to **Administration** → **Add Printer** and sign in with your configured admin credentials.
4. Select the detected iDPRT MT610 USB printer, enable **Share This Printer**, and choose the pre-installed **iDPRT MT610** PPD/driver.
5. Complete the wizard. The shared printer will be advertised on your local network via AirPrint/Bonjour.

## Setup (Bluetooth — `mt610bt://AA:BB:CC:DD:EE:FF`)

1. If you have not already paired the printer with the Raspberry Pi 4's BlueZ stack, pair and trust it once from the host SSH/Terminal add-on:
   ```sh
   bluetoothctl
   power on
   scan on
   # Wait until AA:BB:CC:DD:EE:FF appears
   pair AA:BB:CC:DD:EE:FF
   trust AA:BB:CC:DD:EE:FF
   quit
   ```
   (The add-on uses `host_dbus: true` and does **not** run Bluetooth scans, so it will not interfere with Home Assistant's Bluetooth integration.)
2. Open `http://homeassistant.local:631` → **Administration** → **Add Printer** and sign in.
3. Under **Local Printers**, select **iDPRT MT610 Bluetooth (`AA:BB:CC:DD:EE:FF`)** — its connection URI will be `mt610bt://AA:BB:CC:DD:EE:FF`. (You can also add an optional `?channel=N` suffix if your device uses a non-standard RFCOMM channel; otherwise SDP lookup is attempted with a fallback to channel `1`.)
4. Give the queue a name (e.g. `MT610_BT`), enable **Share This Printer**, and select the pre-installed **iDPRT MT610** PPD/driver.
5. Complete the wizard.

### Automatic Waiting When Powered Off

If you print while the MT610 is powered off or out of range, the `mt610bt` backend logs `STATE: +connecting-to-device` and exits with `CUPS_BACKEND_RETRY_CURRENT` (`7`). Because the managed `cupsd.conf` sets `JobRetryLimit 0` and `JobRetryInterval 15`, CUPS keeps the job at the front of the queue and retries every 15 seconds until the printer turns on and receives the print data.

## Persistence

CUPS configuration and PPDs are stored in `/config` (mapped to the add-on's persistent `app_config` folder) and survive restarts and updates.
