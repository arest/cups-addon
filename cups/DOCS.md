# CUPS Print Server (MT610)

This Home Assistant add-on runs CUPS with AirPrint/Avahi support on Debian Bookworm and includes the pre-installed **iDPRT MT610** USB thermal printer driver and PPD (`iDPRT_MT610.ppd`).

On `aarch64` (Raspberry Pi 4 / Home Assistant OS), the vendor's `x86_64` `raster-mt610` filter runs via `qemu-user-static` with an explicit wrapper—no host `binfmt_misc` configuration is required.

## Setup

1. Connect your **iDPRT MT610** printer via USB and start the add-on.
2. Open the CUPS web interface at `http://homeassistant.local:631` (or `http://<your-ha-ip>:631`).
3. Go to **Administration** → **Add Printer** and sign in with the `admin_username` and `admin_password` configured in the add-on options (defaults: `admin` / `admin`).
4. Select the detected iDPRT MT610 USB printer, enable **Share This Printer**, and choose the pre-installed **iDPRT MT610** PPD/driver.
5. Complete the wizard. The shared printer will be advertised on your local network via AirPrint/Bonjour.

## Persistence

CUPS configuration and PPDs are stored in `/config` (mapped to the add-on's persistent `app_config` folder) and survive restarts and updates.
