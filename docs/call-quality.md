# Call quality notes

The device has one usable Cortex-A9. It encodes its camera and decodes the computer's camera in the same Chromium 69 process. An unconstrained call worked in both directions and was late: computer-to-device video was clear but delayed, device-to-computer video was choppy and artifacted, and audio was late both ways with usable quality.

## What the pages do now

The device asks its camera for an ideal size and frame rate saved per camera. A new camera starts at 320×240 and 12 frames per second. An admin can leave the size on Custom or choose 480p (640×480) or 720p (1280×720). A saved 480p or 720p stays selected. A non-HD camera should stay at 320×240 and 12. An HD camera's sensor only offers 1280×720 and 1920×1080, so 720p is the size to try and 1080p is too heavy. Echo cancellation and noise suppression start on, and an admin can turn each one off on its own from the Cameras section. The hub sends those values with the device's hello, and again when they are saved. The device uses them the next time it opens the microphone and camera. A call already in progress keeps the old stream.

The computer still requests a modest camera and caps its outgoing video sender at about 200 kbit/s and 12 fps after the answer is built. That cap is on the computer's outbound sender only. The computer's microphone processing is not part of the per-camera settings.

The camera page caps its own outgoing video after the offer is built, and again when the connection completes. The cap is 250 kbit/s below 640 wide, 350 kbit/s at 640, and 450 kbit/s at 1280. It uses the sender's max bitrate. It does not edit the SDP. Chromium 69 logs `video cap` followed by the bitrate when the cap is accepted.

The device page does not rewrite the SDP. It logs the camera track's `readyState` and `getSettings()`, then every few seconds logs outbound RTP bytes. Those lines show up in `journalctl -u petchatz-hub` as `device log:`.

On the computer page the remote picture is muted (so autoplay is allowed) and the device's audio goes to a separate `<audio autoplay>` element. Both `play()` calls run from the Call button click.

After that change, a real call was: video acceptable both ways, audio to the device good, audio from the device delayed but acceptable.

## Changes that made the device go silent

These are recorded so the next edit does not repeat them.

**SDP `b=AS` on the device offer.** Inserting a bandwidth line into the device's local description was accepted by Chromium 69 (an earlier, more aggressive edit that stripped codecs was not: `setLocalDescription` failed with "Invalid SDP line" and the call hung up). With only `b=AS`, ICE still completed and the computer-to-device direction still played, and the device stopped sending its own audio and video. Do not add that bandwidth line, or a function that inserts it, back into the call page.

**`jitterBufferTarget = 0` and `playoutDelayHint = 0` on the computer.** Those were added to cut delay. Current Chrome then played nothing from the device, while Chromium 69 kept playing the computer's media. Removing the properties was not enough by itself, because the `b=AS` offer was still in place. Both are gone now.

**Hard maximum constraints on the device camera.** `max` width, height, and frame rate, plus a second `applyConstraints` with the same max, were removed. The camera is asked for an ideal size and frame rate (the saved values, or 320×240 at 12 fps until an admin changes them) and can fall back to `{audio: true, video: true}`.

## If the device picture disappears again

1. Refresh the Calls page so it is not running an old script.
2. Reload the kiosk with `tools/reload_kiosk.py` so it is not running an old `device.html`.
3. Place a call and read `device log` lines.
   - No camera track, or `readyState` not `live`: the capture constraints are wrong for this sensor.
   - `bytes sent` stays 0 after ICE is `completed`: the device is not transmitting. Suspect SDP changes before suspecting the computer.
   - Bytes increase and the computer is still black: suspect playback (autoplay, a muted element that is also the only place audio was attached, or a jitter-buffer setting).

Do not turn on the second CPU. Both the HD and non-HD boards identify themselves as an i.MX6 Solo, which has one Cortex-A9. The kernel still lists `cpu@1`, and that core is offline. There is no `cpu1/online` file. The switch is `cpu1/hotplug/target`. Turning it on rebooted a non-HD board. The HD board is the same Solo, so that switch was left off.

## Low light

A non-HD camera uses an OV7690. It has no exposure control and no infrared light, so a dim room stays dim. An HD camera uses an OV5645. Its driver turns on the sensor's night mode and sets exposure when the call starts the stream. There is no hub switch for that, and no infrared light. Night mode cannot make a picture out of a room with no visible light.
