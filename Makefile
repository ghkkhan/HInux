ASM=nasm

SRC_DIR=src
BL_DIR=$(SRC_DIR)/bootloader
KER_DIR=$(SRC_DIR)/kernel
BUILD_DIR=build

TARGET=$(BUILD_DIR)/boot.img

BOOT_TARGET=$(BUILD_DIR)/boot.bin
KERNEL_TARGET=$(BUILD_DIR)/kernel.bin

# $(BUILD_DIR)/main.img: $(BUILD_DIR)/main.bin
# 	cp $(BUILD_DIR)/main.bin $(BUILD_DIR)/main.img
# 	truncate -s 1440k $(BUILD_DIR)/main.img

# $(BUILD_DIR)/main.bin: $(SRC_DIR)/bl.asm
# 	$(ASM) $(SRC_DIR)/bl.asm -f bin -o $(BUILD_DIR)/main.bin

all: $(TARGET)
	qemu-system-x86_64 -drive format=raw,file=build/boot.img -vga virtio


$(TARGET): $(BOOT_TARGET) $(KERNEL_TARGET)
	cat $(BOOT_TARGET) $(KERNEL_TARGET) > $(TARGET)
	truncate -s 1440k $(TARGET)

$(KERNEL_TARGET): $(KER_DIR)/kernel.asm $(BUILD_DIR)
	$(ASM) $(KER_DIR)/kernel.asm -f bin -o $(KERNEL_TARGET)


$(BOOT_TARGET): $(BL_DIR)/boot.asm $(BUILD_DIR)
	$(ASM) $(BL_DIR)/boot.asm -f bin -o $(BOOT_TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

clean:
	rm -rf build