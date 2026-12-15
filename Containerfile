# Containerfile
# author: melon

FROM debian:trixie-slim

# Prerequisites
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    curl ca-certificates \
    git build-essential pkg-config genromfs \
    libncurses5-dev libncursesw5-dev \
    u-boot-tools util-linux xxd \
    python3 python3-venv \
    openocd \
    ccache bear clangd clang-format \
    kconfig-frontends-nox && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv && \
    /opt/venv/bin/pip install --no-cache-dir esptool kconfiglib
ENV PATH="/opt/venv/bin:$PATH"

# RISC-V toolchain
RUN mkdir -p /tools/riscv-none-elf-gcc && \
    curl -fL "https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v13.2.0-2/xpack-riscv-none-elf-gcc-13.2.0-2-linux-x64.tar.gz" \
    | tar -C /tools/riscv-none-elf-gcc --strip-components 1 -xz

ENV PATH="/tools/riscv-none-elf-gcc/bin:$PATH"

# ESP32 NuttX blobs
RUN mkdir -p /tools/blobs/esp-bins && cd /tools/blobs/esp-bins \
    && curl -s -L "https://github.com/espressif/esp-nuttx-bootloader/releases/download/latest/bootloader-esp32c3.bin" -o bootloader-esp32c3.bin \
    && curl -s -L "https://github.com/espressif/esp-nuttx-bootloader/releases/download/latest/partition-table-esp32c3.bin" -o partition-table-esp32c3.bin

# ccache
RUN mkdir -p /ccache /tools/ccache/bin && \
    chmod 777 /ccache && \
    ln -sf $(which ccache) /tools/ccache/bin/riscv-none-elf-gcc && \
    ln -sf $(which ccache) /tools/ccache/bin/riscv-none-elf-g++

ENV PATH="/tools/ccache/bin:$PATH" \
    CCACHE_DIR="/ccache"

WORKDIR /workspace

CMD ["/bin/bash"]
