{ config, userSettings, ... }: {
    # No packages: umbriel + noctalia are system packages (programs.*.enable).
    xdg.configFile."umbriel/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${userSettings.dotfiles_path}/meow/.config/umbriel/config.toml";
    xdg.configFile."noctalia/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${userSettings.dotfiles_path}/meow/.config/noctalia/config.toml";
}
