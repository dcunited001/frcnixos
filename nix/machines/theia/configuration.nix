{
  pkgs,
  lib,
  inputs,
  config,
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

  networking.hostName = "theia";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  services.speechd.enable = false; # too many deps
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # # common kernel params
  boot.kernelParams = [
    "rootwait"
    "rootdelay=10"

    "earlycon" # enable console/UART early
    "consoleblank=0" # disable console blanking(screen saver)
    "console=ttyS2,1500000"
    "console=tty1" # HDMI

    "cgroup_enable=cpuset"
    "cgroup_memory=1"
    "cgroup_enable=memory"
    "swapaccount=1"
  ];

  system.stateVersion = "26.11";
}
