# Yupoong (sixpanel) Linux

Fedora 44-based kickstart thing for my (Silas) personal use pretty much.
For now it's pretty simple and doesn't work very well but we will see where it goes.

## Architecture
- Based on Fedora 44 Everything (netinst)
- Built using `livemedia-creator` from kickstart
- Kickstart installs minimal stuff then clones eekrats/yupoong-linux to /opt/yupoong, runs ansible-pull
- yupoong-sync.timer reruns the ansible-pull every week
- Once pulled, will create LUKS filesystem all encrypted and unlocked with SSH key on Yubikey

## Layout

- iso/yupoong.ks is the kickstart file where everything is built from
- ansible/ playbook and roles, ansible source of truth
- scripts/ has stuff like yupoong-sync in it. Other scripts that will be in the system
- packages/ has Copr stuff and package manifests (in v0.2+)
- docs/ has documentation stuff

## Building

Need a Fedora host with lorax and KVM.

```bash
sudo dnf install lorax
put build stuff here (just the long livemedia-creator command probably. Ideally gonna wrap in build script)
```

Output: `yupoong-builds/yupoong-0.1/yupoong-0.1.img`
Then convert to VDI for VirtualBox or use dd to put on USB and boot

```bash
qemu-img convert -f raw -O vdi yupoong-0.1.img yupoong-0.1.vdi
```

## Next Things

- v0.2 should have btrfs + snapper fully working, sway + probably waybar + probably kitty desktop, branding, palette stuff
- v0.3 will have full firstrun setup (LUKS, FIDO2, WireGuard setup, SSH + yubikey FIDO2 stuff)
- v0.4 hardware stuff (things for SDR setup, pentesting stuff, etc)
- v1.0 will be fully ready to be used daily, efficiently and effectively

