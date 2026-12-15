{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  hostLabel = "eos";
  rootDiskById = "/dev/disk/by-id/mmc-ED2S5_0xb2ce68f0";
in
{
  disko.devices.disk.main = {
    device = rootDiskById;
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "2G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        # data = {
        #   size = "20G";
        #   content = {
        #     type = "filesystem";
        #     format = "ext4";
        #     mountpoint = "/data";
        #   };
        # };

        root = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ]; # Override existing partition
            label = hostLabel + "-root";
            subvolumes = {
              "/@" = {
                mountpoint = "/";
                mountOptions = [
                  "compress=zstd"
                ];
              };
              "/@/home" = {
                mountpoint = "/home";
                mountOptions = [
                  "compress=zstd"
                ];
              };
              "/@/data" = {
                mountpoint = "/data";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/nix" = {
                mountpoint = "/nix";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/var" = {
                mountpoint = "/var";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/var/cache" = {
                mountpoint = "/var/cache";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/var/tmp" = {
                mountpoint = "/var/tmp";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/var/log" = {
                mountpoint = "/var/log";
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              };
              "/@/gnu" = {
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
                mountpoint = "/gnu";
              };
              "/@/swap" = {
                mountpoint = "/.swapvol";
                swap = {
                  swapfile.size = "64M";
                  swapfile2.size = "64M";
                  swapfile2.path = "rel-path";
                };
              };
            };
          };
        };
      };
    };
  };
}
