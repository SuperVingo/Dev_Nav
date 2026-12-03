
# ==================================================
# DevNav OS - Toolchain Verification Build System
# Milestone: OS-M01
# ==================================================

.DEFAULT_GOAL := all

# Toolchain
CROSS_COMPILE := arm-none-eabi-

CC      := $(CROSS_COMPILE)gcc
LD      := $(CROSS_COMPILE)ld
OBJCOPY := $(CROSS_COMPILE)objcopy
OBJDUMP := $(CROSS_COMPILE)objdump
READELF := $(CROSS_COMPILE)readelf

QEMU := qemu-system-arm
GDB  := gdb-multiarch

# Directories
SRC_DIR   := tests/toolchain
BUILD_DIR := build/toolchain

# Architecture configuration
ARCH_FLAGS := -march=armv7-a \
              -mtune=cortex-a9 \
              -marm \
              -mfloat-abi=soft

# Compiler configuration
CFLAGS := $(ARCH_FLAGS) \
          -ffreestanding \
          -fno-builtin \
          -fno-stack-protector \
          -O2 \
          -g \
          -Wall \
          -Wextra

ASFLAGS := $(ARCH_FLAGS) -g

# Linker configuration
LINKER_SCRIPT := $(SRC_DIR)/linker.ld

LDFLAGS := -T $(LINKER_SCRIPT) \
           -Map=$(BUILD_DIR)/test.map

# Build targets
ELF := $(BUILD_DIR)/test.elf
BIN := $(BUILD_DIR)/test.bin

OBJECTS := $(BUILD_DIR)/start.o \
           $(BUILD_DIR)/test.o

# QEMU configuration
QEMU_FLAGS := -machine vexpress-a9 \
              -cpu cortex-a9 \
              -accel tcg \
              -smp 1 \
              -m 128M \
              -display none \
              -serial null \
              -nic none \
              -monitor stdio

GDB_HOST := 127.0.0.1
GDB_PORT := 1234

# Phony targets
.PHONY: all run debug gdb clean disasm inspect

# Default build
all: $(ELF) $(BIN)

# Build directory
$(BUILD_DIR):
	mkdir -p $@

# Compile C source
$(BUILD_DIR)/test.o: $(SRC_DIR)/test.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile Assembly source
$(BUILD_DIR)/start.o: $(SRC_DIR)/start.S | $(BUILD_DIR)
	$(CC) $(ASFLAGS) -c $< -o $@

# Link ELF
$(ELF): $(OBJECTS) $(LINKER_SCRIPT)
	$(LD) $(LDFLAGS) -o $@ $(OBJECTS)

# Generate raw binary
$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@

# Run QEMU
run: $(ELF)
	$(QEMU) $(QEMU_FLAGS) \
		-device loader,file=$(ELF),cpu-num=0

# Run QEMU with GDB server
debug: $(ELF)
	$(QEMU) $(QEMU_FLAGS) \
		-device loader,file=$(ELF),cpu-num=0 \
		-gdb tcp:$(GDB_HOST):$(GDB_PORT) \
		-S

# Connect GDB
gdb: $(ELF)
	$(GDB) $(ELF) \
		-ex "target remote $(GDB_HOST):$(GDB_PORT)"

# Disassemble ELF
disasm: $(ELF)
	$(OBJDUMP) -d $(ELF)

# Inspect ELF
inspect: $(ELF)
	$(READELF) -h -l -S -A $(ELF)

# Remove generated files
clean:
	rm -rf $(BUILD_DIR)
