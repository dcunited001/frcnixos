{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.locate.enable = true;
  services.locate = {
    prunePaths = [
      "/afs"
      "/gnu/store"
      "/net"
      "/media"
      "/mnt"
      "/sfs"
      "/tmp"
      "/udev"
      "/root"
      "/proc"
    ];
    pruneBindMounts = true;
  };
}
