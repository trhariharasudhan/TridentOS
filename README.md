# TridentOS

A **security-first, simple Linux desktop** based on Debian 12 (bookworm), from [Trident](https://trident-tech.vercel.app).
Light enough for older laptops, with safe defaults switched on from the first boot.

![TridentOS wallpaper](docs/wallpaper.jpg)

## What's different from plain Debian

| | TridentOS 0.1 |
|---|---|
| Firewall | **On** at boot (ufw): incoming blocked, outgoing allowed. Gufw included for a simple GUI |
| AppArmor | **On**, with the extra profiles installed |
| Security updates | Installed **automatically** every day (unattended-upgrades) |
| Network services | Nothing listening by default (no SSH, Avahi or printer browsing started) |
| Kernel | Conservative hardening (`/etc/sysctl.d/99-tridentos.conf`): hidden kernel pointers, restricted dmesg/ptrace, no ICMP redirects, SYN cookies… |
| `trident-check` | One command that shows firewall, AppArmor, updates, restart and disk-encryption status in plain words |
| Desktop | XFCE, Firefox ESR, KeePassXC password manager, PipeWire audio, Noto + Tamil fonts |
| Hardware | Common Wi-Fi / GPU firmware included (Intel, Realtek, Atheros) |
| Installer | The Debian installer, from the live session. Choose **encrypted LVM** on laptops |

TridentOS is built entirely from official Debian packages. It does not replace Debian's security work;
it picks safer defaults on top of it.

## Get the ISO

* **Releases**: every `v*` tag publishes `tridentos-0.1-amd64.iso` with its SHA-256 on the
  [Releases page](../../releases).
* **Latest build**: *Actions → Build ISO → latest run → Artifacts → tridentos-iso* (kept 14 days).

Write it to a USB drive with [Rufus](https://rufus.ie) (Windows, "DD image" mode), balenaEtcher, or
`sudo dd if=tridentos-0.1-amd64.iso of=/dev/sdX bs=4M status=progress` on Linux. Boot from the USB:
it starts a live session (user `trident`, no password), and **Install** is in the boot menu.

## Build it yourself

On Debian 12 or Ubuntu with root:

```bash
sudo apt install live-build
sudo lb config
sudo lb build          # 30-60 minutes, needs ~10 GB free
sudo lb clean          # start over
```

How the build is organised:

```
auto/config                         build settings (Debian 12, boot line with AppArmor, installer)
config/package-lists/*.list.chroot  what is installed (desktop, security, system)
config/hooks/normal/9000-...        firewall/AppArmor/updates on, services off, branding
config/includes.chroot/             files copied into the system (sysctl, apt, login screen, trident-check)
brand/                              logo and wallpaper sources
```

## Tests

```bash
tests/check-config.sh   # package lists, scripts, sysctl format, boot line, trident-check runs
shellcheck -s sh auto/* config/hooks/normal/*.hook.chroot
```

CI runs these on every push, builds the full ISO on `main`, and then **boots it in QEMU**
(`tests/boot-test.sh`): the boot must reach the login prompt, with AppArmor, the firewall and automatic
updates started and the TridentOS banner shown. The serial boot log is kept as a CI artifact.

## Status

**v0.1, alpha.** The ISO is built and boot-tested in CI (QEMU). Installing to a disk and real
hardware (Wi-Fi, graphics, sleep) still need hands-on testing. Ideas next: a first-boot welcome app, a graphical
`trident-check`, automatic Timeshift snapshots before upgrades, and Secure Boot notes.

MIT licensed (build configuration and scripts). The packages inside the ISO keep their own Debian licenses.
