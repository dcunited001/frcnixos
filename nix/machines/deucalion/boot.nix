{
  lib,
  config,
  pkgs,
  inputs,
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
    };

    initrd.kernelModules = [
      "dm_mod"
      "mmc_block"
      "nvme"
    ];

    kernelModules = [
      # temporarily for shitty wifi usb
      "brcmfmac"
      "brcmutil"
      "btbcm"
    ];
  };
}
