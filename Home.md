# Unauthorised App Removal

A macOS agent that finds apps your policy doesn't allow and **reports, quits or deletes** them. It runs all the time as a LaunchDaemon, and you control it entirely from your MDM with a configuration profile. There's no console, no server and no per-Mac setup.

You decide:

- **which apps are blocked**: by app name, bundle identifier (wildcards allowed) or developer Team ID
- **what happens to them**: `report`, `kill` or `delete`, as a default with optional per-app overrides
- **how often it looks**: a fast check of running apps (every 2 seconds by default) and a slower scan for installed copies (every hour by default)

Push a new profile and the agent applies it within seconds. Nothing needs reinstalling.

---

## Highlights

| | |
|---|---|
| **Managed from your MDM** | One configuration profile for the domain `com.mdmmagic.unauthorisedappremoval`. Works with Jamf Pro (custom schema form), Microsoft Intune (preference file) and any MDM that can deploy a custom profile |
| **Three actions** | `report` logs only, `kill` quits the app whenever it's opened, `delete` quits it and removes the app with its launch items, helpers and data |
| **Hard to get around** | Match by bundle ID or Team ID so renaming `AnyDesk.app` to `Notes2.app` doesn't help. Finds copies in Downloads or on the Desktop with Spotlight. Kills apps run from a disk image, then deletes the original |
| **Quick** | Running apps are checked every 2 seconds by default, so a blocked app is closed moments after it opens |
| **Cleans up properly** | `delete` removes LaunchDaemons, LaunchAgents and privileged helpers that belong to the app, and its caches, preferences, containers and saved state **for every user on the Mac** |
| **Safe by design** | Every deletion passes one set of checks. System folders, shared folders and users' home and Library folders are never deleted. See [[Safety]] |
| **Tells the user** | A clear message, with the app's icon, when something is quit or removed. Throttled so people who keep relaunching aren't flooded. See [[User Notifications]] |
| **Reports back** | A log file, the unified log, a status file, and a Jamf extension attribute for smart groups. See [[Logs and Status]] |
| **Menu-bar viewer** | Shows the person at the Mac which apps are blocked and why. See [[Menu Bar Viewer]] |
| **Privacy access for the agent only** | The privacy profile grants Full Disk Access and App Management to the signed agent alone, not to every root script on the Mac. See [[Privacy Profile]] |
| **Native and signed** | A universal Swift binary, signed with a Developer ID, hardened runtime, notarised package |

---

## How it fits together

```
 MDM ──► configuration profile ──► /Library/Managed Preferences/com.mdmmagic.unauthorisedappremoval.plist
                                                │ read before every check
 launchd ──► uar-agent --daemon ────────────────┘
                 │
                 ├─ every ProcessCheckInterval (2 s)  → running apps   → report · kill · delete
                 └─ every CheckInterval (3600 s)      → installed apps → report · delete
```

See [[How It Works]] for the detail.

---

## Where to start

| Page | What's on it |
|---|---|
| **[[Getting Started]]** | Requirements, what the package installs, and the deployment order |
| **[[Deploying with Jamf Pro]]** | Package, custom schema, privacy profile, policy and extension attribute |
| **[[Deploying with Microsoft Intune]]** | Preference file, custom profile and PKG app |
| **[[Deploying with Other MDMs]]** | Using the ready-made `.mobileconfig` |
| **[[Privacy Profile]]** | Full Disk Access, App Management and the managed background item |
| **[[How It Works]]** | The two checks, timing, and exactly what each action does |
| **[[Blocking Apps]]** | Writing `BlockedApplications` entries, finding bundle and Team IDs, examples |
| **[[Settings Reference]]** | Every key in the profile, with types, defaults and limits |
| **[[User Notifications]]** | The message users see, customising it, and throttling |
| **[[Menu Bar Viewer]]** | The menu-bar app that shows the pushed configuration |
| **[[Safety]]** | What the agent will never delete |
| **[[Logs and Status]]** | Log files, the unified log, the status file and the extension attribute |
| **[[Command Line]]** | `uar-agent` options for testing and one-off checks |
| **[[Troubleshooting]]** | Common problems and how to diagnose them |
| **[[Uninstalling]]** | Removing the agent cleanly |
| **[[Upgrading]]** | Moving from the 1.x script or the 2.0 shell agent |
| **[[Security FAQ]]** | Answers for security teams approving the agent |
| **[[Support]]** | How to get help |
