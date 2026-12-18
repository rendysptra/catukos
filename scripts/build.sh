#!/bin/bash
set -e

ISO_URL="https://releases.ubuntu.com/26.04/ubuntu-26.04-live-server-amd64.iso"
ISO_CACHE="${ISO_CACHE:-/var/cache/catukos/ubuntu-26.04.iso}"
OUTPUT_ISO="${OUTPUT_ISO:-catukos-26.04-amd64.iso}"
WORK_DIR="./iso-work"

echo "[1/4] Mengecek cache ISO Ubuntu 26.04 Server..."
if [ -f "$ISO_CACHE" ]; then
  echo "Cache ditemukan di $ISO_CACHE (skip download)."
else
  echo "Cache belum ada, mendownload dari $ISO_URL..."
  mkdir -p "$(dirname "$ISO_CACHE")"
  wget -nv -O "$ISO_CACHE" "$ISO_URL"
fi

echo "[2/4] Extracting ISO contents..."
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"
xorriso -osirrox on -indev "$ISO_CACHE" -extract / "$WORK_DIR"
chmod -R u+w "$WORK_DIR"

echo "[3/4] Injecting CatukOS autoinstall & OwnCloud stack..."
mkdir -p "$WORK_DIR/nocloud"
mkdir -p "$WORK_DIR/catukos-files"

touch config/meta-data
cp config/user-data "$WORK_DIR/nocloud/user-data"
cp config/meta-data "$WORK_DIR/nocloud/meta-data"
cp docker/docker-compose.yml "$WORK_DIR/catukos-files/docker-compose.yml"

# Modifikasi GRUB agar otomatis menjalankan autoinstall
sed -i 's|---|autoinstall ds=nocloud\\\;s=/cdrom/nocloud/ ---|g' "$WORK_DIR/boot/grub/grub.cfg"
sed -i 's/Try or Install Ubuntu Server/Install CatukOS 26.04 (Auto OwnCloud)/g' "$WORK_DIR/boot/grub/grub.cfg"

echo "[4/4] Repacking full ISO (with /pool & /dists) into $OUTPUT_ISO..."
xorriso -indev "$ISO_CACHE" \
  -outdev "$OUTPUT_ISO" \
  -volid "CATUKOS_26_04" \
  -boot_image any replay \
  -map "$WORK_DIR/nocloud" /nocloud \
  -map "$WORK_DIR/catukos-files" /catukos-files \
  -map "$WORK_DIR/boot/grub/grub.cfg" /boot/grub/grub.cfg

echo "Ukuran akhir ISO:"
ls -lh "$OUTPUT_ISO"
