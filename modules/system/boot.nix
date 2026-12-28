{ pkgs, lib, machineSettings, ... }: {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # linuxPackages_latest is Linux 7.4 in nixpkgs 08188e7, but the legacy_580 NVIDIA driver
  # (last branch for Maxwell/Pascal/Volta) does not build against 7.4 yet (NVIDIA/open-gpu-kernel-modules#1716).
  # Stay on the 7.3 series while gpu.driver = legacy_580; switch back to linuxPackages_latest once fixed.
  boot.kernelPackages =
    if machineSettings.gpu.enable && machineSettings.gpu.driver == "legacy_580"
    then pkgs.linuxPackages_7_3
    else pkgs.linuxPackages_latest;
  boot.kernelParams = lib.mkIf machineSettings.gpu.enable [ "nvidia_drm.modeset=1" "nvidia_drm.fbdev=1" ];
}
