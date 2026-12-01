#!/bin/bash
# Тест в виртуалке с 1 ГБ ОЗУ (как на целевом ПК): ./scripts/test-qemu.sh iso/KuplinovOS-1.0-i386.iso
ISO="${1:?укажите ISO}"
exec qemu-system-i386 -m 1024 -cdrom "$ISO" -boot d -vga std -device AC97 ${KVM:+-enable-kvm}
