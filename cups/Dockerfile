ARG BUILD_FROM=ghcr.io/home-assistant/amd64-base-debian:bookworm
FROM ${BUILD_FROM}

# Add env
ENV LANG=C.UTF-8
# Set CUPS' persistent configuration directory to the Supervisor-managed
# app config folder. Cache, logs, state and the spool stay in the container.
ENV CUPS_SERVERROOT=/config

# Install Debian base packages for CUPS, AirPrint/Avahi, D-Bus, and USB support
RUN \
    export DEBIAN_FRONTEND=noninteractive && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        cups \
        cups-filters \
        cups-bsd \
        ghostscript \
        avahi-daemon \
        bluez \
        dbus \
        libnss-mdns \
        python3 \
        usbutils \
        libcups2 \
        libcupsimage2 \
        zlib1g \
        jq \
        curl \
        procps \
        ca-certificates && \
    sed -E \
        -e 's|(/var)?/run/dbus/system_bus_socket|/run/cups-dbus/system_bus_socket|g' \
        -e 's|(/var)?/run/dbus/pid|/run/cups-dbus/pid|g' \
        /usr/share/dbus-1/system.conf > /etc/dbus-1/cups-system.conf && \
    grep -q '/run/cups-dbus/system_bus_socket' /etc/dbus-1/cups-system.conf && \
    rm -rf /var/lib/apt/lists/*

# Enable amd64 multiarch and QEMU user-mode emulation on arm64 (aarch64)
# so the vendor's x86_64 raster-mt610 filter runs without host binfmt_misc.
# Verified DT_NEEDED libraries for raster-mt610:
#   libcupsimage.so.2 -> libcupsimage2:amd64
#   libcups.so.2      -> libcups2:amd64
#   libz.so.1         -> zlib1g:amd64
#   libm.so.6         -> libc6:amd64
#   libc.so.6         -> libc6:amd64
RUN \
    if [ "$(dpkg --print-architecture)" = "arm64" ]; then \
        export DEBIAN_FRONTEND=noninteractive && \
        dpkg --add-architecture amd64 && \
        apt-get update && \
        apt-get install -y --no-install-recommends \
            qemu-user-static \
            libc6:amd64 \
            libcups2:amd64 \
            libcupsimage2:amd64 \
            zlib1g:amd64 && \
        test -x /usr/bin/qemu-x86_64-static && \
        rm -rf /var/lib/apt/lists/*; \
    fi

# Install iDPRT MT610 x86_64 CUPS filter binary and architecture-aware wrapper
COPY mt610-driver/raster-mt610 /usr/lib/cups/filter/raster-mt610.x64
RUN \
    chown root:root /usr/lib/cups/filter/raster-mt610.x64 && \
    chmod 755 /usr/lib/cups/filter/raster-mt610.x64 && \
    if [ "$(dpkg --print-architecture)" = "arm64" ]; then \
        printf '#!/bin/sh\nexec /usr/bin/qemu-x86_64-static /usr/lib/cups/filter/raster-mt610.x64 "$@"\n' \
            > /usr/lib/cups/filter/raster-mt610; \
    else \
        printf '#!/bin/sh\nexec /usr/lib/cups/filter/raster-mt610.x64 "$@"\n' \
            > /usr/lib/cups/filter/raster-mt610; \
    fi && \
    chown root:root /usr/lib/cups/filter/raster-mt610 && \
    chmod 755 /usr/lib/cups/filter/raster-mt610

# Install iDPRT MT610 PPD
COPY mt610-driver/iDPRT_MT610.ppd /usr/share/cups/model/iDPRT_MT610.ppd
RUN \
    chown root:root /usr/share/cups/model/iDPRT_MT610.ppd && \
    chmod 644 /usr/share/cups/model/iDPRT_MT610.ppd

# Copy rootfs overlay and ensure clean Unix line endings/permissions
COPY rootfs /
RUN \
    sed -i 's/\r$//' \
        /etc/cont-init.d/01-bluetooth.sh \
        /etc/cont-init.d/cups.sh \
        /etc/avahi/avahi-daemon.conf \
        /usr/lib/cups/backend/mt610bt && \
    chmod 755 /etc/cont-init.d/01-bluetooth.sh /etc/cont-init.d/cups.sh && \
    chown root:root /usr/lib/cups/backend/mt610bt && \
    chmod 700 /usr/lib/cups/backend/mt610bt

# Expose CUPS web interface port
EXPOSE 631

HEALTHCHECK \
    CMD lpstat -r || exit 1
