#!/bin/bash
# Запись ISO на флешку: sudo ./scripts/write-usb.sh iso/KuplinovOS-1.0-i386.iso /dev/sdX
set -e
ISO="$1"; DEV="$2"
[ -f "$ISO" ] && [ -b "$DEV" ] || { echo "Использование: $0 файл.iso /dev/sdX"; exit 1; }
lsblk "$DEV"
echo "ВСЕ ДАННЫЕ на $DEV будут УДАЛЕНЫ."
read -r -p "Введите YES для продолжения: " a; [ "$a" = YES ] || exit 1
umount "$DEV"?* 2>/dev/null || true
dd if="$ISO" of="$DEV" bs=4M status=progress conv=fsync && sync && echo "Готово."
