{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  roles = {
    dev.enable = true;
    desktop.enable = false;
    gaming.enable = false;
  };

  networking.hostName = "nemos";

  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  boot.kernelModules = [
    "usbip-core"
    "usbip-host"
    "vhci-hcd"
  ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.enableRedistributableFirmware = true;

  environment.systemPackages = [
    config.boot.kernelPackages.usbip
  ];

  system.stateVersion = "26.11";
}
