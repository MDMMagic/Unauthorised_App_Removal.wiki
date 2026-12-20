# Upgrading

## From 2.0 (the shell agent)

Deploy the 2.1 package over the top. Your settings profile, smart groups and extension attribute keep working: the settings, log lines, status file and extension attribute output are the same.

**Replace the privacy profile.** The 2.0 privacy profile granted Full Disk Access and App Management to `/bin/bash`, which meant **every** bash script running as root shared that access. The 2.1 profile grants it to the signed `uar-agent` binary only. Deploy the new one, then remove the old one.

### What's new in 2.1

- **A native, signed Swift binary** instead of a bash script, so the privacy profile can name the agent alone. See [[Privacy Profile]].
- **Two checks on their own timers.** Running apps are checked every 2 seconds (`ProcessCheckInterval`), so blocked apps are closed almost as soon as they open. The slower installed-app scan defaults to once an hour (`CheckInterval`). See [[How It Works]].
- **The [[Menu Bar Viewer]]**, showing users what's blocked.
- **swiftDialog is included** in the package, and messages show the blocked app's icon. See [[User Notifications]].
- **One message at a time.** No new message appears while one is still on screen. The apps in it are announced at a later check instead, without using up their cooldown.
- **More reliable clean-up.** Launchd items are matched by reading the plist, so paths with characters that XML escapes are found too.
- **Less overhead.** Team IDs, processes and plists are read natively, rather than running `codesign`, `ps` and `PlistBuddy` on every check.
- **Unified logging**, with the subsystem `com.mdmmagic.unauthorisedappremoval`. See [[Logs and Status]].

> In 2.0, `CheckInterval` controlled everything, and the Jamf custom schema still starts it at 300 seconds. In 2.1 it only controls the installed-app scan; running apps are checked every 2 seconds whatever it's set to. Profiles that set 300 keep working; the scan just runs more often than the 2.1 default.

## From 1.x (the one-shot script)

Version 1 was a single script run from a policy, with the blocklist edited inside the script. Moving to 2.x:

1. Build a settings profile from your old `UNAUTHORISED_APPS` list. Each name becomes a `BlockedApplications` entry; add bundle IDs where you can. Your old per-app extra paths become `ExtraPaths`. See [[Blocking Apps]].
2. Deploy the privacy profile and the package.
3. Remove the old policy and script.

What's different:

- **Configuration** comes from a profile, not from editing the script.
- **`report` and `kill`** join `delete`, settable per app.
- **It runs all the time**, rather than once per MDM check-in.
- **Every user's data** is cleaned. Version 1 ran as root, so `$HOME` was `/var/root` and users' real data was never reached.
- **Apps are matched** by bundle ID (with wildcards) and Team ID, and found outside `/Applications`.

Bugs fixed from version 1:

- When an app's bundle ID couldn't be read, paths such as `~/Library/Application Support/<id>` collapsed to the whole `Application Support` folder, **and it was deleted**. The same applied to `Containers`, `Caches` and `WebKit`. See [[Safety]] for how this is prevented now.
- The script used `declare -A`, which macOS's bash 3.2 doesn't support, so it failed at startup.
- `pkill -f <name>` could kill unrelated processes whose command line contained the name. Processes are now matched by the bundle they run from.
