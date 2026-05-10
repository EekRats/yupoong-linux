# toplevel
eula --agreed
lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone America/Chicago --utc
firstboot --disable
rootpw --lock
user --name=silas --groups=wheel,dialout,plugdev,video,input --password=yupoong --plaintext --gecos="Silas"

selinux --enforcing
firewall --enabled --ssh
services --enabled=NetworkManager,sshd,fail2ban,chronyd,firewalld --disabled=ModemManager
network --bootproto=dhcp --device=link --activate --hostname=yupoong
# ModemManager off because of proxmark/flipper

# disk stuff
zerombr
clearpart --all --initlabel
part biosboot --fstype=biosboot --size=1
part /boot/efi --fstype=efi --size=600
part /boot --fstype=ext4 --size=1024
part btrfs.01 --size=8192 --grow
btrfs none --label=yupoong btrfs.01
btrfs / --subvol --name=root LABEL=yupoong
btrfs /home --subvol --name=home LABEL=yupoong

bootloader --location=mbr --timeout=3 --append="rhgb quiet rd.luks.options=fido2-device=auto"
# enable fido2 promopts for initramfs
# if there isn't a key then it just goes to a passphrase. not the most secure but it will work for now

url --url="https://download.fedoraproject.org/pub/fedora/linux/releases/44/Everything/x86_64/os/"
repo --name=fedora --baseurl="https://download.fedoraproject.org/pub/fedora/linux/releases/44/Everything/x86_64/os/"
repo --name=updates --baseurl="https://download.fedoraproject.org/pub/fedora/linux/updates/44/Everything/x86_64/"
# rpm fusion in %post

%packages
@core
@standard
@hardware-support
glibc-langpack-en

# necessary crap
btrfs-progs
snapper
python3-dnf-plugin-snapper
dracut-live

# some basic stuff (I will use ansible to add more)
git
ansible-core
python3
python3-pip
python3-libdnf5
NetworkManager-wifi
NetworkManager-tui
iwlwifi-mvm-firmware
iwlwifi-dvm-firmware
greetd
greetd-tuigreet
sway
kitty
zsh
pam-u2f
pamu2fcfg
yubikey-manager
libfido2
cryptsetup
openssh-server
openssh-clients
fail2ban
firewalld
chrony
NetworkManager
wireguard-tools
sudo
nano
curl
wget
rsync
tar
unzip
jq
which
file
-gnome-shell
-gnome-session*
-gdm
-firefox # not sure yet
-PackageKit*
-abrt*
-PackageKit-command-not-found
-brltty
%end

%post --log=/var/log/yupoong-post.log --erroronfail
set -x

timeout 60 dnf install -y --nogpgcheck flatpak || echo "flatpak install was skipeped/failed"
timeout 30 flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || echo "flathub add was skipped/failed"

dnf copr enable -y kylegospo/grub-btrfs
dnf install -y grub-btrfs

# here we clone the Yupoong repo which has all the actual important stuff init (get it?)
mkdir -p /opt/yupoong
timeout 60 git clone https://github.com/eekrats/yupoong-linux /opt/yupoong || echo "yupoong failed cloning eekrats/yupoong.git - skipping ansible-pull"
chown -R silas:silas /opt/yupoong

if [ -d /opt/yupoong/ansible ]; then
  cd /opt/yupoong/ansible
  timeout 300 ansible-pull --connection=local --tags bootstrap -U https://github.com/eekrats/yupoong-linux site.yml || echo "failed during ansible-pull."
fi

cd /opt/yupoong
ansible-pull -U file:///opt/yupoong -d /opt/yupoong -i ansible/inventory/localhost.yml ansible/site.yml --tags bootstrap --connection=local

systemctl enable yupoong-firstrun.service 2>/dev/null || true
systemctl enable yupoong-sync.timer 2>/dev/null || true
systemctl set-default graphical.target

# forcing password change for silas because the password is yupoong rn and that's na good
chage -d 0 silas

# welcome message on frist boot!
cat > /etc/issue <<'EOF'

  Yupoong Linux v0.1

  First boot will run yupoong-firstrun automatically after login.
  Default login: silas:yupoong (you are forced to change the password after login)

EOF

%end
shutdown

# stuff I want to do:
# Yubikey integration (login, signing, unlocking LUKS, etc.?)
# access to sepulchre on login
# browser setup with extensions
# LUKS
# WireGuard to metalcore
# tailscale/headscale?
# scripts to setup caddy, scripts for setting up server or for rever proxy
# dnsmasq/systemd-resolved ?
# cloudflare ddns (also any tunnel stuff. Cloudflare tunnel may just be better than other options here)
# some kind of network storage connection?
# script to download stuff like:
  # burp suite
  # nmap
  # ffuf, gobuster
  # sqlmap
  # hashcat and various dictionaries
  # john
  # amass/subfinder/assetfinder
# a dedicated /pentest/ or similar directory so everything is stored where I want it
# all VPNs setup and a script to set up vpn kill-switch on everthing if wanted
# firefox profile for pentesting/osint/etc. Other browsers smaybe too?
# hackrf stuff
# soapysdr
# drivers for sdrs
# gqrx, satdump, cubicsdr
# dump1090, readsb, tar1090 probably docker
# trunk-recorder (also make tr-swtich work)?
# flipper zero stuff
# binwalk
# radare2
# ghidra :(
# arduino something
# picotool
# avrdude
# all the -utils crap
# rules for proxmark3, hackrf, flipper, etc etc all setup udev rules
# git with my configs already, signing key to gpg on yubikey
# gh cli probably
# tmux + config
# python, go, rust, node probably
# clone a bunch of blugold group/similar repos
# dotfiles and my things
# element/cinny
# slack
# discord
# fish or zsh idk yet. If zsh then ohmyzsh + theme/etc. Fish figure out what jack is doing
# motd obviously
# update scripts
# grub theme? plymouth?
# fail2ban and ssh (probably port 50022 ssh)
# setup my ssh keys
# BRANDING!!!!!
# neofetch/fastfetch configs
# documentation/first-run scripts/walkthroughs
# a checker script
