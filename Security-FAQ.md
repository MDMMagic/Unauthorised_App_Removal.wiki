# Security FAQ

Answers for security teams reviewing Unauthorised App Removal before it's approved.

## What does it run as?

A LaunchDaemon running as **root**. It needs root to quit other users' processes, unload system LaunchDaemons and delete apps. Standard users can't signal or stop it, launchd restarts it if it stops, and the [[Privacy Profile]] stops it being switched off in System Settings.

## What privacy access does it need?

Full Disk Access, App Management and App Data, and only for `delete`. They're granted by an MDM profile to the agent alone, identified by its path **and** a code requirement: its bundle identifier, signed with a specific Developer ID team. A modified or re-signed binary doesn't qualify, and no other process shares the access. See [[Privacy Profile]].

## Does it talk to the network?

**No.** The agent makes no network connections: no vendor server, no telemetry, no licence check, no update check. Its settings come from a configuration profile that macOS writes to `/Library/Managed Preferences`, and its results stay on the Mac in a log file, the unified log and a status file. Your MDM collects them only if you set that up, for example with the Jamf extension attribute.

## Could a mistake in the blocklist delete the wrong thing?

The agent is built to make that hard:

- every deletion passes one set of checks. System folders, shared folders, users' home and Library folders, top-level paths and malformed paths are always refused. See [[Safety]]
- a bundle ID pattern that would match every app is ignored
- apps under `/System` are never matched
- data paths built from a bundle ID are only used when the ID is known
- processes are matched by the bundle they run from, never by name

Roll out with `report` first, so you can see what each rule matches before anything changes. See [Rolling out safely](Getting-Started#rolling-out-safely).

## Can a user get around it?

Not easily:

- **renaming the app** doesn't help against a bundle ID or Team ID rule, and a name rule also checks the app's internal name
- **moving the app** to Downloads, the Desktop or another folder doesn't help: running copies are caught wherever they are, and Spotlight finds installed ones
- **running it from a disk image** gets it quit, and the original is deleted
- **quitting the agent** needs root, and launchd restarts it within 2 seconds
- **removing the profile** is blocked when the profile is deployed as non-removable, as the samples are

An administrator on the Mac can, of course, do anything root can, including uninstalling the agent.

## What does it write to disk?

| Path | Contents |
|---|---|
| `/var/log/unauthorised_app_removal.log` | Actions taken, with app names, paths and user names. Rotated, 7 copies of 5 MB |
| `/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/status` | The latest result. Root-only folder |
| `/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/notified` | When each app was last announced, for throttling. Root-only folder |
| `/Library/Application Support/MDMMagic/Icons/` | PNG icons of blocked apps, for the user message. World-readable, so the logged-in user's dialog can show them |

## Does it run any other programs?

Only built-in macOS tools, by absolute path: `/bin/launchctl` (to unload a blocked app's launch items), `/bin/launchctl asuser` with `/usr/bin/sudo -u` (to show the user message in the logged-in user's session), `/usr/bin/mdfind` (Spotlight) and `/usr/bin/osascript` (the fallback dialog). The user message is shown with swiftDialog at `DialogPath`, run as the logged-in user rather than as root. Nothing runs through a shell.

## How is swiftDialog included?

The package includes the swiftDialog installer. When the package is built, swiftDialog's download is checked against a pinned SHA-256 hash and against its developer's Team ID, and the build stops if either doesn't match.

## Is the package signed?

Yes. The agent and the viewer are signed with a Developer ID certificate, with the hardened runtime and a secure timestamp. The installer package is signed and notarised by Apple.
