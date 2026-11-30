# [[file:../../../README.org::*Vendor][Vendor:1]]
{
  lib,
  config,
  pkgs,
  ...
}:
let
  rootPartitionUUID = "12345678-0ae0-484d-9d54-1234567890ab";
in
{
  boot = {
    loader = {
      grub.enable = lib.mkForce false;
      generic-extlinux-compatible.enable = lib.mkForce true;
    };

    kernelParams = [
      "root=UUID=${rootPartitionUUID}"
      "rootfstype=btrfs"
    ];
    consoleLogLevel = 7;

    # I didn't disable this in the original build
    # supportedFilesystems = {
    #   zfs = lib.mkForce false; # nixos-rk3588 disables ZFS (kernel versioning constraints)
    # };
  };

  hardware.enableRedistributableFirmware = true;

  # TODO: how to specify u-boot here
}
# Vendor:1 ends here
