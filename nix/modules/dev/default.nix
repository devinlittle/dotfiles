{
  lib,
  config,
  pkgs,
  ...
}:
{

  options.roles.dev.enable = lib.mkEnableOption "development enviorment";

  config = lib.mkIf config.roles.dev.enable {
    environment.systemPackages = with pkgs; [
      clang
      llvm
      lld
      lldb
      #      compiler-rt
      mold
      ccache
      cmake
      meson
      ninja
      just
      gperf
      patchelf

      lazygit
      stylua
      shfmt
      shellcheck
      tree-sitter

      bun
    ];

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

  };
}
