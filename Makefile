ASM=nasm

SRC_DIR=src
BL_DIR=$(SRC_DIR)/bootloader
KER_DIR=$(SRC_DIR)/kernel
BUILD_DIR=build

TARGET=$(BUILD_DIR)/boot.img

BOOT_TARGET=$(BUILD_DIR)/boot.bin

KERNEL_TARGET=$(BUILD_DIR)/kernel.bin
KERNEL_OBJS = build/kernel.o build/print_time.o build/bios_stdio.o

all: $(TARGET)
	qemu-system-x86_64 -drive format=raw,file=build/boot.img -vga virtio


$(TARGET): $(BOOT_TARGET) $(KERNEL_TARGET)
	cat $(BOOT_TARGET) $(KERNEL_TARGET) > $(TARGET)
	truncate -s 1440k $(TARGET)

$(BOOT_TARGET): $(BL_DIR)/boot.asm $(BUILD_DIR)
	$(ASM) $(BL_DIR)/boot.asm -f bin -o $(BOOT_TARGET)

$(KERNEL_TARGET): $(KERNEL_OBJS) $(BUILD_DIR)
	ld -m elf_i386 -T linker.ld -o $@ $(KERNEL_OBJS)

$(BUILD_DIR)/%.o: $(SRC_DIR)/*/%.asm
	nasm -f elf32 $< -o $@



$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

clean:
	rm -rf build