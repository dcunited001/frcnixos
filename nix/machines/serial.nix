{ pkgs, ... }:
{
  # i2c
  boot.kernelModules = [ "i2c_dev" ];
  users.groups.i2c = { };

  # default package ddccontrol will install GTK3
  services.ddccontrol.enable = true;
  services.ddccontrol.package = pkgs.ddcutil-service;
}
