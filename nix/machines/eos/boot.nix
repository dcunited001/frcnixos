{
  config,
  lib,
  pkgs,
  ...
}:
let
  hostLabel = "eos";
  rootPartLabel = hostLabel + "-root";
in
{

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      ("root=PARTLABEL=" + rootPartLabel)
      "rootfstype=btrfs"
    ];
    consoleLogLevel = 7;

    loader = {
      grub.enable = lib.mkForce false;
      generic-extlinux-compatible.enable = lib.mkForce true;
    };
    supportedFilesystems = {
      zfs = lib.mkForce false;
    };
    # initrd.includeDefaultModules = false;
    # initrd.availableKernelModules = [ ];

    initrd.kernelModules = [
      "dm_mod"
      "mmc_block"
      "nvme"
    ];
    # kernelModules = [ ]; # has broadcom

    environment.systemPackages = [ ];

    hardware = {
      enableRedistributableFirmware = true;
      deviceTree.enable = true;
      # deviceTree.name = "rockchip/rk3588-orangepi-5-plus.dtb";

      # # smaller image, but needs facter.json
      # enableAllHardware = lib.mkForce false;
    };

    # better for ARM applications, generally (details...)
    powerManagement.cpuFreqGovernor = "schedutil";
  };

}
