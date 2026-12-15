{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  hostLabel = "deucalion";
  rootDiskById = "/dev/disk/by-id/nvme-SSDPEKKF256G8_NVMe_INTEL_256GB_BTHH82800Z83256B";
  dataDiskById = "/dev/disk/by-id/ata-Samsung_SSD_870_QVO_1TB_S6R8NJ0T409134R";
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
        root = {
          size = "192G";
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

  disko.devices.disk.sata = {
    device = dataDiskById;
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        data = {
          size = "512G";
          content = {
            type = "filesystem";
            label = hostLabel + "-data";
            format = "ext4";
            mountpoint = "/data";
          };
        };
      };
    };
  };
}
