{ pkgs, ... }:
{
  users.defaultUserShell = pkgs.zsh;

  programs.zsh = {
    enable = true;
    enableLsColors = true;
    enableCompletion = true;
  };

  programs.bash = {
    completion.enable = true;
  };

  programs.git = {
    enable = true;
    prompt.enable = true;
    lfs.enable = true;
  };

  console = {
    font = "Lat2-Terminus16";
  };

  services.gpm.enable = true;
}
