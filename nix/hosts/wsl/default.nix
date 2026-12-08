{
  config,
  pkgs,
  username,
  ...
}:
{
  wsl = {
    enable = true;
    defaultUser = username;
    interop.register = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;
  };

  roles = {
    dev.enable = true;
    desktop.enable = false;
    gaming.enable = false;
  };

  networking.hostName = "jemos";
  networking.networkmanager.enable = false;
  networking.wireless.enable = false;

  system.stateVersion = "26.11";
}
