{
  config,
  pkgs,
  lib,
  ...
}:

let
  allTargets = [
    "x86_64-linux"
    "x86_64-linux"
    "aarch64-linux"
    "riscv64-linux"
    "i686-linux"
  ];
in
{
  config = lib.mkIf config.roles.dev.enable {
    environment.systemPackages =
      with pkgs;
      [
        pkgsCross.riscv64.stdenv.cc
        pkgsCross.gnu32.stdenv.cc
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
        pkgsCross.aarch64-multiplatform.stdenv.cc
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isAarch64 [
        pkgsCross.gnu64.stdenv.cc
      ];

    boot.binfmt.emulatedSystems = lib.filter (
      system: system != pkgs.stdenv.hostPlatform.system
    ) allTargets;
    boot.binfmt.addEmulatedSystemsToNixSandbox = false;
  };
}
