{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  hostLabel = "asteria";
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
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 15;
      systemd-boot.consoleMode = "auto";
      efi.canTouchEfiVariables = true;
    };

    initrd.kernelModules = [
      "dm_mod"
      "mmc_block"
      "nvme"
      "cryptd"
      "btrfs"
      "zstd"
    ];

    kernelModules = [
      # temporarily for shitty wifi usb
      "brcmfmac"
      "brcmutil"
      "btbcm"
    ];
  };

  # todo: maybe not all of these
  boot.binfmt.emulatedSystems = [
    # "aarch64-linux"
    # "armv6l-linux"
    # "armv7l-linux"
  ];

  hardware.enableRedistributableFirmware = true;
}
