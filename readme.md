# Mobile Controller — Samsung Frame TV App

A Tizen .NET application for the Samsung Frame TV, built with C# and NUI.

## Environment

- **Mac**: Apple Silicon (M2) — emulator not supported, deploy to real device only
- **TV**: Samsung Frame 65" (QN65LS03DAFXZA), Tizen 8.0
- **IDE**: Visual Studio Code with Tizen Extension
- **SDK**: Tizen 8.0 TV + .NET workload

---

## Prerequisites

- VS Code with Tizen Extension installed
- Tizen Studio installed at `~/tizen-studio`
- `.NET SDK` installed via Tizen Extension Platform
- `sdb` available at `~/.tizen-extension-platform/server/sdktools/data/tools/sdb`
- Samsung Developer account at https://developer.samsung.com
- Samsung certificate created with your TV's DUID

---

## One-Time TV Setup

1. On the TV go to **Apps**, type `12345` on the on-screen keyboard
2. Toggle **Developer Mode ON**
3. Enter your **Mac's IP address** in the Host PC IP field
4. Click OK and **reboot the TV** (unplug from wall for 30 seconds)
5. After reboot, verify Developer Mode is still ON (it can reset)

---

## Deploy Script

The `deploy.sh` script builds, signs, installs, and launches the app in one command.

```bash
./deploy.sh
```

### deploy.sh contents

```bash
#!/bin/bash
cd ~/Desktop/mobile-controller
~/.tizen-extension-platform/server/sdktools/dotnet/dotnet build mobile-controller.sln --no-incremental \
  -p:AuthorPath=/Users/andykatsikapes/SamsungCertificate/frametv-v2/author.p12 \
  -p:AuthorPass=YOURPASSWORD \
  -p:DistributorPath=/Users/andykatsikapes/SamsungCertificate/frametv-v2/distributor.p12 \
  -p:DistributorPass=YOURPASSWORD && \
sdb -s 192.168.4.172:26101 shell 0 killapp org.tizen.frametvapp ; \
sdb -s 192.168.4.172:26101 install bin/Debug/tizen80/org.tizen.frametvapp-1.0.0.tpk && \
sdb -s 192.168.4.172:26101 shell 0 execute org.tizen.frametvapp
```

### Manual deploy commands

```bash
# Build
~/.tizen-extension-platform/server/sdktools/dotnet/dotnet build mobile-controller.sln --no-incremental

# Kill running app
sdb -s 192.168.4.172:26101 shell 0 killapp org.tizen.frametvapp

# Install
sdb -s 192.168.4.172:26101 install bin/Debug/tizen80/org.tizen.frametvapp-1.0.0.tpk

# Launch
sdb -s 192.168.4.172:26101 shell 0 execute org.tizen.frametvapp
```

---

## Certificates

Certificates are stored at:
```
~/SamsungCertificate/frametv-v2/author.p12
~/SamsungCertificate/frametv-v2/distributor.p12
```

### Certificate Requirements

- **Type**: Samsung (not Tizen)
- **Author**: Signed by Samsung VD Author CA
- **Distributor**: Signed by VD DEVELOPER Partner CA Class
- **DUID**: `BDCDAJCBNZ45M` (your TV's Unique Device ID) must be in the distributor cert
- **Privilege level**: Partner

### Verify certificate issuer

```bash
openssl pkcs12 -in ~/SamsungCertificate/frametv-v2/distributor.p12 -nokeys -clcerts 2>/dev/null | openssl x509 -noout -issuer -subject
```

Expected output should show:
```
issuer= /CN=VD DEVELOPER Partner CA Class
```

### Verify TPK is signed with correct certificate

```bash
unzip -p bin/Debug/tizen80/org.tizen.frametvapp-1.0.0.tpk signature1.xml | grep -A2 "X509Certificate"
```

Should show Samsung VD CA, not "Tizen Test CA". If it shows Tizen Test CA, the build tool is ignoring your certificates and you must pass them explicitly via `-p:AuthorPath` and `-p:DistributorPath`.

---

## TV Info

| Field | Value |
|---|---|
| Model | QN65LS03DAFXZA |
| DUID | BDCDAJCBNZ45M |
| Tizen Version | 8.0 |
| IP Address | 192.168.4.172 |
| SDB Port | 26101 |
| CPU Arch | armv7 (32-bit) |

---

## Common Issues

### `error: failed to connect to remote target`
- Developer Mode may have turned off after reboot — go to Apps → type 12345 and verify it's ON
- Power cycle the TV (unplug from wall 30 seconds)
- Run `nc -zv 192.168.4.172 26101` to verify port is open
- Run `sdb kill-server && sdb start-server` then retry

### `install failed[118, -4] Operation not allowed`
- DUID not in distributor certificate — recreate distributor cert with DUID `BDCDAJCBNZ45M`
- Privilege level too low — use Partner, not Public
- API version mismatch — ensure `tizen-manifest.xml` has `api-version="8"`

### `install failed[118, -12] Check certificate error`
- TPK is signed with wrong certificate (Tizen Test CA instead of Samsung VD CA)
- Pass certificates explicitly in the build command using `-p:AuthorPath` and `-p:DistributorPath`
- Uninstalling the app breaks certificate trust — reinstall over the top instead of uninstalling first
- If trust is broken, power cycle the TV and reinstall

### `fatal: server listener cannot bind`
- Another sdb process is running — run `pkill -f sdb` then retry
- Quit VS Code before running sdb commands in Terminal

### `tizen-manifest.xml` XML errors
- Never use `cat >` to create the manifest — use Python to avoid encoding issues:
```bash
python3 -c "
content = '''<?xml version=\"1.0\" encoding=\"utf-8\"?>
<manifest xmlns=\"http://tizen.org/ns/packages\" api-version=\"8\" package=\"org.tizen.frametvapp\" version=\"1.0.0\">
  <profile name=\"tv-samsung\"/>
  <ui-application appid=\"org.tizen.frametvapp\" exec=\"mobile-controller.dll\" type=\"dotnet\" multiple=\"false\" taskmanage=\"true\" nodisplay=\"false\">
    <label>Frame TV App</label>
  </ui-application>
</manifest>'''
with open('tizen-manifest.xml', 'w', encoding='utf-8') as f:
    f.write(content)
"
```

### Emulator won't launch
- M1/M2/M3/M4 Macs cannot run the Tizen TV emulator — it is x86 only
- Deploy directly to the real TV instead

### VS Code `Tizen: Run App` fails but Terminal deploy works
- Use `./deploy.sh` instead of the VS Code Run button
- VS Code may not be picking up the active certificate correctly

---

## Project Structure

```
mobile-controller/
├── Program.cs              # Main application code
├── tizen-manifest.xml      # App manifest (package ID, API version, profile)
├── mobile-controller.csproj # .NET project file (targets tizen80)
├── mobile-controller.sln   # Solution file
├── deploy.sh               # Build, sign, install, and launch script
├── bin/
│   └── Debug/
│       └── tizen80/
│           └── org.tizen.frametvapp-1.0.0.tpk  # Built package
└── obj/                    # Build intermediates
```
