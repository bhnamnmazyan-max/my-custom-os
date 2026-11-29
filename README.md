<div align="center">

# 🐧 My Custom OS

**A bootable Linux system built from scratch — BusyBox + a kernel + a 40-line `init`.**

[![Shell](https://img.shields.io/badge/shell-bash-4eaa25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![BusyBox](https://img.shields.io/badge/BusyBox-1.36.1-f5a623)](https://busybox.net/)
[![QEMU](https://img.shields.io/badge/runs%20in-QEMU-ff6600)](https://www.qemu.org/)
[![Size](https://img.shields.io/badge/initramfs-~1%20MB-2ea043)](#)

[English](README.md) · [فارسی](README.fa.md)

</div>

---

No distro, no package manager, no systemd. Just the minimum needed to get a Linux kernel
to hand you a working shell:

1. Download and statically compile **BusyBox** → every basic Unix command in one binary.
2. Build a tiny **rootfs** (`/bin`, `/etc`, `/proc`, `/sys`, `/dev`, …).
3. Write an **`init`** that mounts the virtual filesystems and `exec`s `/bin/sh`.
4. Pack it all into a **`initramfs.cpio.gz`**.
5. Boot it in QEMU with a kernel.

The result is a ~1 MB userspace that boots in under a second and drops you into a shell.

## ✨ What's inside

| Piece | Role |
|---|---|
| 🧰 **BusyBox 1.36.1** | `ls`, `cat`, `mount`, `sh`, … — all statically linked |
| 🧩 **`init`** | Mounts `proc`, `sysfs`, `devtmpfs`, prints a banner, starts the shell |
| 📦 **initramfs** | The whole root filesystem as one gzip'd cpio archive |
| 🖥️ **`run.sh`** | One-command QEMU boot (`-nographic`, serial console) |

## 🚀 Build

Requires Linux or WSL with `gcc`, `make`, `cpio`, `gzip`, `wget`.

```bash
sudo apt install build-essential cpio gzip wget
./build.sh
```

Output: `initramfs.cpio.gz`

## ▶️ Run

```bash
# grab a kernel from your host
sudo cp /boot/vmlinuz-$(uname -r) ./vmlinuz
sudo chown $USER:$USER ./vmlinuz

./run.sh
```

Or manually:

```bash
qemu-system-x86_64 -kernel ./vmlinuz -initrd ./initramfs.cpio.gz \
  -append "console=ttyS0 quiet" -nographic
```

Exit QEMU with `Ctrl-A`, then `X`.

## 🗂 Project layout

```
my-custom-os/
├── build.sh              # 5-step build: clean → BusyBox → init → cpio
├── run.sh                # boot the result in QEMU
├── src/                  # helper sources
├── vmlinuz               # kernel (copied from the host)
└── initramfs.cpio.gz     # generated
```

## 🧪 Good next steps

- [ ] Add a real `/etc/inittab` and getty
- [ ] Ship `nano` + `dropbear` (SSH) in the initramfs
- [ ] Persist state with a small ext4 image
- [ ] Build a real ISO with GRUB instead of QEMU `-kernel`

## 📄 License

No license file yet — add one before publishing.
