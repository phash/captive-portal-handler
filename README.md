# captive-portal-handler

A NetworkManager dispatcher script that automatically handles captive portal WiFi networks on Linux.

## The Problem

On many Linux systems (especially Arch-based distros like CachyOS), connecting to public WiFi with a captive portal (hotel, café, train, airport) often fails silently — the login page never appears, and you're stuck offline.

Common causes:

- **VPN (WireGuard)** routes all traffic through the tunnel, so the portal can never intercept and redirect your HTTP requests
- **Docker** injects hundreds of iptables/nftables rules (bridges, NAT, port forwarding) that can swallow the portal's HTTP redirect
- **Hardcoded DNS** (e.g. `8.8.8.8`) bypasses the portal's DNS hijacking, so the redirect never reaches your browser

## How It Works

```
Connect to WiFi "Starbucks"
        │
        ▼
  Trusted network? ── yes ──▶ do nothing
        │ no
        ▼
  Save state (WireGuard=on, Docker=on)
  Disable WireGuard + stop Docker
        │
        ▼
  NetworkManager checks connectivity
        │
   ┌────┴────┐
   ▼         ▼
 PORTAL     FULL (no portal)
   │         │
   ▼         ▼
 Browser    Restore WireGuard + Docker
 opens      (false alarm, nothing to do)
   │
   ▼
 Accept terms
   │
   ▼
 NetworkManager detects: FULL
   │
   ▼
 Restore WireGuard + Docker
```

Only services that were actually running before get restored. If WireGuard was off, it stays off. If Docker wasn't running, it won't be started.

## Requirements

- Linux with **NetworkManager**
- **systemd** (for `systemctl`, `logger`, `loginctl`)
- Optional: WireGuard (managed via NetworkManager), Docker
- Tested on: CachyOS (Arch-based), KDE Plasma / Wayland

Should work on any distro using NetworkManager (Ubuntu, Fedora, Debian, Arch, etc.).

## Install

```bash
git clone https://github.com/phash/captive-portal-handler.git
cd captive-portal-handler
sudo bash install.sh
```

That's it. The script is now active.

## Configuration

Edit `/etc/NetworkManager/dispatcher.d/90-captive-portal` and add your home/work WiFi SSIDs to skip captive portal handling on trusted networks:

```bash
TRUSTED_SSIDS=("my-home-wifi" "office-5g")
```

## Logs

Watch it in action:

```bash
journalctl -t captive-portal -f
```

## Quick Workaround (Without This Script)

If you're stuck behind a captive portal right now, open one of these in your browser:

- `http://neverssl.com`
- `http://captive.apple.com`
- `http://detectportal.firefox.com`

These are plain HTTP sites that trigger the portal redirect.

## Uninstall

```bash
sudo rm /etc/NetworkManager/dispatcher.d/90-captive-portal
```

## Support

If this saved you from WiFi frustration:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/phash)

## License

MIT
