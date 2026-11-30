# [[file:README.org::*Config][Config:1]]
{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  # https://github.com/meillaya/kernscope/blob/1c69ae251e3c22c3189d8a2e04cc5b15ea8624c6/devenv.nix

  # https://devenv.sh/packages
  packages = [
    pkgs.git
    pkgs.just
    pkgs.pkg-config
    pkgs.libxml2
    pkgs.jq
    # pkgs.yq-go
    pkgs.yq
    # pkgs.tomlq

    pkgs.minicom
    pkgs.secretspec
  ];
  # languages.python.enable = true;
  #   languages.python = {
  # }

  # https://devenv.sh/processes/
  # processes.dev.exec = "${lib.getExe pkgs.watchexec} -n -- ls -la";

  scripts.hello.exec = ''
    echo hello from $GREET
  '';

  enterShell = ''
    hello
    git --version
  '';

  # tasks = {
  #   "myproj:setup".exec = "mytool build";
  #   "devenv:enterShell".after = [ "myproj:setup" ];
  # };

  enterTest = ''
    echo "Running tests"
    git --version | grep --color=auto "${pkgs.git.version}"
  '';

  # git-hooks.hooks = {
  #   clippy = {
  #     enable = true;
  #     settings.offline = false;
  #     extraPackages = [ pkgs.openssl ];
  #   };
  # };
  # git-hooks.settings.rust.cargoManifestPath = "./Cargo.toml";

  machines = {
    theia-vendor = let
      targetSystem = "aarch64-linux";
      pkgsKernel = import inputs.nixpkgs { system = targetSystem; };
    in {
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
        _module.args.rk3588 = { # (vendor)
          inherit (inputs) nixpkgs;
          inherit pkgsKernel;
        };
        imports = [
          inputs.nixos-rk3588.nixosModules.boards.orangepi5plus.core # (vendor)
          ./nix/machines/theia/boot-vendor.nix
          ./nix/machines/theia/configuration.nix
        ];
        services.openssh.enable = true;
        users.users.root.openssh.authorizedKeys.keyFiles = [
          ./nix/machines/deploy.ed25519.pub
          ./nix/machines/install.ed25519.pub
        ];
      };
    };

    theia-upstream = let
      targetSystem = "aarch64-linux";
    in {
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
        imports = [
          ./nix/machines/theia/boot-upstream.nix
          ./nix/machines/theia/configuration.nix
        ];
      };
    };
  };
}
# Config:1 ends here
