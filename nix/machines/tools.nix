# [[file:../../README.org::*Basic Tools][Basic Tools:1]]
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    fastfetch
    lm_sensors

    mtdutils
    i2c-tools

    # no gui yet
    # emacs
    # neovim

    vim
    btop
    tmux
    minicom
    screen
    socat
    
    gnumake
    gdb

    ripgrep
    fd

    p7zip
    unzip
    zip

    # disk utils
    w3m-nographics
    testdisk
    ms-sys
    efibootmgr
    efivar
    parted
    gptfdisk
    ddrescue
    ccrypt
    cryptsetup
    fuse3
    sshfs-fuse
    btrfs-progs
    btrfs-list
    
    sdparm
    hdparm
    smartmontools
    pciutils
    usbutils
    nvme-cli
    # diskonaut-ng

    tree
    # nixd
    # nh
    # nixfmt
    jq
    yq
    jc
    sqlite

    pass
    age
    # age-plugin-yubikey
    # age-plugin-tpm
    # agenix-cli
    sops

    # pgpdump
    yubikey-manager
    yubikey-personalization
    yubico-piv-tool
    ent
    pwgen
    rng-tools
    cfssl
    pcsc-tools
  ];
}
# Basic Tools:1 ends here
