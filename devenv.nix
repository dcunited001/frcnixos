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
    pkgs.dell-command-configure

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
        target.host = "eosinstall";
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

    asteria =
      let
        targetSystem = "x86_64-linux";
      in
      {
        system = targetSystem;
        target.host = "asteriadeploy";
        install.copyHostKeys = true;

        # send with disko instead
        # install.encryptionKeys."/tmp/luks.key" = ".tmp/asteria/luks.key";
        install.secretspec = {
          extraPackages = pkgs: [ pkgs.sops ];
          execution = "target";
          profile = "machines";
        };
        install.secrets = {
          "/var/lib/sops-nix/key.txt" = {
            secret = "HOST_AGE_KEY";
            owner = "0:0";
            mode = "0600";
          };
        };
        nixos = {
          imports = [
            ./nix/machines/asteria/boot.nix
            ./nix/machines/asteria/configuration.nix
          ];
        };
      };

    deucalion =
      let
        targetSystem = "x86_64-linux";
      in
      {
        system = targetSystem;
        target.host = "deucaliondeploy";
        install.copyHostKeys = true;
        nixos = {
          imports = [
            ./nix/machines/deucalion/boot.nix
            ./nix/machines/deucalion/configuration.nix
          ];
        };
      };

    theia =
      let
        targetSystem = "aarch64-linux";
      in
      {
        system = targetSystem;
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
