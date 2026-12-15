# Install the hub

Use a small Ubuntu machine that stays on. The first hub was Ubuntu 24.04 with Python 3.12 and the `python3-aiohttp` apt package (3.9.x). The service listens on port 443, so it runs as root. coturn listens on UDP 3478.

On that machine, download release 1.3 and install it:

```bash
wget https://github.com/hiway65n/petchatzOpenServer/archive/refs/tags/v1.3.tar.gz
tar -xzf v1.3.tar.gz
cd petchatzOpenServer-1.3
chmod +x deploy/setup.sh deploy/upgrade.sh
sudo ./deploy/setup.sh 192.168.1.20
```

The archive does not mark those scripts executable. `chmod +x` is required before `./deploy/setup.sh` will run.

Replace `192.168.1.20` with the hub's LAN address. The script installs `python3-aiohttp`, `coturn`, `openssl`, `sshpass`, and an SSH client, writes `/opt/petchatz-hub/`, creates a 10-year self-signed certificate for that IP, generates an admin password and a TURN password, and starts `coturn` and `petchatz-hub`. `sshpass` is what the Devices page uses to sign in to a camera that still has an empty root password.

The admin username defaults to `petchatz`. Set `ADMIN_USER` or `ADMIN_PASS` in the environment before running the script if you want to choose them. If you do not set `ADMIN_PASS`, the script prints a random one once. Store it somewhere outside this repo. The only copies on the hub are `/opt/petchatz-hub/config.json` (mode 600) and the password hash inside `/opt/petchatz-hub/hub.db`.

The script stops if `config.json` is already there, so a second run cannot rotate the live passwords by accident.

## Check

```bash
systemctl status petchatz-hub coturn
python3 -c "import ssl,urllib.request; c=ssl._create_unverified_context(); print(urllib.request.urlopen('https://127.0.0.1/ping.json', context=c).read())"
```

`ping.json` should return `{"status": "ok"}`.

Open `https://<hub-ip>/` from another computer on the LAN and accept the certificate warning. Sign in with the admin account the script printed.

## Update code on a hub that is already installed

`setup.sh` will not overwrite an existing hub. Download release 1.3 again and run its upgrade script:

```bash
wget https://github.com/hiway65n/petchatzOpenServer/archive/refs/tags/v1.3.tar.gz
tar -xzf v1.3.tar.gz
cd petchatzOpenServer-1.3
chmod +x deploy/setup.sh deploy/upgrade.sh
sudo ./deploy/upgrade.sh
```

Set the executable bit the same way as a first install. The upgrade script copied into `/opt/petchatz-hub` is already executable.

On a hub that already has the script, this downloads the same release:

```bash
sudo /opt/petchatz-hub/upgrade.sh
```

That copies the release program files into `/opt/petchatz-hub` and restarts `petchatz-hub`. It leaves `config.json`, `hub.db`, the certificates, `turn.conf`, the tunnel token, the logo, and the idle pictures in place. Restarting the hub drops live calls. It does not reboot a camera. If the camera page changed, reload each kiosk. See [device.md](device.md). People who already have a hub page open should refresh. `PETCHATZ_VERSION` selects another release tag, and `PETCHATZ_ARCHIVE` replaces the download URL.

From a checkout, the same update can still be copied by hand:

```bash
sudo cp hub/server.py hub/device.html hub/login.html hub/calls.html hub/users.html hub/devices.html hub/settings.html hub/schedule.html hub/audit.html hub/diag.html hub/help.html hub/app.css hub/common.js /opt/petchatz-hub/
sudo systemctl restart petchatz-hub
```

## Files the installer creates and git ignores

| File | Purpose |
| --- | --- |
| `/opt/petchatz-hub/config.json` | LAN IP, TURN user, TURN password, first admin, optional `timezone`, the page name, guest instruction text, the public name, tunnel, and relay choices from Settings, and the mail server if one is saved |
| `/opt/petchatz-hub/cert.pem` and `key.pem` | TLS certificate for the hub IP |
| `/opt/petchatz-hub/turn.conf` | coturn config, including the TURN password |
| `/opt/petchatz-hub/hub.db` | Accounts, sessions, camera settings, operating windows, treat and scent counts, the activity log, and call statistics. Mode 600 |
| `/opt/petchatz-hub/screen-ready.jpg` and `screen-closed.jpg` | Optional idle pictures from the Devices page. Missing files mean the camera shows text |
| `/opt/petchatz-hub/logo.img` | Optional logo from Settings. Missing means the page name is text |

`hub/config.example.json` shows the keys only. Do not copy a live `config.json` into git. Leave `timezone` empty to use the hub's own clock. An admin can set a house time zone, such as `America/Chicago`, on the Schedule page. That value is what operating windows use.

Metered, Cloudflare TURN, and a Cloudflare Tunnel are optional and are filled in on the Settings page. The installer does not download `cloudflared`. When a tunnel token is saved, the hub writes `/opt/petchatz-hub/tunnel.token` (mode 600, gitignored). As a service updates `cloudflared.service`, including a copy installed outside this hub. Standalone updates `petchatz-tunnel` and stops the other. Clearing the token or switching back to a web address stops both. The hub then checks that only one `cloudflared` process is running. It does not restart `petchatz.service` on a camera.

## Firewall

On the LAN, callers need TCP 443 to the hub. Media needs UDP 3478 to the hub, and the usual high UDP ports between the two browsers. If a later off-LAN setup forwards ports, forward those on purpose and then change this document. Do not assume the first LAN install is that setup.

## Certificate warning

The first certificate is self-signed. Every new browser has to click through the warning. The device kiosk is already started with `--ignore-certificate-errors`, so it does not prompt. A public name and a trusted certificate are in [off-lan.md](off-lan.md).

The next step is the device, and the watchdog drop-in comes before the server-name edit. See [device.md](device.md).
