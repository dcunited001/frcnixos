{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  hostLabel = "asteria";
  rootDiskById = "/dev/disk/by-id/ata-CT1000MX500SSD1_2237E665FA18";
  # dataDiskById = "/dev/disk/by-id/ata-Samsung_SSD_870_QVO_1TB_S6R8NJ0T409134R";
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
        swap = {
          size = "20G";
          content = {
            type = "swap";
          };
        };
        luks = {
          size = "100%";
          label = hostLabel + "-crypt";
          content = {
            type = "luks";

            passwordFile = "/tmp/luks.key"; # Interactive key
            additionalKeyFiles = [ "/tmp/luks.backup.key" ];

            enrollFido2 = true;
            extraFido2EnrollArgs = [
              # "--fido2-device=auto" # default
              "--fido2-with-client-pin=no"
              "--fido2-with-user-presence=yes"
            ];

            # matches type of boot.initrd.luks.devices.<name>
            settings = {
              allowDiscards = true;
              # keyFile = "/tmp/secret.key";
            };

            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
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
  };

  # disko.devices.disk.sata = {
  #   device = dataDiskById;
  #   type = "disk";
  #   content = {
  #     type = "gpt";
  #     partitions = {
  #       data = {
  #         size = "512G";
  #         label = hostLabel + "-data";
  #         content = {
  #           type = "filesystem";
  #           format = "ext4";
  #           mountpoint = "/data";
  #         };
  #       };
  #     };
  #   };
  # };
}
