# [[file:../../../README.org::*Upstream][Upstream:1]]
{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  rootPartitionUUID = "12345678-0ae0-484d-9d54-1234567890ab";
in
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "root=UUID=${rootPartitionUUID}"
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
    initrd.includeDefaultModules = false;
    initrd.availableKernelModules = [
      # "ahci_dwc"
      # "phy_rockchip_naneng_combphy"
    ];
    initrd.kernelModules = [
      "dm_mod"
      "mmc_block"
      "nvme"
    ];
    kernelModules = [
      # "brcmfmac"
      # "brcmutil"
      # "btbcm"
      "bluetooth"
      "hci_uart"
      "btusb"
    ];
  };

  environment.systemPackages = [
    pkgs.rkmon # GPU/NPU/VPU/RGA/thermal monitor for RK3588
  ];

  hardware = {
    enableRedistributableFirmware = true;
    deviceTree.enable = true;
    deviceTree.name = "rockchip/rk3588-orangepi-5-plus.dtb";

    # smaller image, but needs facter.json
    enableAllHardware = lib.mkForce false;
  };

  powerManagement.cpuFreqGovernor = "schedutil";
}
# Upstream:1 ends here
