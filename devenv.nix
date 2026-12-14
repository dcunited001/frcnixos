# [[file:README.org::*Config][Config:1]]
{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  # https://github.com/meillaya/kernscope/blob/1c69ae251e3c22c3189d8a2e04cc5b15ea8624c6/devenv.nix

  packages = [
    pkgs.git
    pkgs.just
    pkgs.pkg-config
    pkgs.libxml2
    pkgs.jq
    pkgs.yq

    # pkgs.tomlq
    pkgs.nmap

    pkgs.minicom
    # pkgs.secretspec
    pkgs.screen
  ];

  # https://devenv.sh/processes/
  # processes.dev.exec = "${lib.getExe pkgs.watchexec} -n -- ls -la";

  enterShell = ''
    git --version
    if [ -n "''${BASH_VERSION:-}" ] && command -v secretspec >/dev/null 2>&1; then
      source <(secretspec completions bash)
    fi
  '';
  dotenv.enable = false;

  # tasks = {
  #   "myproj:setup".exec = "mytool build";
  #   "devenv:enterShell".after = [ "myproj:setup" ];
  # };

  git-hooks.hooks = {
    shellcheck.enable = true;
    nixfmt.enable = true;
  };
  # git-hooks.settings.rust.cargoManifestPath = "./Cargo.toml";

  # secretspec.enable and other options only work from YAML afaik
  # prefer explicit CLI --secretspec-profile and --secretspec-provider
  profiles = {
    machines.module = {
      env.SECRETSPEC_PROFILE = "machines";
      env.SECRETSPEC_PROVIDER = "machines";
    };
  };
  machines = {

    eos =
      let
        targetSystem = "aarch64-linux";
      in
      {
        system = targetSystem;
        target.host = "root@eosinstall";
        target.sshOpts = [
          "-F"
          ".ssh/config"
          "-o"
          "IdentitiesOnly=yes"
        ];
        install.copyHostKeys = true;
        nixos = {
          imports = [
            ./nix/machines/eos/boot.nix
            ./nix/machines/eos/configuration.nix
          ];
        };
      };

    # no idea if this still works: 6+ hours to build kernel (on install)
    theia-vendor =
      let
        targetSystem = "aarch64-linux";
        pkgsKernel = import inputs.nixpkgs { system = targetSystem; };
      in
      {
        system = targetSystem;

        # target.host = "root@theiainstall";
        target.host = "root@theiadeploy";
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

    theia-upstream =
      let
        targetSystem = "aarch64-linux";
      in
      {
        system = targetSystem;

        # target.host = "root@theiainstall";
        target.host = "root@theiadeploy";
        target.sshOpts = [
          "-F"
          ".ssh/config"
          "-o"
          "IdentitiesOnly=yes"
        ];
        install.copyHostKeys = true;
        hardware.facter = ".machines/theia/facter.armbian-7.3.6.json";
        nixos = {
          imports = [
            ./nix/machines/theia/boot-upstream.nix
            ./nix/machines/theia/configuration.nix
          ];
        };
      };
  };
}
# Config:1 ends here
