# SPDX-License-Identifier: MIT
FROM docker.io/devkitpro/devkita64:20260219

# Keep the bundled devkitA64 when devkitPro's package servers reject the runner.
RUN (dkp-pacman -Sy --noconfirm devkitA64 || true) && \
    /opt/devkitpro/devkitA64/bin/aarch64-none-elf-gcc --version | head -n 1

RUN apt-get update && \
    apt-get install -y --no-install-recommends glslang-tools curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY install.sh /tmp/install.sh
RUN sh /tmp/install.sh && rm /tmp/install.sh
