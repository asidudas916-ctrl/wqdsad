# KuplinovOS 1.0 — исходники

Лёгкая зимняя ОС на базе Debian 12 для слабых ПК (цель: 1 ГБ ОЗУ, HDD, BIOS).
Внешний вид в духе macOS: верхняя панель, Dock снизу, кнопки окон слева, поиск приложений.
Стек: Linux (ядро Debian), Xorg, Openbox, tint2, picom, rofi, pcmanfm, LightDM.

## ВАЖНО: статус
Это **исходный код проекта, ISO ещё не собран и не проверен на железе**. Собрать ISO нужно на компьютере с Linux
(или в виртуалке), потому что сборка скачивает пакеты Debian из интернета. Первая сборка может потребовать
мелких правок — пришлите лог `build/build-i386.log`, и я помогу.

## 1. Где собирать
Debian 12 или Ubuntu 22.04+ (можно в VirtualBox: 2 ГБ ОЗУ, 20 ГБ диска, интернет).
Windows/WSL для live-build не подходит.

    sudo apt install live-build debootstrap perl python3 debian-archive-keyring

## 2. Сборка
    unzip KuplinovOS-1.0-src.zip && cd KuplinovOS
    sudo ./build.sh                 # 32-бит (i386): запустится и на 32-, и на 64-битном процессоре
    sudo ARCH=amd64 ./build.sh      # 64-бит (если уверены, что процессор 64-битный)

Результат: `iso/KuplinovOS-1.0-i386.iso` (+ `.sha256`).

## 3. Запись на флешку
Windows: Rufus или balenaEtcher (режим «DD-образ»). Linux:

    sudo ./scripts/write-usb.sh iso/KuplinovOS-1.0-i386.iso /dev/sdX

## 4. Проверка в виртуалке (до реального ПК)
    ./scripts/test-qemu.sh iso/KuplinovOS-1.0-i386.iso      # 1 ГБ ОЗУ, как на целевом ПК

## 5. Установка на жёсткий диск
Загрузитесь с флешки, в меню выберите пункт установщика (Install / Debian Installer).
Установщик текстовый (самый экономный по памяти), работает без интернета, сам запрашивает диск, разметку,
пользователя и пароль и предупреждает перед форматированием. Автоматической разметки/удаления разделов нет.
В Live-режиме: пользователь `kuplinov`, пароль `live`.

## Что внутри
| Папка | Назначение |
|---|---|
| `build.sh` | Сборка ISO (live-build) |
| `packages/` | Список пакетов |
| `desktop/` | Openbox, tint2 (верхняя панель + Dock), picom, pcmanfm, GTK, уведомления |
| `applications/` | Kuplinov Start/Power/Lock/Mode/Welcome/Egg/About и ярлыки «Kuplinov …» |
| `settings/` | Kuplinov Settings |
| `themes/` | Тема окон Openbox, тема меню Start (rofi) |
| `boot/` | Экран загрузки Plymouth |
| `wallpapers/`, `icons/` | Обои и логотип |
| `config/` | sysctl, zram, LightDM, journald, хук сборки |
| `installer/` | Ответы для установщика |
| `scripts/` | check-cpu, write-usb, test-qemu, gen-assets |
| `kernel/` | Ядро не пишем: берётся стандартное ядро Debian |

## Возможности
- Верхняя панель: логотип (Kuplinov Start), системный трей (сеть, громкость), часы + календарь по клику.
- Dock: Explorer, Browser, Notes, Terminal, Player, Center, Monitor, Settings + открытые окна.
- Kuplinov Start (Super+Пробел или Alt+F2): поиск, часто запускаемые вверху, вкладка «Питание» (Ctrl+Tab).
- Режимы (Settings → Режим): **Lite** (без эффектов), **Normal** (плавное появление/исчезновение окон), **Winter** (+ снег).
- Приложения: pcmanfm, mousepad, lxtask, synaptic, lxterminal, mpv, NetSurf, galculator, xarchiver, viewnior.
- Память: zram (50% ОЗУ), sysctl под малое ОЗУ, без лишних служб, минимальная автозагрузка.
- Пасхалки: Ctrl+Alt+K, `kuplinov-egg storm`, случайное сообщение при входе.

## Честные ограничения
- Анимации: только fade через picom. Сложных анимаций окон/меню нет (это нагрузка для слабого ПК).
- Браузер NetSurf очень лёгкий, но современные сайты показывает плохо. Firefox ESR на 1 ГБ тяжёл:
  при желании `sudo apt install firefox-esr`.
- Цвета кнопок-«светофора» зависят от версии Openbox; в худшем случае кнопки будут одного цвета.
- Загрузочное меню (syslinux/GRUB) остаётся стандартным; брендинг Plymouth появляется после него.
- Установка GRUB для BIOS/UEFI в режиме «live» — самое вероятное место для доработки после первого теста.
- Скорость «комфортной работы на 1 ГБ» не измерена — нужен тест на реальном железе.

## Сборка через GitHub (без виртуалки)
1. Создайте на github.com публичный репозиторий и загрузите в него содержимое папки KuplinovOS
   (включая `.github/workflows/build-iso.yml`).
2. Вкладка Actions → «Build KuplinovOS ISO» → Run workflow (выберите i386).
3. Через 30–90 минут откройте завершённый запуск и скачайте artifact «KuplinovOS-ISO» (внутри zip с ISO).
Если сборка красная: скачайте artifact «build-log» и пришлите последние строки.
