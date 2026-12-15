{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{

  packages = [
    # inputs.pkl-nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.
    inputs.espidf-nix.packages.${pkgs.stdenv.hostPlatform.system}.esp-idf
  ];
}
