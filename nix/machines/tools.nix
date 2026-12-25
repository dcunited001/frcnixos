{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    fastfetch

    # hardware
    nixos-facter
    lm_sensors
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
    mtdutils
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
