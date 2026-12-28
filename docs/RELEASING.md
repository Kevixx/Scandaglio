# Releasing & Installing Scandaglio (macOS, iOS & Linux — Zero Cost)

One Git tag on Omarchy triggers [`.github/workflows/release.yml`](../.github/workflows/release.yml) on `macos-latest` to build and publish:

- `Scandaglio-macOS.dmg` — ad-hoc signed Apple Silicon macOS app bundle (`Scandaglio.app`)
- `Scandaglio-iOS-unsigned.ipa` — unsigned iOS bundle ready for SideStore / AltStore
- `apps.json` + `scandaglio_icon_512.png` — auto-generated SideStore / AltStore source feed

## 1. Ship a new release (from Omarchy)

### Optional: Pre-wire Supabase cloud sync in release builds

Add two repository secrets in GitHub (**Settings → Secrets and variables → Actions → Secrets**):
- `SUPABASE_URL` — `https://<project-ref>.supabase.co`
- `SUPABASE_PUBLISHABLE_KEY` — your `sb_publishable_...` key

`.github/workflows/release.yml` injects them via `--dart-define` into both the macOS `.dmg` and iOS `.ipa` builds (zero secrets committed to git).

### Email confirmation landing page (GitHub Pages)

[`.github/workflows/pages.yml`](../.github/workflows/pages.yml) deploys `site/index.html` to `https://kevixx.github.io/Scandaglio/` (bilingual EN/IT *"Email confirmed — open Scandaglio"* page).

1. In GitHub **Settings → Pages → Build and deployment**, set **Source** to **GitHub Actions**.
2. In **Supabase Dashboard → Authentication → URL Configuration**, set **Site URL** to `https://kevixx.github.io/Scandaglio/`.

For local Linux testing on Omarchy, copy `.env.example` to git-ignored `.env` and switch between **local test**, **offline**, and **production Supabase** using `SCANDAGLIO_ENV` or `./scripts/run-dev.sh`:

```bash
./scripts/run-dev.sh local    # isolated env_local/ SQLite (+ optional local Supabase)
./scripts/run-dev.sh prod     # production Supabase project
./scripts/run-dev.sh offline  # isolated env_offline/ SQLite only
```

### Trigger a release build

```bash
git tag v0.2.0
git push origin v0.2.0
```

You can also test a build without creating a GitHub Release via **Actions → Release macOS & iOS → Run workflow**.

---

## 2. Install & update on MacBook

No Homebrew or `gh` required while the repo is public (`update-scandaglio` uses built-in `curl`, or `gh` automatically if installed & signed in for private repos).

One-time setup on MacBook (run in Terminal under your normal macOS user account):

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/Kevixx/Scandaglio/main/scripts/update-scandaglio.sh \
  -o ~/.local/bin/update-scandaglio
chmod +x ~/.local/bin/update-scandaglio
touch ~/.zshrc
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' ~/.zshrc || \
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Whenever you ship a new tag:

```bash
update-scandaglio          # latest release
update-scandaglio v0.2.0   # specific tag
```

Your local SQLite database lives in `~/Library/Application Support/com.scandaglio.scandaglioApp/` (outside `Scandaglio.app`), so updates always preserve your data.

---

## 3. Install & update on iPhone (SideStore + WireGuard or Tailscale)

> **Why SideStore over AltStore?** AltStore requires a Mac/PC running AltServer on the same Wi-Fi network for every update and every 7-day refresh. **SideStore** signs on-device from any Wi-Fi (using **WireGuard**) or even over 5G (using **Tailscale + `tailrpproxy`**).

### One-time setup

1. **Install SideStore on iPhone** (once over USB from MacBook or Omarchy via [iloader.app](https://iloader.app) using the device owner's free Apple ID).
2. **Trust Apple ID & enable Developer Mode** on iPhone:
   - **Settings → General → VPN & Device Management** → trust the Apple ID.
   - **Settings → Privacy & Security → Developer Mode** → On (reboot required).
3. **Configure SideStore Anisette & Client Headers** (avoids Apple `503` / `-20970` / `ADI -45063` errors):
   - **Settings → User Customizations → On-Device Anisette:** **OFF**
   - **Settings → Anisette Servers:** **`#6 jkcoxson`** (`https://mac-ani.jkcoxson.com`), Auto Rotation **OFF**
   - **Settings → User Customizations → Anisette Client Configuration → Raw JSON** (camelCase keys, `Mac OS X;` instead of `macOS;`):
     ```json
     {
       "clientInfo": "<Mac15,7> <Mac OS X;27.0;26A5378j> <com.apple.AuthKit/1 (com.apple.akd/1.0)>",
       "userAgent": "akd/1.0 CFNetwork/808.1.4"
     }
     ```
     Tap **Save Raw JSON**, force-close SideStore, reopen, and sign in with the Apple ID.
4. **Choose a VPN loopback** (so SideStore reaches `10.7.0.1` without a computer):
   - **Option A — WireGuard (recommended for friends/testers, works on any Wi-Fi anywhere, zero server needed):**
     1. Install **WireGuard** from the iOS App Store.
     2. In **SideStore → Settings → User Customizations → EMProxy & WireGuard**: turn **EMProxy (WireGuard) Server** **ON**, tap **Export WireGuard Config**, and import `SideStore.conf` into **WireGuard**.
     3. In **SideStore → Settings → Connection Config**: **Use Local VPN = OFF**, **Device IP = `10.7.0.1`**.
     4. Force-close SideStore, toggle the **SideStore** tunnel **ON** in WireGuard (while on Wi-Fi), and reopen SideStore (`Reachable: Yes`).
   - **Option B — Tailscale + `tailrpproxy` (for your own devices — works on Wi-Fi and 5G without switching VPNs):**
     ```bash
     docker run -d --name tailrpproxy --restart unless-stopped \
       -e RPPROXY_TRANSPORT=tsnet \
       -e TS_AUTHKEY=<your-tailscale-reusable-auth-key> \
       -v tailrpproxy-state:/var/lib/tailrpproxy \
       ghcr.io/eseiker/tailrpproxy:latest
     ```
     Approve the advertised **`10.7.0.1/32`** subnet route in the Tailscale admin console, and in SideStore set **Use Local VPN = OFF**, **EMProxy (WireGuard) Server = OFF**, and **Device IP = `10.7.0.1`**.
5. **Add the Scandaglio source in SideStore** (**Sources → `+`**):
   - **If `Kevixx/Scandaglio` is public:** add
     ```text
     https://github.com/Kevixx/Scandaglio/releases/latest/download/apps.json
     ```
   - **If `Kevixx/Scandaglio` is private:** run once on Omarchy after each tag:
     ```bash
     ./scripts/sync-sidestore-feed.sh
     tailscale serve --bg ~/app-store
     ```
     Then add `https://<your-omarchy>.<your-tailnet>.ts.net/apps.json` in SideStore.
6. **Install Scandaglio** from your newly added source in SideStore.

### Automatic 7-day certificate renewal (iOS Shortcuts)

1. In iPhone **Shortcuts**, create a shortcut: *(WireGuard users: **Set VPN → Connect SideStore** → **Wait 3s** →)* **SideStore → Refresh All Apps** *(→ **Set VPN → Disconnect SideStore**)*.
2. Long-press the shortcut → **Details → Privacy** → enable **Allow Running When Locked**.
3. Go to **Automation → `+` → Time of Day** (e.g., 3:00 AM daily or every 2 days) → **Run Immediately**, turn off **Notify When Run**, and select your shortcut.

### Updating to a new version

Connect **WireGuard** (on Wi-Fi) or **Tailscale** → open **SideStore** → pull down to refresh → tap **Update** on **Scandaglio**. Never uninstall first, or iOS deletes the app's local SQLite database.

---

## 4. Install & update on Linux (Omarchy)

Build a native Linux release and install the bundle, icons, terminal command (`scandaglio`), and app launcher entry (`Super + Space`) under `~/.local/`:

```bash
./scripts/install-linux.sh          # prod release (reads .env)
./scripts/install-linux.sh local    # local-env release
./scripts/install-linux.sh offline  # offline-only release
./scripts/install-linux.sh --uninstall
```

Your local SQLite database lives in `~/.local/share/com.scandaglio.scandaglio_app/` (outside `~/.local/opt/scandaglio/`), so re-running `./scripts/install-linux.sh` (or running `update-scandaglio` from any directory) preserves all data.

---

## 5. Uninstall / Remove Scandaglio

### Linux (Omarchy)

Remove the installed app, terminal symlink, icons, and launcher entry (keeps your local SQLite database and preferences):

```bash
./scripts/install-linux.sh --uninstall
```

If you no longer have the repo cloned, remove the files manually:

```bash
rm -rf ~/.local/opt/scandaglio \
  ~/.local/bin/scandaglio \
  ~/.local/bin/update-scandaglio \
  ~/.local/share/applications/com.scandaglio.scandaglio_app.desktop \
  ~/.local/share/icons/hicolor/512x512/apps/scandaglio.png \
  ~/.local/share/icons/hicolor/scalable/apps/scandaglio.svg
update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

To **also delete** all local SQLite data and preferences on this machine:

```bash
rm -rf ~/.local/share/com.scandaglio.scandaglio_app
```

### macOS (MacBook)

Remove the app and updater script (keeps your local SQLite database and preferences):

```bash
rm -rf /Applications/Scandaglio.app ~/Applications/Scandaglio.app ~/.local/bin/update-scandaglio
```

To **also delete** all local SQLite data and preferences on this Mac:

```bash
rm -rf ~/Library/Application\ Support/com.scandaglio.scandaglioApp
```

### iOS (iPhone)

1. Long-press **Scandaglio** on the Home Screen → **Remove App → Delete App** (deletes both the app and its local SQLite database; any cloud-synced data remains in your Supabase account).
2. *(Optional)* Remove the Scandaglio feed under **SideStore → Sources**, and if you no longer use SideStore on Omarchy, remove the proxy container:
   ```bash
   sudo docker rm -f tailrpproxy
   ```

---

## 6. Regenerating App Icons

If you edit `apps/scandaglio_app/assets/images/scandaglio_logo.svg`, regenerate all macOS, iOS, and SideStore PNG icons with:

```bash
./scripts/generate-icons.sh
```
