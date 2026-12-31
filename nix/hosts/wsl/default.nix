{
  config,
  pkgs,
  username,
  ...
}:
{

  roles = {
    dev.enable = true;
    desktop.enable = true;
    gaming.enable = false;
  };

  wsl = {
    enable = true;
    defaultUser = username;
    usbip.enable = true;
    interop.register = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  environment.sessionVariables = {
    GALLIUM_DRIVER = "d3d12";
    MESA_D3D12_DEFAULT_ADAPTER_NAME = "NVIDIA";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland";
    GDK_BACKEND = "wayland";
    LD_LIBRARY_PATH = [ "/run/opengl-driver/lib" ];
  };

  networking.hostName = "jemos";
  networking.networkmanager.enable = false;
  networking.wireless.enable = false;

  system.stateVersion = "26.11";
}
