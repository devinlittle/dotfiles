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
    gaming.enable = true;
  };

  networking.hostName = "jemos";

  system.stateVersion = "26.11";
}
