# syntax=docker/dockerfile:1
# SPDX-License-Identifier: MIT
FROM docker.io/devkitpro/devkita64:latest

# Use the devkitA64 the pinned base image ships. A `-Sy` of one package was a
# partial upgrade that drifted between builds, and its failures were ignored.
RUN /opt/devkitpro/devkitA64/bin/aarch64-none-elf-gcc --version | head -n 1

RUN apt-get update && \
    apt-get install -y --no-install-recommends glslang-tools curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

COPY install.sh /tmp/install.sh
RUN sh /tmp/install.sh && rm /tmp/install.sh

# kaiHEN's homebrew API (libkaihen.a, kaihen-jit.o, libkaihen_plugin.a and the
# headers) from our libokaihen, installed over the [ounce] libkaihen package
# into the same portlib paths. ADD of a git ref is re-checked on every build,
# so a new libokaihen commit is never served from the layer cache.
ADD https://github.com/Doofenshmirtz-Homebrew-Incorporated/libokaihen.git#main /tmp/libokaihen
RUN make -C /tmp/libokaihen install && rm -rf /tmp/libokaihen && \
    test -f /opt/devkitpro/portlibs/switch2/lib/kaihen-jit.o && \
    test -f /opt/devkitpro/portlibs/switch2/lib/libkaihen_plugin.a

# brewstore links minizip, zlib and liblzma from devkitPro's Switch portlibs.
# The base image's switch-portlibs group has them; install them only if it
# stops doing so, and fail the image rather than ship it without them.
RUN lib=/opt/devkitpro/portlibs/switch/lib && \
    if [ ! -f "$lib/libminizip.a" ] || [ ! -f "$lib/libz.a" ] || [ ! -f "$lib/liblzma.a" ]; then \
        dkp-pacman -Sy --needed --noconfirm switch-zlib switch-liblzma; \
    fi && \
    test -f "$lib/libminizip.a" && test -f "$lib/libz.a" && test -f "$lib/liblzma.a"
