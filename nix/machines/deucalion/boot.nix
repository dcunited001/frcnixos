{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  fooPartitionUUID = "12345678-0ae0-484d-9d54-1234567890ab";
in
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    consoleLogLevel = 7;

    loader = {
      grub.enable = lib.mkForce false;
    };

    kernelModules = [
      # temporarily for shitty wifi usb
      "brcmfmac"
      "brcmutil"
      "btbcm"
    ];
  };
}
