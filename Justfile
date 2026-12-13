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
# Machines:1 ends here

# [[file:README.org::*UART][UART:1]]
# sn="10.11.22.0/24"; just -n nmapscan "$sn" | wl-copy
nmapsubnet := "10.20.30.0/24"
nmapdt:=`date +%Y%m%d-%H%M%S`
nmapscan subnet=nmapsubnet dt=nmapdt:
    nmap -sn -PR "{{ subnet }}" -oX "log/nmap/{{ dt }}.xml"

# ifx=wlp1s0; just -n arpscan "$ifx" | wl-copy
arpifx := "wlp1s0"
arpscan ifx=arpifx:
    arp-scan -I "{{ ifx }}" --localnet

# reboot with `reset`
uartdt:=`date +%Y%m%d-%H%M%S`
uarttype:='uart'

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
