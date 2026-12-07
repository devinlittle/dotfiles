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
  };

  roles = {
    dev.enable = true;
    desktop.enable = false;
    gaming.enable = true;
  };

  networking.hostName = "jemos";

  system.stateVersion = "26.11";
}
