# Cable-free testing with the laptop's Windows hotspot

Use this when the phone and laptop travel together. No VPN client, public tunnel or
router port forwarding is needed. Both devices must use the laptop's own hotspot
network; this is not a remote Internet endpoint.

## Daily startup

From the FreshLifeAI project root:

```powershell
.\scripts\Start-HotspotBackend.ps1
```

The helper enables Windows Mobile hotspot using its existing name/password and
starts the backend. Join that hotspot on the phone, open FreshLife, and use:

```text
http://192.168.137.1:8000
```

The helper disables Windows' automatic hotspot shutoff when no clients are connected
so the address remains available while preparing a test. It prints the current
connected-device count: connect the phone before testing if this is zero. This is
a Windows setting; turn off the hotspot manually when finished, or restore its
power-saving option in Windows Settings.

In the installed app, choose **Connect**, enter the address and **Test & save**.
New builds also include a **Laptop hotspot** preset. The saved address persists;
subsequent photo capture and gallery selection use it without USB forwarding.

Keep this terminal, the laptop and its hotspot running. If Windows turns the hotspot
off or the laptop sleeps, start it again before testing. Windows may require an
active Wi-Fi/Ethernet connection to enable sharing. If Android reports no Internet,
keep the phone connected to the hotspot for local testing.
On Samsung, accept **Stay connected** if prompted. Confirm Wi-Fi still shows the
laptop's hotspot rather than a different saved network.

The address was verified on this laptop's hotspot adapter. It is the laptop-side
gateway of that private network, so moving to another router does not require using
that router's laptop address. If Windows' hotspot subnet is deliberately changed,
update the backend settings, firewall scope and phone address together.

## One-time firewall setup

Already applied on this laptop. On a new laptop, run in an Administrator PowerShell:

```powershell
.\scripts\Set-HotspotFirewall.ps1
```

This allows TCP 8000 only to `192.168.137.1` from `192.168.137.0/24`.
The API binds only `127.0.0.1` and `192.168.137.1`; the web development proxy therefore
continues to work without exposing the API on unrelated laptop interfaces.

The Python entrypoint is `python -m freshlife.local_server`. Configuration keys are
`FRESHLIFE_HOTSPOT_HOST` and `FRESHLIFE_API_PORT`. Do not start a second copy on port
8000 while another API is already running. Repeating the startup command checks both
addresses and reports **already running** when the existing server is FreshLife.
Keep that server's original terminal open. If another service occupies the port or
FreshLife is reachable only on localhost, stop that server in its own terminal and
run the helper again.

## Optional USB or emulator testing

If requests time out after the hotspot turns off or the laptop sleeps, stop the
backend in its original terminal with Ctrl+C, then restore the hotspot and start
the backend again:

```powershell
.\scripts\Enable-Hotspot.ps1 -Restart
.\scripts\Start-HotspotBackend.ps1
```

Reconnect the phone to the hotspot. First open
`http://192.168.137.1:8000/api/v1/health` in its browser; image uploads require this
address to be reachable. Restarting the hotspot briefly disconnects all its clients.

The connection dialog retains **USB / localhost** and **Android emulator** presets.
USB uses `adb reverse tcp:8000 tcp:8000`. The emulator uses `10.0.2.2:8000`.
The current hotspot workflow does not depend on those mappings.

## Verification — 10 December 2026

- Windows hotspot enabled; adapter verified at `192.168.137.1/24`.
- Scoped firewall rule created and its local/remote address filters checked.
- Both loopback and hotspot API health endpoints returned HTTP 200 with the model ready.
- User confirmed the phone connected successfully and both capture and gallery returned reports
  after the USB device was no longer connected.
- 18 backend tests passed, including explicit socket binding and cleanup on partial failure.
- 13 mobile unit/widget tests passed; the Flutter analyzer and Dart format check passed.
- The updated ARM64 Android debug APK built successfully with the hotspot default.
  The already installed phone app is working using its manually saved hotspot URL;
  the newly built APK was not installed because USB had been disconnected.
- Legacy saved USB/emulator defaults migrate to the hotspot once in new builds; later
  explicit user choices remain intact. Existing installed builds can save the hotspot URL manually.

No router settings, hotspot password, unrelated network adapters or public-IP assignment
were changed. No third-party VPN client was installed. A fresh SonarQube scan was not run.
