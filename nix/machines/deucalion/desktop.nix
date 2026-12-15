{
  config,
  lib,
  pkgs,
  ...
}:

{
  services.libinput.enable = true;

  # app images
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  # apps
  programs.chromium.enable = true;
  programs.thunar.enable = true;
}
