{
  lib,
  config,
  pkgs,
  username,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  configDir = "${dotfilesDir}/.config";
  configEntries = builtins.attrNames (builtins.readDir ../../.config);

  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  xdg.configFile = lib.genAttrs configEntries (name: {
    source = link ".config/${name}";
  });

  home.file = {
    ".bashrc".source = link ".bashrc";
    ".gitconfig".source = link ".gitconfig";
    ".ssh".source = link ".ssh";
    ".gnupg".source = link ".gnupg";
  };

  home.stateVersion = "26.11";
}
