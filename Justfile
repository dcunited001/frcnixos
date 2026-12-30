# [[file:README.org::*Devenv Tasks][Devenv Tasks:1]]
dthooks:
    devenv tasks run devenv:git-hooks:run
# Devenv Tasks:1 ends here

# [[file:README.org::*Secretspec][Secretspec:1]]
# running check will generate schema
ss-check-schema:
    secretspec schema

# not sure how to get all of these at once for project/profile/provider
ss-host-age-identities:
    schemaspec schema --profile=machines | yq -y '.properties | keys' | grep 'AGE_'

# secretspec schema --profile=machines | yq -y '.properties | keys | map(select(match("AGE"))) | join(" ")'
# Secretspec:1 ends here

# [[file:README.org::*Machines][Machines:1]]
# generates SSH keys
ssproject := `tomlq '.project.name' secretspec.toml`
ssmachines := 'machines'
ssmachinesfiles := ".secrets/" + ssproject + "/" + ssmachines

# ..... just logged swapping the host keys lol ... and i guess passwords =/
ss-mach-check:
    secretspec check --profile "{{ ssmachines }}"
ss-mach-pubgen:
    ssh-keygen -y -f "{{ ssmachinesfiles }}/MACH_INSTALL_KEY" >  "{{ ssmachinesfiles }}/MACH_INSTALL_KEY.pub"
    ssh-keygen -y -f "{{ ssmachinesfiles }}/MACH_DEPLOY_KEY" >  "{{ ssmachinesfiles }}/MACH_DEPLOY_KEY.pub"

devenv-install-theia:
    devenv machines install --secretspec-profile="{{ ssmachines }}"

# kexec will fail against some debian images
devenv-install-debian-kexec host=installhost:
    ssh -F ".ssh/config" "{{ host }}" /bin/sh -c 'apt update && apt install kexec-tools'
# Machines:1 ends here

# [[file:README.org::*Nixos Facter][Nixos Facter:1]]
# test with `just -n devenv-install-factor-genfhs $(hostname)` # lol
installhost := "theia"
factergennix := '/root/.nix-profile/bin/nix' # for now (ain't nobody got time for dat)
factergencmd := 'run --option experimental-features "nix-command flakes" nixpkgs#nixos-facter -- -o /root/facter.json'
factergentype := 'orig'
devenv-install-facter host=installhost:
    devenv machines install --phases facter "{{ host }}"
devenv-install-facter-gen host=installhost:
    ssh -F ".ssh/config" "{{ host }}" -- nix run \
    --option experimental-features '"nix-command flakes"' \
    'nixpkgs#nixos-facter' -- -o /root/facter.json
devenv-install-facter-genfhs host=installhost:
    ssh -F ".ssh/config" "{{ host }}" -- {{ factergennix }} \
      run --option experimental-features '"nix-command flakes"' \
      'nixpkgs#nixos-facter' -- -o /root/facter.json
devenv-install-facter-nixfhs host=installhost:
    ssh -F ".ssh/config" "{{ host }}" -- {{ factergennix }} \
      --option experimental-features '"nix-command flakes"' version

# use -O for legacy transfers to circumvent debian hyprland-crypt's lack of sftp-server
devenv-install-facter-fetch host=installhost type=factergentype:
    mkdir -p ".machines/{{ host }}"
    scp -O -F ".ssh/config" "{{ host }}:/root/facter.json" \
      ".machines/{{ host }}/{{ type }}.facter.json"
# Nixos Facter:1 ends here

# [[file:README.org::*Disko][Disko:2]]
diskohost := "theia"

devenv-install-disko-luks-sendkey host=diskohost:
    #!/usr/bin/env bash
    secretspec run --profile="{{ host }}" -- bash -euo pipefail -c '
      secretname="{{ uppercase(host) }}"
      echo scp -p "${secretname}_LUKS_PASSPHRASE" "root@{{ host }}:/tmp/luks.key"
    '
# Disko:2 ends here

# [[file:README.org::*UART][UART:1]]
# reboot with `reset`
uartdt := `date +%Y%m%d-%H%M%S`
uarttype := 'uart'

baud := '1500000'
ttydev := 'USB0'
uart-mini type=uarttype:
    minicom -b "{{ baud }}" -D "/dev/tty{{ ttydev }}"
uart-mini-log type=uarttype dt=uartdt:
    minicom -b "{{ baud }}" -D "/dev/tty{{ ttydev }}" -C "log/uart/{{ type }}.{{ dt }}.log"
uart-screen type=uarttype:
    screen "/dev/tty{{ ttydev }}" "{{ baud }}"
uart-screen-log type=uarttype dt=uartdt:
    screen -L -Logfile "log/uart/{{ type }}.{{ dt }}.log" "/dev/tty{{ ttydev }}" "{{ baud }}"
# UART:1 ends here

# [[file:README.org::*Host Discovery][Host Discovery:1]]
# sn="10.11.22.0/24"; just -n nmapscan "$sn" | wl-copy
nmapsubnet := "10.20.30.0/24"
nmapdt := `date +%Y%m%d-%H%M%S`
nmapscan subnet=nmapsubnet dt=nmapdt:
    nmap -sn -PR "{{ subnet }}" -oX "log/nmap/{{ dt }}.xml"

# ifx=wlp1s0; just -n arpscan "$ifx" | wl-copy
arpifx := "wlp1s0"
arpscan ifx=arpifx:
    arp-scan -I "{{ ifx }}" --localnet
# Host Discovery:1 ends here

# [[file:README.org::*Fresh Tomato][Fresh Tomato:1]]
ssnetwork := 'network'
ssnetworkfiles := ".secrets/" + ssproject + "/" + ssnetwork
ss-net-check:
    secretspec check --profile "{{ ssnetwork }}"
ss-net-pubgen:
    ssh-keygen -y -f "{{ ssnetworkfiles }}/CHARON_SSH_KEY" >  "{{ ssnetworkfiles }}/CHARON_SSH_KEY.pub"

freshtomatodt := `date +%Y%m%d-%H%M%S`
freshtomatohost := "charon"
freshtomato-dump-test host=freshtomatohost dt=freshtomatodt:
    secretspec run --profile network -- /bin/sh -c 'echo "$CHARON_SSH_KEY"'

# this will 100% dump secrets btw
freshtomato-dump-nvram host=freshtomatohost dt=freshtomatodt:
    secretspec run --profile network -- /bin/sh -c \
      'ssh -F .ssh/config -i "$CHARON_SSH_KEY" charon nvram show' \
      > "log/freshtomato/{{ host }}.{{ dt }}.nvram"

# encrypt to the default encryption key
freshtomatogpgid := `gpg -K --with-keygrip --with-colons | grep ':e:' | awk -F: '/^ssb:u:/ {print $5}'`
freshtomato-dump-nvram-enc host=freshtomatohost dt=freshtomatodt:
    secretspec run --profile network -- /bin/sh \
      'ssh -F .ssh/config -i "$CHARON_SSH_KEY" charon nvram show' \
      | gpg -aer "{{ freshtomatogpgid }}" "log/freshtomato/{{ host }}.{{ dt }}.nvram"
# Fresh Tomato:1 ends here
