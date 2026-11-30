# [[file:../../../README.org::*Networking][Networking:2]]
{ pkgs, ... }: {
  services.openssh.hostKeys = [
    {
      bits = 4096;
      path = "/etc/ssh/ssh_host_rsa_key";
      type = "rsa";
    }
    {
      path = "/etc/ssh/ssh_host_ed25519_key";
      type = "ed25519";
    }
    {
      type = "mldsa44-ed25519";
      path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
    }
  ];

  services.openssh.enable = true;
  users.users.root.openssh.authorizedKeys.keyFiles = [
    ./nix/machines/deploy.ed25519.pub
    ./nix/machines/install.ed25519.pub
  ];
}
# Networking:2 ends here
