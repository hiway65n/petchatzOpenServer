# Current status

Last checked against a real call on the first unit: video was acceptable in both directions. Audio from the computer to the device was good. Audio from the device back to the computer was delayed, and still usable.

This is a working on-premises hub. Calls work on the LAN, and from outside the house when the proxy and TURN forwards in [off-lan.md](off-lan.md) are in place. The gaps below are still open.

## Works on the local network

- The device finds the hub, comes online, and stays registered.
- Sign-in, separate Calls, People, Devices, Schedule, Activity, and Settings pages, and choosing which cameras each user can call. A user sees only Calls.
- Help shows the caller guide to everyone. The admin guide is added only while an admin is signed in.
- The heading starts as the name OpenPetChatz. An admin can change the name, show a logo picture, or both, and can change the guest instruction text. That text can place the logo on the printout and in the guest email.
- An admin can delete an account. The signed-in account stays, and at least one admin who can sign in has to remain.
- An admin can create a guest sign-in for one camera, print the username and password, and email those instructions when mail is configured. People then shows the username and when access ends. The password stays on the printout and in the email.
- A daily task can delete guest accounts after their end date. Other accounts are deleted only when an admin does that by hand.
- Activity can be emailed as it happens, either every entry or errors only.
- An admin can filter hub actions by username and by camera name or id. Activity also shows who is signed in, which calls are up, and a line of call counts by day, month, or year.
- Accounts can be turned off or given an end time. An open Calls page for that account is closed.
- An admin can send the watchdog change and the hub address to one camera, or scan the home network and set up the cameras it finds. Picture size is Custom, 480p, or 720p. Custom is the default. A saved 480p or 720p stays selected.
- Settings has one backlight choice for every camera: always on, on during a call or for a few minutes after an active window starts, or only during a call. The hub counts those minutes from the start of each camera's own open window. A camera that connects after that start gets only the time still left.
- Diagnostics, for an admin, reads one camera or every camera: call state, backlight time, the camera messages the hub still has, ping, uptime, wireless, the panel light, the screen on and off commands, and the service log. A long section keeps its newest lines. It can also reboot a camera.
- About on Settings shows this hub's version, compares it with the latest GitHub release, and can start that update. An update keeps settings and drops live calls.
- Camera health, on Settings, can reboot a connected camera whose page is older than the one the hub is serving. The check is off until an admin chooses every 15 minutes, every hour, every 6 hours, or once a day. A camera in a call is left alone.
- Devices shows HD or non-HD after a camera connects. A non-HD camera stays at 320 by 240. An HD camera's sensor sizes are 720p and 1080p.
- Camera off covers the pet screen with Call in progress until that camera is turned back on.
- A non-HD camera has no night-vision control and no infrared light. An HD camera applies its sensor night mode when a call starts. There is no switch and no infrared light, so a dark room stays dark.
- Treats can be turned on for one camera. They stay off until then.
- Scent can be turned on for one camera. It stays off until then. One press runs the fan for about 10 seconds.
- An admin can schedule when each camera can be used, including weekly and one-day windows, and a block inside an open window.
- While nobody is in a call, the camera shows Ready, or Out of service when it is outside an operating window. An admin can replace either with a JPEG. The same two pictures are used on every camera. The panel is 320 by 240, and the picture is drawn at that size because the kiosk window is wider than the panel. With no picture, the text stays.
- Treats and scent are limited per camera over 24 hours. The limit starts at 12 and can be changed. The buttons stay off outside an open window.
- A two-way audio and video call between a desktop browser and the device kiosk. The camera caps its outgoing video at 250, 350, or 450 kbit/s by picture width.
- Two different units on one hub, each with its own name, picture size, frame rate, and microphone processing.
- A local TURN server so the two browsers can exchange media when a direct path is awkward.

## Works from outside the house

- The call page and its web socket, through a reverse proxy such as Zoraxy, or through a Cloudflare Tunnel configured on Settings. See [off-lan.md](off-lan.md). The hub can update a `cloudflared` it did not install, and it leaves only one copy running. The tunnel carries the page only.
- The media relay, by forwarding TURN straight to the hub, or by turning on Metered or Cloudflare TURN on Settings. The proxy does not carry that UDP traffic. Both sides of a call receive the same cloud relay.

## Not done

- A mobile app. The pages already talk to the hub with JSON, which is the shape an app would use.
- Replacing the self-signed certificate with a name people can trust, if the proxy is not already presenting one.
- Hardening the device. Stock SSH and the expired kiosk certificate are left as they were, aside from the watchdog drop-in and the server-name change.

## If you run this yourself

- Keep house-specific addresses, device ids, and passwords out of git. The docs use example names. Live config, certificates, and `hub.db` stay on the hub.
- Rotate any password that was ever typed into a chat, a shell history, or a ticket, and do not copy those values into the docs.
- Review device SSH. An empty root password is acceptable only on a trusted LAN you control.
- Re-read [docs/call-quality.md](call-quality.md) before changing capture or SDP. Advice that no longer matches the code should be updated in the same change.

## Do not "tidy" these without a call test

- The hub TLS listener caps the protocol at TLS 1.2. Chromium 69 on the device fails the handshake otherwise.
- `GET /ping.json` sends `Access-Control-Allow-Origin: *`. The device probes the hub from `https://localhost`, so a missing CORS header looks like "server not present" even when the hub returned 200.
- Device page script has to stay compatible with Chromium 69. No optional chaining, no newer JavaScript syntax.
- Do not put `b=AS` bandwidth lines into the SDP. That was tried. The computer-to-device direction still played, and the device stopped sending its own audio and video. See [docs/call-quality.md](call-quality.md).
- Do not set `jitterBufferTarget` or `playoutDelayHint` to 0 on the computer page. A zero jitter buffer made current Chrome drop the device's media.
- Do not restart `petchatz.service` on the device to pick up a page change. Use `tools/reload_kiosk.py`. See [docs/device.md](device.md).
