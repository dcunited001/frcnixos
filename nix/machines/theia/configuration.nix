{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
{
  imports = [
    ../nix.nix
    ../serial.nix
    ../ssh.nix
    ../tools.nix
    ../services/tools.nix

    ./disko.nix
    ./net.nix
    ./ssh.nix
    ./term.nix
    ../users/dc.nix
    # ./users.nix
  ];

  networking.hostName = "theia";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  services.speechd.enable = false; # too many deps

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
