<div align="center">

# 🐧 سیستم‌عامل سفارشی من

**یک لینوکس بوت‌شدنی از صفر — BusyBox + کرنل + یک `init` چهل‌خطی.**

[![Shell](https://img.shields.io/badge/shell-bash-4eaa25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![BusyBox](https://img.shields.io/badge/BusyBox-1.36.1-f5a623)](https://busybox.net/)
[![QEMU](https://img.shields.io/badge/runs%20in-QEMU-ff6600)](https://www.qemu.org/)

[English](README.md) · [فارسی](README.fa.md)

</div>

---

نه توزیعی، نه پکیج‌منیجری، نه systemd. فقط کمترین چیزِ لازم تا کرنل لینوکس یک شل سالم
تحویلت بدهد:

۱. دانلود و کامپایل **استاتیک BusyBox** → همهٔ دستورات پایهٔ یونیکس در یک باینری.
۲. ساخت یک **rootfs** کوچک (`/bin`، `/etc`، `/proc`، `/sys`، `/dev` و…).
۳. نوشتن **`init`** که فایل‌سیستم‌های مجازی را mount می‌کند و `/bin/sh` را اجرا می‌کند.
۴. بسته‌بندی همه در یک **`initramfs.cpio.gz`**.
۵. بوت در QEMU با یک کرنل.

نتیجه: یک userspace حدود ۱ مگابایت که در کمتر از یک ثانیه بوت می‌شود و شل می‌دهد.

## ✨ داخلش چه هست

| بخش | نقش |
|---|---|
| 🧰 **BusyBox 1.36.1** | `ls`، `cat`، `mount`، `sh` و… — همه استاتیک |
| 🧩 **`init`** | `proc`، `sysfs` و `devtmpfs` را mount می‌کند، بنر می‌زند و شل را اجرا می‌کند |
| 📦 **initramfs** | کل فایل‌سیستم به‌صورت یک آرشیو cpio فشرده |
| 🖥️ **`run.sh`** | بوت یک‌دستوری در QEMU (`-nographic`، کنسول سریال) |

## 🚀 ساخت

به لینوکس یا WSL با `gcc`، `make`، `cpio`، `gzip` و `wget` نیاز دارد.

```bash
sudo apt install build-essential cpio gzip wget
./build.sh
```

خروجی: `initramfs.cpio.gz`

## ▶️ اجرا

```bash
# کرنل را از هاست بردار
sudo cp /boot/vmlinuz-$(uname -r) ./vmlinuz
sudo chown $USER:$USER ./vmlinuz

./run.sh
```

یا به‌صورت دستی:

```bash
qemu-system-x86_64 -kernel ./vmlinuz -initrd ./initramfs.cpio.gz \
  -append "console=ttyS0 quiet" -nographic
```

خروج از QEMU: `Ctrl-A` و بعد `X`.

## 🗂 ساختار پروژه

```
my-custom-os/
├── build.sh              # ساخت ۵ مرحله‌ای: پاک‌سازی → BusyBox → init → cpio
├── run.sh                # بوت خروجی در QEMU
├── src/                  # سورس‌های کمکی
├── vmlinuz               # کرنل (کپی از هاست)
└── initramfs.cpio.gz     # خروجی ساخت
```

## 🧪 قدم‌های بعدی

- [ ] افزودن `/etc/inittab` واقعی و getty
- [ ] گذاشتن `nano` و `dropbear` (SSH) داخل initramfs
- [ ] ماندگاری وضعیت با یک ایمیج ext4 کوچک
- [ ] ساخت ISO واقعی با GRUB به‌جای `-kernel` در QEMU

## 📄 مجوز

هنوز فایل مجوز ندارد — قبل از انتشار یکی اضافه کن.
