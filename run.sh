#!/bin/bash

# مسیر کرنل محلی و فایل initramfs
KERNEL="./vmlinuz"
INITRAMFS="initramfs.cpio.gz"

# بررسی وجود فایل کرنل
if [ ! -f "$KERNEL" ]; then
    echo "Error: $KERNEL not found! Please run 'sudo cp /boot/vmlinuz-7.0.0-38-generic ./vmlinuz && sudo chown \$USER:\$USER ./vmlinuz' first."
    exit 1
fi

# بررسی وجود فایل initramfs
if [ ! -f "$INITRAMFS" ]; then
    echo "Error: $INITRAMFS not found! Please run ./build.sh first."
    exit 1
fi

echo "Launching custom OS with QEMU..."

# اجرای سیستم‌عامل در QEMU
qemu-system-x86_64 \
  -kernel "$KERNEL" \
  -initrd "$INITRAMFS" \
  -append "console=ttyS0 quiet" \
  -nographic