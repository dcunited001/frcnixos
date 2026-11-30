# [[file:../../../README.org::*Upstream][Upstream:1]]
{ lib, config, pkgs, inputs, modulesPath, ... }: let
  rootPartitionUUID = "12345678-0ae0-484d-9d54-1234567890ab";
  uboot = pkgs.ubootOrangePi5Plus;
in
{
  # pass into devenv.nix instead?
  #
  # imports = [ "${inputs.nixpkgs}/nixos/modules/installer/sd-card/sd-image.nix" ];
  imports = [
    "${modulesPath}/installer/sd-card/sd-image.nix"
    # "${modulesPath}/installer/sd-card/sd-image-aarch64.nix" # wrong kernel args
    # ./options.nix
  ];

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

  hardware = {
    enableRedistributableFirmware = true;
    deviceTree.enable = true;
    deviceTree.name = "rockchip/rk3588-orangepi-5-plus.dtb";
    enableAllHardware = lib.mkForce false;
  };

  powerManagement.cpuFreqGovernor = "schedutil";

  # For a better understanding of how this needs to be set up...
  # See https://github.com/phaitonican/orangepi5b-flake/blob/902083cbdb16eb04077ac450748811fd68b81999/hosts/orangepi5b/common.nix#L214
  sdImage = {
    inherit rootPartitionUUID;
    compressImage = false;

    # /dev/disk/by-label/${firmwarePartitionName}
    firmwarePartitionName = "BOOT"; # need to ensure this matches (unless boot from SPI...)
    firmwarePartitionOffset = 32; # needed to fit idbloader.img & u-boot.itb
    firmwareSize = 16; # the FAT partition is unused by this board

    # I'm booting from the u-boot on SPI flash anyways
    populateFirmwareCommands = "";
    populateRootCommands = ''
      mkdir -p ./files/boot
      ${config.boot.loader.generic-extlinux-compatible.populateCmd} \
        -c ${config.system.build.toplevel} -d ./files/boot
    '';

    # The upstream-built `u-boot-rockchip.bin` combines the idbloader and the
    # U-Boot FIT; it is written at sector 64 (32 KiB / 0x40).
    postBuildCommands = ''
      dd if=${uboot}/u-boot-rockchip.bin of=$img bs=512 seek=64 conv=notrunc,fsync status=none
    '';
  };

  # -----------------------
  # disko is incompatible with this... sdImage may also be completely
  # unnecessary (since i'm not using that u-boot, which i knew...)
  
  # fileSystems."/".fsType = lib.mkForce "btrfs";
  # fileSystems."/".device = lib.mkForce "/dev/disk/by-partuuid/12345678-0ae0-484d-9d54-1234567890ab";

  # -----------------------
  # rootPartitionUUID doesn't quite do the same thing in sd-image.nix as it does
  # in nixos-rk3588. IDK whether it would cause a labeling issue here though.

  # fileSystems."/".device = lib.mkForce rootPartitionUUID;
}
# Upstream:1 ends here
