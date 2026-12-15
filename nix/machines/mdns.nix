{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.avahi = {
    # allowInterfaces = [];
    # denyInterfaces = [];
    ipv4 = true;
    nssmdns4 = true;
    ipv6 = false;
    nssmdns6 = false;
    publish = {
      enable = true;
      workstation = false;
      addresses = false;
    };
    wideArea = false;
    allowPointToPoint = false;
  };
}
