#!/bin/bash
set -e

# مسیرهای کاری
ROOTDIR=$(pwd)
SYSROOT="$ROOTDIR/rootfs"
BUSYBOX_VER="1.36.1"

echo "========================================="
echo "   Building Custom Linux Environment     "
echo "========================================="

# ۱. پاک‌سازی بیلد قبلی
echo "[1/5] Cleaning old builds..."
rm -rf "$SYSROOT" initramfs.cpio.gz busybox-"$BUSYBOX_VER"

# ساخت ساختار پوشه‌های اصلی لینوکس
mkdir -p "$SYSROOT"/{bin,sbin,etc,proc,sys,dev,usr/bin,usr/sbin}

# ۲. دانلود و ساخت BusyBox (دستورات استاندارد لینوکس)
if [ ! -f "busybox-$BUSYBOX_VER.tar.bz2" ]; then
    echo "[2/5] Downloading BusyBox..."
    wget -q "https://busybox.net/downloads/busybox-$BUSYBOX_VER.tar.bz2"
fi

echo "[2/5] Extracting and building BusyBox..."
tar -m -xf "busybox-$BUSYBOX_VER.tar.bz2"
cd "busybox-$BUSYBOX_VER"

# تنظیم کانفیگ پیش‌فرض و ایستا (Static Build)
make defconfig > /dev/null
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config

# کامپایل و نصب BusyBox در محیط rootfs
make -j$(nproc) > /dev/null
make CONFIG_PREFIX="$SYSROOT" install > /dev/null
cd "$ROOTDIR"

# ۳. تنظیم فایل init (نقطه شروع بوت لینوکس)
echo "[3/5] Creating init system..."
cat << 'EOF' > "$SYSROOT/init"
#!/bin/sh

# مونت کردن فایل‌سیستم‌های حیاتی
mount -t proc none /proc
mount -t sysfs none /sys
mount -t devtmpfs none /dev

clear
echo "========================================="
echo "   Welcome to My Custom Linux OS!        "
echo "========================================="
echo ""

# اجرای یک شل تعاملی با تمام دستورات BusyBox
exec /bin/sh
EOF

# دادن دسترسی اجراپذیر به اسکریپت init
chmod +x "$SYSROOT/init"

# ۴. ساخت فایل رم‌دیسک (initramfs)
echo "[4/5] Archiving initramfs..."
cd "$SYSROOT"
find . -print0 | cpio --null -ov --format=newc 2>/dev/null | gzip -9 > "$ROOTDIR/initramfs.cpio.gz"
cd "$ROOTDIR"

echo "[5/5] Build Complete! 'initramfs.cpio.gz' is ready."