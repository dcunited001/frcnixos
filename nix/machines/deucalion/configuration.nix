{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../net.nix
    ../nix.nix
    ../serial.nix
    ../ssh.nix
    ../term.nix
    ../tools.nix
    ../services/locate.nix

    ./disko.nix
    ./ssh.nix
    ../users/dc.nix
    # ./users.nix
  ];
  networking.hostName = "deucalion";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  services.speechd.enable = false; # too many deps
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  system.stateVersion = "26.11";
}
