#!/bin/sh
# Этап 1: проверка железа. Запускать в любом Linux (в т.ч. в Live-сессии KuplinovOS).
echo "Процессор:$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2)"
if grep -qw lm /proc/cpuinfo; then echo "64-бит (флаг lm): ДА  -> можно ARCH=amd64, но i386 тоже работает"
else echo "64-бит (флаг lm): НЕТ -> нужен ARCH=i386 (по умолчанию)"; fi
grep -qw pae /proc/cpuinfo && echo "PAE: есть" || echo "PAE: нет (ядро 686 без PAE — наш вариант, всё ок)"
[ -d /sys/firmware/efi ] && echo "Режим загрузки: UEFI" || echo "Режим загрузки: BIOS (Legacy)"
echo "ОЗУ: $(awk '/MemTotal/ {printf "%d МБ", $2/1024}' /proc/meminfo)"
