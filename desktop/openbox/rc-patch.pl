# Патч стандартного /etc/xdg/openbox/rc.xml: тема, кнопки слева (как в macOS), горячие клавиши.
# Запуск: perl -0pi rc-patch.pl rc.xml
s{(<theme>\s*<name>)[^<]*(</name>)}{$1Kuplinov$2};
s{<titleLayout>[^<]*</titleLayout>}{<titleLayout>CIML</titleLayout>};
my $kb = <<'KB';
    <keybind key="W-space"><action name="Execute"><command>kuplinov-start</command></action></keybind>
    <keybind key="A-F2"><action name="Execute"><command>kuplinov-start</command></action></keybind>
    <keybind key="W-l"><action name="Execute"><command>kuplinov-lock</command></action></keybind>
    <keybind key="C-A-t"><action name="Execute"><command>lxterminal</command></action></keybind>
    <keybind key="C-A-k"><action name="Execute"><command>kuplinov-egg</command></action></keybind>
KB
s{</keyboard>}{$kb  </keyboard>};
