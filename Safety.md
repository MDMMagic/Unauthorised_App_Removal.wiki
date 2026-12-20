# Safety

The agent deletes things as root, so every deletion (app bundles, launch items, helpers, app data and `ExtraPaths`) goes through one set of checks first. A path that fails any of them is **not deleted**, and a warning is logged:

```
[WARN]   Refusing to delete protected path: /Library/Application Support
```

## Never deleted

**System locations**, and anything inside them:

- `/System`, `/bin`, `/sbin`
- `/usr/bin`, `/usr/sbin`, `/usr/lib`, `/usr/libexec`, `/usr/share`

**Shared folders** themselves. Their contents can be removed, but never the folder as a whole:

| | |
|---|---|
| `/` | `/Applications`, `/Applications/Utilities` |
| `/Library` | `/Library/Application Support`, `/Library/Caches`, `/Library/Logs`, `/Library/Preferences` |
| `/Library/LaunchAgents`, `/Library/LaunchDaemons` | `/Library/PrivilegedHelperTools`, `/Library/Managed Preferences` |
| `/Users`, `/Users/Shared` | `/usr`, `/usr/local`, `/usr/local/bin`, `/opt` |
| `/etc`, `/var`, `/tmp` | `/private`, `/private/etc`, `/private/tmp`, `/private/var`, `/private/var/db`, `/private/var/db/receipts` |

**Users' folders**:

- any home folder (`/Users/<name>`)
- `~/Library` and `~/Applications`
- any folder directly inside `~/Library`, such as `~/Library/Containers` or `~/Library/Application Support`
- `~/Library/Preferences/ByHost`

**Suspicious paths**, the usual sign of a bug or an empty value:

- a relative path
- a path containing `//`, `/./` or `/../`, or ending in `/`, `/.` or `/..`
- a path still containing `*` (wildcards in `ExtraPaths` are expanded first, so this only catches a pattern that couldn't be expanded)

**Top-level paths** such as `/foo`.

## Other safeguards

- **No bundle ID, no bundle-ID paths.** If an app's bundle ID can't be read, the data paths built from it are skipped. An app without an ID can't turn `~/Library/Containers/<id>` into `~/Library/Containers`. Version 1 of the script had exactly this bug; see [[Upgrading]].
- **Over-broad patterns are ignored.** A `BundleIdentifier` of `*`, `*.*` or similar would match every app, so it's ignored with a warning.
- **System apps are never matched**, whatever the blocklist says.
- **Processes are matched by the bundle they run from**, not by name, so unrelated processes are never quit.
- **Symbolic links aren't followed** when scanning folders, and a link is deleted as a link, not by deleting what it points to.
- **If the app itself can't be deleted, nothing else is.** Data and extra paths are only removed after the bundle has gone.

## Test before you delete

Start with `report`, then `kill`, and move apps to `delete` one at a time. See [Rolling out safely](Getting-Started#rolling-out-safely). Run `uar-agent --print-config` after changing the blocklist, and `--once` on a test Mac to see exactly what would happen. See [[Command Line]].
