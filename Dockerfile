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

# brewstore links minizip, zlib and liblzma from devkitPro's Switch portlibs.
# The base image's switch-portlibs group has them; install them only if it
# stops doing so, and fail the image rather than ship it without them.
RUN lib=/opt/devkitpro/portlibs/switch/lib && \
    if [ ! -f "$lib/libminizip.a" ] || [ ! -f "$lib/libz.a" ] || [ ! -f "$lib/liblzma.a" ]; then \
        dkp-pacman -Sy --needed --noconfirm switch-zlib switch-liblzma; \
    fi && \
    test -f "$lib/libminizip.a" && test -f "$lib/libz.a" && test -f "$lib/liblzma.a"
