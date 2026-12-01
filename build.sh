#!/bin/bash
# KuplinovOS — сборка ISO. Запускать на Debian 12 / Ubuntu 22.04+ (или в виртуалке) от root.
#   sudo ./build.sh              # 32-бит (i386): работает на ЛЮБОМ ПК, в т.ч. на 64-битных
#   sudo ARCH=amd64 ./build.sh   # 64-бит
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
ARCH="${ARCH:-i386}"
SUITE="${SUITE:-bookworm}"
VERSION="1.0"

[ "$(id -u)" = 0 ] || { echo "Запустите через sudo."; exit 1; }
for c in lb debootstrap perl python3; do
  command -v "$c" >/dev/null || { echo "Не найден '$c'. Установите: apt install live-build debootstrap perl python3 debian-archive-keyring"; exit 1; }
done
case "$ARCH" in
  i386)  FLAVOUR=686;   BOOTLOADERS="syslinux" ;;
  amd64) FLAVOUR=amd64; BOOTLOADERS="syslinux,grub-efi" ;;
  *) echo "ARCH должен быть i386 или amd64"; exit 1 ;;
esac

[ -f "$ROOT/wallpapers/winter.png" ] || python3 "$ROOT/scripts/gen-assets.py"
chmod +x "$ROOT"/applications/bin/* "$ROOT"/settings/* "$ROOT"/scripts/*.sh "$ROOT"/config/hooks/* 2>/dev/null || true

WORK="$ROOT/build/$ARCH"
rm -rf "$WORK"; mkdir -p "$WORK"; cd "$WORK"

lb config \
  --distribution "$SUITE" \
  --architectures "$ARCH" \
  --linux-flavours "$FLAVOUR" \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --bootloaders "$BOOTLOADERS" \
  --debian-installer live \
  --debian-installer-gui false \
  --apt-recommends false \
  --memtest none \
  --security true --updates true \
  --iso-application "KuplinovOS" --iso-volume "KuplinovOS $VERSION" --iso-publisher "KuplinovOS project" \
  --bootappend-live "boot=live components quiet splash locales=ru_RU.UTF-8 keyboard-layouts=us,ru keyboard-options=grp:alt_shift_toggle hostname=kuplinovos username=kuplinov"

C=config
mkdir -p $C/package-lists $C/hooks/live $C/includes.installer
I=$C/includes.chroot
put() { # put ИСТОЧНИК ПОЛНЫЙ_ПУТЬ_НАЗНАЧЕНИЯ
  mkdir -p "$I/$(dirname "$2")"; cp -a "$1" "$I/$2"
}
cp "$ROOT/packages/kuplinov.list.chroot" $C/package-lists/

# рабочий стол
S=etc/skel
put "$ROOT/desktop/openbox/autostart"        $S/.config/openbox/autostart
put "$ROOT/desktop/openbox/rc-patch.pl"      usr/share/kuplinov/rc-patch.pl
put "$ROOT/desktop/tint2/top.tint2rc"        $S/.config/tint2/top.tint2rc
put "$ROOT/desktop/tint2/dock.tint2rc"       $S/.config/tint2/dock.tint2rc
put "$ROOT/desktop/picom/picom.conf"         usr/share/kuplinov/picom.conf
put "$ROOT/desktop/pcmanfm/pcmanfm.conf"     $S/.config/pcmanfm/default/pcmanfm.conf
put "$ROOT/desktop/pcmanfm/desktop-items-0.conf" $S/.config/pcmanfm/default/desktop-items-0.conf
put "$ROOT/desktop/libfm/libfm.conf"         $S/.config/libfm/libfm.conf
put "$ROOT/desktop/gtk/settings.ini"         $S/.config/gtk-3.0/settings.ini
put "$ROOT/desktop/gtk/gtkrc-2.0"            $S/.gtkrc-2.0
put "$ROOT/desktop/dunst/dunstrc"            $S/.config/dunst/dunstrc
# приложения и скрипты
for f in "$ROOT"/applications/bin/* "$ROOT"/settings/kuplinov-settings; do put "$f" usr/local/bin/$(basename "$f"); done
for f in "$ROOT"/applications/desktop-files/*.desktop; do put "$f" usr/share/applications/$(basename "$f"); done
for n in kuplinov-explorer kuplinov-terminal kuplinov-center kuplinov-settings; do put "$ROOT/applications/desktop-files/$n.desktop" $S/Desktop/$n.desktop; done
# темы, иконки, обои, загрузочный экран
put "$ROOT/themes/openbox/Kuplinov"          usr/share/themes/Kuplinov
put "$ROOT/themes/rofi/kuplinov.rasi"        usr/share/kuplinov/rofi/kuplinov.rasi
put "$ROOT/icons/kuplinovos.svg"             usr/share/icons/hicolor/scalable/apps/kuplinovos.svg
put "$ROOT/wallpapers"                       usr/share/backgrounds/kuplinov
put "$ROOT/boot/plymouth-kuplinov"           usr/share/plymouth/themes/kuplinov
# системные настройки (sysctl, zram, lightdm, journald)
cp -a "$ROOT/config/system/." "$I/"
chmod 755 $I/usr/local/bin/* 2>/dev/null || true
# хуки и установщик
cp "$ROOT"/config/hooks/*.hook.chroot $C/hooks/live/
cp "$ROOT/installer/preseed.cfg" $C/includes.installer/preseed.cfg

lb build 2>&1 | tee "$ROOT/build/build-$ARCH.log"

ISO="$(ls -1 "$WORK"/*.iso | head -n1)"
mkdir -p "$ROOT/iso"
OUT="$ROOT/iso/KuplinovOS-$VERSION-$ARCH.iso"
mv "$ISO" "$OUT"; (cd "$ROOT/iso" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256")
echo; echo "ГОТОВО: $OUT"; ls -lh "$OUT"
