{ pkgs, ... }: {
    # GTK theme packages are kept so GTK apps and theme pickers can use them.
    # Theme selection is done by Noctalia's GTK templates (adw-gtk3), not
    # home-manager's gtk module, which would pin
    # ~/.config/gtk-3.0/settings.ini.
    home.packages = with pkgs; [
        adw-gtk3
        papirus-icon-theme
    ];
}
