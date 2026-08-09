# Kasm Kali Firefox Launcher Fix

A small, reversible fix for **Firefox ESR failing to launch in a Kasm Kali workspace whose desktop intentionally runs as `root` while `HOME` and Xauthority are under `/home/kasm-user`**.

## Confirmed symptom

The normal Firefox desktop icon does nothing, and launching from a terminal reports errors such as:

```text
Running Firefox as root in a regular user's session is not supported.
($HOME is /home/kasm-user which is owned by kasm-user.)
```

You may also see this warning:

```text
Sandbox: CanCreateUserNamespace() clone() failure: EPERM
```

The warning alone does not prove this repository is the right fix. Confirm the root/HOME mismatch first.

## What it changes

The installer:

1. Creates a persistent wrapper at `/home/kasm-user/.local/bin/firefox-kasm`.
2. Creates a root-owned Firefox profile at `/home/kasm-user/.mozilla/firefox/root-kasm`.
3. Runs Firefox with `HOME=/root` and `XAUTHORITY=/home/kasm-user/.Xauthority`.
4. Changes only the first `Exec=` line in `/home/kasm-user/Desktop/firefox-esr.desktop`.
5. Saves the original launcher under `/home/kasm-user/.local/share/kasm-backups/`.

It **does not** recursively change ownership of `/home/kasm-user` and does not use unrestricted `xhost +`.

## Install

Inside the affected Kasm Kali terminal:

```bash
git clone https://github.com/LVZFR/kasm-kali-firefox-fix.git
cd kasm-kali-firefox-fix
chmod +x install.sh uninstall.sh
./install.sh
```

The affected workspace normally already runs as root. Otherwise use `sudo ./install.sh`.

Then double-click the existing Firefox desktop icon and verify that a page renders.

## Uninstall

Restore the original launcher while keeping browser data:

```bash
./uninstall.sh
```

Restore the launcher and delete the persistent Firefox profile:

```bash
./uninstall.sh --remove-profile
```

## Custom paths

For non-default images:

```bash
KASM_HOME=/custom/home \
DESKTOP_FILE=/custom/home/Desktop/firefox-esr.desktop \
FIREFOX_BIN=/usr/bin/firefox-esr \
./install.sh
```

## Security note

This workaround is specifically for an intentionally root-run Kasm Kali desktop. Running a web browser as root reduces isolation, and the user-namespace sandbox warning may remain even when Firefox works. A Kasm image designed to run the desktop and browser as an unprivileged account is preferable when your use case permits it.

Use only in systems you own or administer.

## Tested environment

- Kasm Workspaces with Kali Linux desktop
- Firefox ESR
- Desktop process running as `root`
- `HOME=/home/kasm-user`
- `DISPLAY=:1.0`
- Xauthority at `/home/kasm-user/.Xauthority`

## License

MIT
