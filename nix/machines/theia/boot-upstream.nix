# [[file:../../../README.org::*Upstream][Upstream:1]]
{ lib, config, pkgs, inputs, modulesPath, ... }: let
  rootPartitionUUID = "12345678-0ae0-484d-9d54-1234567890ab";
  uboot = pkgs.ubootOrangePi5Plus;
in
{
  # pass into devenv.nix instead?
  # 
  # imports = [ "${inputs.nixpkgs}/nixos/modules/installer/sd-card/sd-image.nix" ];
  imports = [ "${modulesPath}/installer/sd-card/sd-image.nix" ];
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
      zfs = lib.mkForce false; # nixos-rk3588 disables ZFS (kernel versioning constraints)
    };
  };

  hardware.enableRedistributableFirmware = true;
  hardware.deviceTree.name = "rockchip/rk3588-orangepi-5-plus.dtb";
  boot.initrd.availableKernelModules = [
    "ahci_dwc"
    "phy_rockchip_naneng_combphy"
  ];

  #   sd-card.img
  #   │
  #   ├── 32MB gap: contains u-boot code at correct offsets (where board expects it)
  #   ├── 1MB RPi-specific "firmware" partition (unused; mounts to /boot/firmware)
  #   └── / 
  #       ├── /boot/extlinux: how u-boot finds the kernel to boot
  #       └── /boot/nixos: all installed kernels, referenced by extlinux

  sdImage = {
    inherit rootPartitionUUID;
    compressImage = true;

    populateFirmwareCommands = "";
    firmwareSize = 1; # MiB
    firmwarePartitionName = "DUMMY_UNUSED";
    firmwarePartitionOffset = 32; # needed to fit idbloader.img & u-boot.itb

    populateRootCommands = ''
      ${config.boot.loader.generic-extlinux-compatible.populateCmd} -c ${config.system.build.toplevel} -d ./files/boot
    '';

    postBuildCommands = ''
      dd if=${uboot}/idbloader.img of=$img seek=64 conv=fsync,notrunc
      dd if=${uboot}/u-boot.itb of=$img seek=16384 conv=fsync,notrunc
    '';
  };

  fileSystems."/".fsType = lib.mkForce "btrfs";
  fileSystems."/".device = lib.mkForce rootPartitionUUID;
}
# Upstream:1 ends here
