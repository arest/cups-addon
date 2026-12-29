# Changelog

## [1.5.0] — 2026-12-29

- Add wireless Bluetooth RFCOMM printing support for the iDPRT MT610:
  - Enable `host_dbus: true` in `cups/config.yaml` and install `bluez` and
    `python3` in `cups/Dockerfile`.
  - Add custom CUPS backend `/usr/lib/cups/backend/mt610bt` supporting
    `mt610bt://<MAC_ADDRESS>` URIs with automatic SPP/RFCOMM channel lookup
    and `CUPS_BACKEND_RETRY_CURRENT` (exit code `7`) so jobs stay queued and
    automatically retry when the printer is powered off.
  - Add optional `bluetooth_mac` add-on option (default `""`)
    and non-blocking startup trust helper `01-bluetooth.sh`.
  - Set `JobRetryLimit 0` and `JobRetryInterval 15` in the managed
    `cupsd.conf` block so queued jobs wait indefinitely for the printer.
  - Isolate Avahi/CUPS D-Bus on `/run/cups-dbus/system_bus_socket` when
    `host_dbus: true` mounts the host D-Bus at `/run/dbus/system_bus_socket`.
- Document Bluetooth queue setup in `cups/DOCS.md`.

## [1.4.1] — 2026-12-29

- Fix CUPS startup failure on Debian (`Unknown directive JobSheets`): remove
  `JobSheets none,none` from the generated `cupsd.conf` template in
  `cups/rootfs/etc/cont-init.d/cups.sh`.
- Automatically strip any existing `JobSheets` lines from persisted
  `/config/cupsd.conf` on startup.

## [1.4.0] — 2026-12-29

- Switch base image from Alpine to Debian Bookworm
  (`ghcr.io/home-assistant/{arch}-base-debian:bookworm`) via `cups/build.yaml`
  and `cups/Dockerfile`, replacing `apk` packages with Debian `apt-get`
  equivalents and removing Alpine-only custom filter builds (`rastertokpsl`,
  `dymo-cups-drivers`, `brlaser`, `cups-bjnp`).
- Add `amd64` multiarch support and `qemu-user-static` on `arm64`/`aarch64`
  with an explicit `/usr/lib/cups/filter/raster-mt610` wrapper invoking
  `/usr/bin/qemu-x86_64-static` so the x86_64 iDPRT MT610 filter runs without
  host `binfmt_misc`.
- Bundle `iDPRT_MT610.ppd` in `/usr/share/cups/model/iDPRT_MT610.ppd`.
- Update `cups/rootfs/etc/cont-init.d/cups.sh` for Debian user management
  (`groupadd`/`useradd`/`usermod`), `/run/cups` creation, and stale D-Bus/Avahi
  PID cleanup.
- Rename add-on `slug` to `cups_mt610`, `name` to `CUPS Print Server (MT610)`,
  and update repository metadata (`repository.json`, `url`) to avoid conflicting
  with the upstream add-on.
- Add `cups/DOCS.md` with quick setup instructions for the iDPRT MT610.

## [1.3.7] — 2026-11-07

- Add Canon BJNP network printing support using cups-bjnp 2.0.3.
- Verify the BJNP source archive using SHA-256.
- Add smoke-test checks for the BJNP backend and its runtime dependencies.

## [1.3.6] — 2026-11-06

- Stop using `/share` for runtime data. CUPS configuration now lives in the
  Supervisor-managed app config folder (`/config`), while cache, logs and state
  stay inside the container. cupsd's error log is written to stderr, so it is
  shown in the app log. Existing `/share/cups/config` data is migrated when the
  old directory is still available during an upgrade.

## [1.3.5] — 2026-10-24

- Add the open-source brlaser driver (Owl-Maintain/brlaser v6.2.8) for Brother
  host-based (GDI) laser printers such as the HL-2130, HL-2140, HL-1110 and
  DCP-7030/7055. These printers understand neither PCL nor PostScript, so the
  bundled Gutenprint drivers left them silent. The models now appear in the
  add-printer list as "Brother <model>, using Owl-Maintain/brlaser v6.2.8".

## [1.3.4] — 2026-10-21

- Preserve manual `cupsd.conf` edits (for example `ServerAlias *` made from the
  CUPS web UI) across app restarts and updates. The add-on now rewrites only
  its marked managed block and leaves user-added directives outside it intact.

## [1.3.3] — 2026-10-21

- Fix `admin_username`/`admin_password` being ignored: create the configured
  CUPS system user in the `lpadmin` group and require Basic authentication for
  the Administration web UI and printer-management IPP operations. Job
  submission and cancellation remain available to anonymous LAN clients; leave
  `admin_password` empty to disable admin authentication.

## [1.3.2] — 2026-09-09

- Fix web UI "Cancel Job" returning Unauthorized: put Cancel-Job in a real
  Policy with AuthType None (top-level Limit is ignored; no admin user exists)
- Advertise shared printers via AirPrint/Bonjour: run Avahi (reflector mode)
  and enable CUPS DNS-SD browsing so Apple devices can discover the queues
- Allow IPv6 LAN clients (@LOCAL, fe80::/10, fd00::/8). Port 631 listens on
  v6 and macOS prefers AAAA for *.local, which otherwise 403s the web UI

## [1.3.1] — 2026-09-09

- Fix missing Canon/HP/Brother CUPS PPDs: Alpine splits Gutenprint, so install
  `gutenprint-cups` (filters + PPDs) in addition to `gutenprint`

## [1.2.1] — 2026-05-17

- Fix: remove hardcoded aarch64 default from BUILD_FROM ARG

## [1.2.0] — 2026-05-15

- Fix printer list not persisting across container restarts: replace file-level
  CUPS config symlinks with a directory-level symlink (/etc/cups → /share/cups/config)
  to prevent CUPS atomic file writes from breaking the symlink and writing to
  ephemeral storage

## [1.1.1] — 2026-05-15

- Fix build failure on Alpine 3.23 (HA OS 2026.5): remove unavailable packages hplip, foomatic-db, foomatic-db-ppds

## [1.1.0] — 2026-05-15

- Upgrade to CUPS 3.0
- Fix CUPS printer config persistence to HA shared directory (/share/cups)
- Fix build_from config with default BUILD_FROM arg for reliable Docker builds

## [1.0.0] — 2026-03-30

- Add Canon MF4412 (UFR II) printer driver support
- Install printer drivers (HP, Gutenprint, Foomatic) in container setup

## [0.9.0] — 2026-01-25

- Persist PPD documents across restarts

## [0.8.0] — 2025-05-08

- Move everything into a subfolder and add repository YAML
- Update docs for manual installation

## [0.7.0] — 2025-03-18

- Add Epson printer drivers
- Persist configuration and printer lists

## [0.6.0] — 2025-03-15

- Remove basic authentication
- Initial CUPS add-on release
