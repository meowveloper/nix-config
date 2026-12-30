{ config, pkgs, lib, machineSettings, ... }: lib.mkMerge [
    {
        # Umbriel compositor + Noctalia shell + Noctalia greeter (greetd-based,
        # Wayland). Noctalia is started by Umbriel's autostart (see
        # dot-files/meow/.config/umbriel/config.toml), not a systemd user service.
        programs.umbriel.enable = true;
        programs.noctalia = {
            enable = true;
            recommendedServices.enable = true;
        };
        services.displayManager.noctalia-greeter = {
            enable = true;
            settings = {
                keyboard = { layout = "us"; };
                cursor = { theme = "Adwaita"; size = 24; };
            };
        };

        # The Umbriel module imports wayland-session with XWayland disabled, so
        # XWayland is enabled explicitly here.
        programs.xwayland.enable = true;

        # GVfs is required by Luciole for Trash and remote mounts.
        services.gvfs.enable = true;

        # Keyring. The gnome-keyring module only wires the `login` PAM service,
        # so greetd needs its own PAM line to unlock the keyring at login.
        services.gnome.gnome-keyring.enable = true;
        security.pam.services.greetd.enableGnomeKeyring = true;

        # Luciole file manager: package plus the FileChooser portal backend.
        environment.systemPackages = [ pkgs.luciole ];
        xdg.portal.extraPortals = [ pkgs.luciole ];
    }

    # GPU block must stay: NVIDIA/PRIME (Intel iGPU + MX350) is independent of
    # the desktop environment.
    (lib.mkIf machineSettings.gpu.enable {
        # for screen recorder plugin
        programs.gpu-screen-recorder.enable = true;
        hardware.graphics = {
            enable = true;
            extraPackages = with pkgs; [
                nvidia-vaapi-driver
                libva-vdpau-driver
                libva
            ];
        };
        hardware.nvidia = {
            package = config.boot.kernelPackages.nvidiaPackages.${machineSettings.gpu.driver};
            open = false;
            modesetting.enable = true;
            powerManagement.enable = true;
            prime = {
                offload.enable = true;
                # Provides the `nvidia-offload` wrapper, which sets the PRIME
                # render-offload env vars (incl. Vulkan optimus) and then execs
                # the command. Needed to run GPU-heavy apps on the MX350.
                offload.enableOffloadCmd = true;
                intelBusId = machineSettings.gpu.intelBusId;
                nvidiaBusId = machineSettings.gpu.nvidiaBusId;
            };
        };
        services.xserver.videoDrivers = [ "nvidia" ];
    })
]
