{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{

  machines = {

    # add to devenv.local.yaml:
    #
    # includes
    # - nix/machines/theia/machine-vendor.nix
    #
    # no idea if this still works: 6+ hours to build kernel (on install)
    theia-vendor =
      let
        targetSystem = "aarch64-linux";
        pkgsKernel = import inputs.nixpkgs { system = targetSystem; };
      in
      {
        system = targetSystem;

        target.host = "root@theiainstall";
        target.sshOpts = [
          "-F"
          ".ssh/config"
          "-o"
          "IdentitiesOnly=yes"
        ];
        install.copyHostKeys = true;
        nixos = {
          _module.args.rk3588 = {
            # (vendor)
            inherit (inputs) nixpkgs;
            inherit pkgsKernel;
          };
          imports = [
            inputs.nixos-rk3588.nixosModules.boards.orangepi5plus.core # (vendor)
            ./nix/machines/theia/boot-vendor.nix
            ./nix/machines/theia/configuration.nix
          ];
        };
      };
  };
}
