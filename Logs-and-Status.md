# Logs and Status

## Log file

```
/var/log/unauthorised_app_removal.log
```

Every check that finds something, every action, every warning and every error is written here. Each line has a time and a level: `INFO`, `WARN` or `ERROR`.

```
2026-12-19 10:12:00  [INFO] === uar-agent 2.1.0 starting (pid 412) ===
2026-12-19 10:12:00  [INFO] Process check: enabled, 5 rule(s)
2026-12-19 10:12:00  [INFO] Process check interval: 2s
2026-12-19 10:12:00  [INFO] Installed-app scan: enabled, 5 rule(s)
2026-12-19 10:12:00  [INFO] DELETE: AnyDesk is installed at /Applications/AnyDesk.app (rule: AnyDesk)
2026-12-19 10:12:00  [INFO] Deleting AnyDesk (bundle: com.philandro.anydesk) at /Applications/AnyDesk.app
2026-12-19 10:12:00  [INFO]   Removed launch item: /Library/LaunchDaemons/com.philandro.anydesk.service.plist
2026-12-19 10:12:01  [INFO]   Deleted app bundle: /Applications/AnyDesk.app
2026-12-19 10:12:01  [INFO]   Deleted: /Users/dan/Library/Application Support/AnyDesk
2026-12-19 10:12:01  [INFO]   Done: AnyDesk
2026-12-19 10:12:01  [INFO]   Showed swiftDialog message to dan
2026-12-19 10:12:01  [INFO] Installed-app scan interval: 3600s
2026-12-19 10:22:01  [INFO] KILL: uTorrent is running from /Users/dan/Downloads/uTorrent.app (rule: uTorrent)
2026-12-19 10:22:03  [INFO]   Killed process(es) 2210 from /Users/dan/Downloads/uTorrent.app
```

Follow it live:

```bash
tail -f /var/log/unauthorised_app_removal.log
```

Useful searches:

```bash
grep -E 'KILL|DELETE|REPORT' /var/log/unauthorised_app_removal.log   # what was found
grep -E 'WARN|ERROR'          /var/log/unauthorised_app_removal.log   # problems
```

Anything the agent writes to standard error goes to `/var/log/unauthorised_app_removal.err.log`. Normally it's empty.

### Rotation

newsyslog rotates both files, compressed:

| File | Rotated at | Copies kept |
|---|---|---|
| `unauthorised_app_removal.log` | 5 MB | 7 |
| `unauthorised_app_removal.err.log` | 1 MB | 3 |

## Unified log

The same lines go to the unified log, with the subsystem `com.mdmmagic.unauthorisedappremoval`:

```bash
log stream --predicate 'subsystem == "com.mdmmagic.unauthorisedappremoval"'
log show   --predicate 'subsystem == "com.mdmmagic.unauthorisedappremoval"' --last 1d
```

This is handy if you already collect the unified log centrally, or for a sysdiagnose.

## Status file

```
/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/status
```

A small snapshot, rewritten after every check:

```
version=2.1.0
last_run=2026-12-19 10:22:03
enabled=true
rules=5
found=AnyDesk, uTorrent
actions=killed: uTorrent; deleted: AnyDesk
```

| Line | Meaning |
|---|---|
| `version` | The agent's version |
| `last_run` | When it was last written |
| `enabled` | The `Enabled` setting |
| `rules` | How many blocklist entries the agent could use |
| `found` | Blocked apps found by the most recent process check and installed-app scan |
| `actions` | What those checks did: `killed: …`, `deleted: …`, `reported: …`, `none`, or `disabled` |

It combines the latest result of each of the two checks, so an app reported by the hourly scan stays listed until the next scan. The folder is readable by root only.

## Jamf extension attribute

`extension_attribute.sh` turns the status file into one value per Mac: `Clean`, the last actions, `Agent not running` or `Not installed`, each with the time of the last check. See [Deploying with Jamf Pro](Deploying-with-Jamf-Pro#5--optional-the-extension-attribute) for setting it up and for smart group examples.

## Messages worth knowing

| Message | Meaning |
|---|---|
| `No configuration found (…); nothing to do` | No settings profile has arrived. See [[Troubleshooting]] |
| `BlockedApplications is empty; nothing to do` | A profile is there, but the blocklist is empty |
| `Agent disabled by preference (Enabled = false)` | Paused from the profile |
| `Preferences changed — reloading` | A new profile arrived; the installed-app scan runs straight away |
| `Unknown Action '…', using 'kill'` | A typo in `Action` |
| `Entry N: BundleIdentifier '…' would match every app — ignored` | An over-broad pattern. See [[Blocking Apps]] |
| `Entry N in BlockedApplications has no Name, BundleIdentifier or TeamIdentifier — skipped` | An empty entry |
| `Refusing to delete …` | A [[Safety]] check stopped a deletion |
| `Could not delete … (check Full Disk Access / App Management for the agent)` | The [[Privacy Profile]] is missing or doesn't match the agent |
| `Message not shown for …` | Notification throttling. See [[User Notifications]] |
