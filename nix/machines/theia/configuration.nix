# [[file:../../../README.org::*Vendor vs Upstream][Vendor vs Upstream:1]]
{
  pkgs,
  lib,
  inputs,
  ...
}:
{
  imports = [
    ./nix/machines/serial.nix
    ./nix/machines/ssh.nix
    ./nix/machines/tools.nix

    ./nix/machines/theia/kernel.nix
    ./nix/machines/theia/disko.nix
    ./nix/machines/theia/net.nix
    ./nix/machines/theia/ssh.nix
    ./nix/machines/theia/term.nix
    ./nix/machines/users/dc.nix
    ./nix/machines/users/users.nix
  ];

  networking.hostName = "theia";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  hardware.enableRedistributableFirmware = true;

  services.speechd.enable = false; # too many deps

  # common kernel params
  boot.kernelParams = [
      "rootwait"

      # TODO: got a warning for "earlycon"
      "earlycon" # enable early console, so we can see the boot messages via serial port / HDMI
      "consoleblank=0" # disable console blanking(screen saver)
      "console=ttyS2,1500000" # serial port
      "console=tty1" # HDMI

      # from vendor sdImage in nixos-rk3588.nix
      "cgroup_enable=cpuset"
      "cgroup_memory=1"
      "cgroup_enable=memory"
      "swapaccount=1"
  ]
}
# Vendor vs Upstream:1 ends here
