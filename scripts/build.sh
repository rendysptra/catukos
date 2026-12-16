#!/bin/bash
set -e

ISO_URL="https://releases.ubuntu.com/26.04/ubuntu-26.04-live-server-amd64.iso"
ORIG_ISO="ubuntu-26.04.iso"
OUTPUT_ISO="catukos-26.04-amd64.iso"
WORK_DIR="./iso-work"

echo "[1/4] Downloading Ubuntu 26.04 Server ISO..."
wget -nv -O "$ORIG_ISO" "$ISO_URL"

echo "[2/4] Extracting ISO contents..."
mkdir -p "$WORK_DIR"
xorriso -osirrox on -indev "$ORIG_ISO" -extract / "$WORK_DIR"
chmod -R u+w "$WORK_DIR"

echo "[3/4] Injecting CatukOS autoinstall & OwnCloud stack..."
mkdir -p "$WORK_DIR/nocloud"
mkdir -p "$WORK_DIR/catukos-files"

# Pastikan file meta-data selalu tersedia meskipun terhapus di repo
touch config/meta-data
cp config/user-data "$WORK_DIR/nocloud/user-data"
cp config/meta-data "$WORK_DIR/nocloud/meta-data"
cp docker/docker-compose.yml "$WORK_DIR/catukos-files/docker-compose.yml"

# Modifikasi GRUB agar otomatis menjalankan autoinstall
sed -i 's|---|autoinstall ds=nocloud\\\;s=/cdrom/nocloud/ ---|g' "$WORK_DIR/boot/grub/grub.cfg"
sed -i 's/Try or Install Ubuntu Server/Install CatukOS 26.04 (Auto OwnCloud)/g' "$WORK_DIR/boot/grub/grub.cfg"

echo "[4/4] Repacking into $OUTPUT_ISO..."
xorriso -indev "$ORIG_ISO" \
  -outdev "$OUTPUT_ISO" \
  -volid "CATUKOS_26_04" \
  -boot_image any replay \
  -map "$WORK_DIR/nocloud" /nocloud \
  -map "$WORK_DIR/catukos-files" /catukos-files \
  -map "$WORK_DIR/boot/grub/grub.cfg" /boot/grub/grub.cfg

echo "Build selesai: $OUTPUT_ISO"