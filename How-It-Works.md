# How It Works

The agent, `uar-agent`, runs as a root LaunchDaemon. It runs two checks, each on its own timer, and reads the settings profile again before each one.

---

## The two checks

| | Running-process check | Installed-app scan |
|---|---|---|
| **Looks at** | Every running process, and the `.app` bundle its executable is inside | `.app` bundles in the search folders, and anywhere Spotlight finds them |
| **How often** | `ProcessCheckInterval`: every **2 seconds** by default (1–60) | `CheckInterval`: every **3600 seconds** (1 hour) by default (15–86400) |
| **Cost** | Very low: it just walks the process list | Higher: it reads the disk and asks Spotlight |
| **Acts on** | `report`, `kill` and `delete` rules | `report` and `delete` rules only. `kill` has nothing to do with an app that isn't running |

Because running apps are checked so often, a blocked app is closed within a couple of seconds of being opened, however long `CheckInterval` is.

### Finding running apps

The agent lists every process and reads the path of its executable. If that path is inside an app bundle (`…/Something.app/Contents/…`), the bundle is checked against the blocklist. Helper apps nested inside another app are checked too, as well as the outer app.

Processes are matched **by the bundle they run from**, never by name. A process called `AnyDesk` that doesn't run from inside `AnyDesk.app` isn't touched, and an unrelated process whose command line happens to contain the word isn't either.

### Finding installed apps

The scan looks in each folder in `SearchPaths`, `/Applications` and `~/Applications` by default, down to `SearchDepth` levels (3 by default). `~` means **every user's home folder**. It doesn't look inside app bundles, and it doesn't follow symbolic links.

With `UseSpotlight` on (the default), it also asks Spotlight for each rule's bundle ID and app name, so copies in Downloads, on the Desktop or anywhere else are found. Spotlight can't search by Team ID, so a rule with only a Team ID finds installed copies in the search folders only. Running copies are always caught, wherever they are.

Never included: apps under `/System`, apps inside another app, apps on mounted volumes (`/Volumes/…`), and apps in the Trash.

---

## Actions

| Action | Running blocked app | Installed but not running |
|---|---|---|
| `report` | Logged | Logged |
| `kill` *(default)* | Quit | Left alone |
| `delete` | Quit, then the app and its data removed | The app and its data removed |

Set the default with `Action`, and override it for any app with that entry's `Action`. See [[Blocking Apps]].

### `report`

Logs what it finds and changes nothing:

```
[INFO] REPORT: AnyDesk is running from /Applications/AnyDesk.app (rule: AnyDesk)
[INFO] REPORT: uTorrent is installed at /Users/dan/Downloads/uTorrent.app (rule: uTorrent)
```

Use it first, to see what a rollout would affect.

### `kill`

Every process running from the app's bundle gets `SIGTERM`, the polite request to quit. Any still running 2 seconds later get `SIGKILL`. The app is closed every time it's opened, within one `ProcessCheckInterval`.

The app stays installed. Use `kill` for apps you don't want used but can't, or don't want to, remove: something IT reinstalls, or something you'll allow again later.

### `delete`

In order:

1. The app's processes are quit, as for `kill`.
2. Launchd items that belong to the app are unloaded (`launchctl bootout`) and removed. An item belongs to the app if its file name starts with the app's bundle ID, or if any value in it points inside the app bundle. The agent looks in:
   - `/Library/LaunchDaemons`
   - `/Library/LaunchAgents`
   - `~/Library/LaunchAgents` for every user
3. Privileged helper tools in `/Library/PrivilegedHelperTools` whose names start with the bundle ID are removed.
4. The `.app` bundle is deleted. If this fails, the agent stops here for this app and logs an error. Nothing else is removed.
5. If `DeleteUserData` is on (the default), the app's data is removed. See below.
6. Every path in the entry's `ExtraPaths` is removed.

Every deletion goes through the checks on the [[Safety]] page.

#### App data removed with `DeleteUserData`

For **every user** on the Mac (UID 500 and above), in `~/Library`:

| By app name | By bundle ID (only when the bundle ID is known) |
|---|---|
| `Application Support/<name>` | `Application Support/<id>` |
| `Caches/<name>` | `Caches/<id>` |
| `Logs/<name>` | `Logs/<id>` |
| | `HTTPStorages/<id>` |
| | `Containers/<id>` |
| | `Saved Application State/<id>.savedState` |
| | `Cookies/<id>.binarycookies` |
| | `WebKit/<id>` |
| | `Preferences/<id>.plist` and `Preferences/ByHost/<id>.*.plist` |

And system-wide: `/Library/Application Support/<name>`, `/Library/Caches/<name>`, `/Library/Logs/<name>`, and when the bundle ID is known `/Library/Application Support/<id>`, `/Library/Caches/<id>` and `/Library/Preferences/<id>.plist`.

Paths made from the bundle ID are skipped when an app has no readable bundle ID. A missing ID can never turn `~/Library/Containers/<id>` into `~/Library/Containers`.

Anything else the app leaves behind, such as files in `/opt` or installer receipts, can be listed in `ExtraPaths`. See [[Blocking Apps]].

#### Apps run from a disk image

When an app that should be deleted is running from a mounted disk image (`/Volumes/…`) or from a translocated copy (macOS runs apps opened straight from Downloads from a read-only location), the agent quits it. It can't delete a read-only copy, so the original is deleted by the next installed-app scan.

---

## Picking up profile changes

The settings are read again before every check, so:

- changes affecting **running** apps apply within one `ProcessCheckInterval`, 2 seconds by default
- the **installed-app scan** checks the preference files every 15 seconds while it waits. If they've changed, it logs `Preferences changed — reloading` and scans straight away, rather than waiting out the rest of `CheckInterval`

There's no need to restart or reinstall anything.

## Where the settings come from

The agent uses the first of these that exists:

1. `/Library/Managed Preferences/com.mdmmagic.unauthorisedappremoval.plist`, written by macOS from your configuration profile
2. `/Library/Preferences/com.mdmmagic.unauthorisedappremoval.plist`, a local file, for testing on a Mac without an MDM

They aren't merged. If a profile is installed, the local file is ignored completely.

With no settings, or an empty blocklist, the agent does nothing and logs why.

## Staying running

- The LaunchDaemon has `KeepAlive`, so launchd restarts the agent within 2 seconds if it stops for any reason.
- It runs as root, so standard users can't signal it at all.
- The [[Privacy Profile]] marks it as a managed background item, so it can't be switched off in System Settings.
- `Enabled` = `false` in the profile pauses it without uninstalling. It keeps running but does nothing, and logs `Agent disabled by preference (Enabled = false)`.

On `SIGTERM` (for example at shutdown, or when the package is upgraded) the agent finishes the step it's on, logs `=== uar-agent stopping ===` and exits.
