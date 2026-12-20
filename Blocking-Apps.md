# Blocking Apps

The blocklist is the `BlockedApplications` array in the settings profile. Each entry describes one app.

## Entry keys

| Key | Example | Notes |
|---|---|---|
| `Name` | `AnyDesk` | The app's file name without `.app`. Not case-sensitive. Also matches the app's own `CFBundleName`, so a renamed copy can still match. A trailing `.app` is ignored |
| `BundleIdentifier` | `com.philandro.anydesk` or `com.teamviewer.*` | An exact bundle ID, or a pattern with `*` and `?`. Case-sensitive |
| `TeamIdentifier` | `JWBJ5GXYC3` | A developer's Team ID. Blocks **everything** that developer signs, whatever the app is called |
| `Action` | `delete` | `report`, `kill` or `delete` for this app. Leave it out to use the default `Action` |
| `ExtraPaths` | `/opt/cisco` | Extra files or folders to remove with `delete`. `~` means every user's home, and `*` wildcards work |

Each entry needs at least one of `Name`, `BundleIdentifier` or `TeamIdentifier`. An app matches the entry if **any** of them match.

An entry can also be a plain string, which is treated as a `Name`:

```xml
<key>BlockedApplications</key>
<array>
    <string>AnyDesk</string>
    <string>uTorrent</string>
</array>
```

## Choosing how to match

| Match by | Pros | Cons |
|---|---|---|
| **Bundle ID** | Survives renaming the app. Wildcards cover a vendor's whole family (`com.teamviewer.*`) | Needs the app's real bundle ID |
| **Team ID** | Covers every app from that developer, current and future, under any name | Too broad for developers who also make apps you allow. Installed copies are only found in the search folders (Spotlight can't search by Team ID) |
| **Name** | Easy to write | Renaming `AnyDesk.app` to `Notes2.app` defeats it, unless the app's internal name still matches |

Use **bundle ID** wherever you can, with a `Name` alongside so the log and the user message read well.

## Finding an app's bundle ID and Team ID

On a Mac with the app installed:

```bash
defaults read /Applications/AnyDesk.app/Contents/Info CFBundleIdentifier
codesign -dv /Applications/AnyDesk.app 2>&1 | grep TeamIdentifier
```

Or, for something that's running:

```bash
osascript -e 'id of app "AnyDesk"'
```

## Matching rules in detail

- Entries are checked in order, and the **first** entry that matches decides the action. Put specific entries (with their own `Action`) above broad ones such as a Team ID.
- A `BundleIdentifier` pattern made only of `*`, `?` and `.` would match every app, so it's ignored and a warning is logged:
  `Entry 2: BundleIdentifier '*' would match every app — ignored`
- An entry with no identifiers is skipped, with a warning.
- An unknown `Action` falls back to the default action, with a warning.
- Apps under `/System` are never matched.
- An app with no readable bundle ID can't match a `BundleIdentifier` rule. It can still match by `Name` or `TeamIdentifier`.
- `Action` also accepts `audit` and `monitor` (for `report`), `quit` and `terminate` (for `kill`), and `remove` (for `delete`).

Run `uar-agent --print-config` to see how the agent has read your list, including any warnings. See [[Command Line]].

## `ExtraPaths`

`ExtraPaths` is for things an app installs outside the usual places, removed with `delete` only:

```xml
<key>ExtraPaths</key>
<array>
    <string>/opt/cisco</string>
    <string>/Library/Application Support/Cisco</string>
    <string>/private/var/db/receipts/com.cisco.*</string>
    <string>~/Library/Application Support/Cisco</string>
</array>
```

- `~` expands to **every** user's home folder.
- `*`, `?` and `[…]` wildcards are expanded. Each match is removed.
- Each path still goes through the [[Safety]] checks. A path that's protected, such as `/opt` on its own, is refused and logged as `WARN`.

## Examples

### Remote-access tools: delete

```xml
<dict>
    <key>Name</key>             <string>AnyDesk</string>
    <key>BundleIdentifier</key> <string>com.philandro.anydesk</string>
    <key>Action</key>           <string>delete</string>
</dict>
<dict>
    <key>Name</key>             <string>TeamViewer</string>
    <key>BundleIdentifier</key> <string>com.teamviewer.*</string>
    <key>Action</key>           <string>delete</string>
</dict>
```

### Torrent clients: kill, using the default action

```xml
<dict>
    <key>Name</key>             <string>uTorrent</string>
    <key>BundleIdentifier</key> <string>com.bittorrent.uTorrent</string>
</dict>
<dict>
    <key>Name</key>             <string>BitTorrent</string>
</dict>
```

### An app you're about to retire: report first

```xml
<dict>
    <key>Name</key>   <string>Cisco Secure Client</string>
    <key>Action</key> <string>report</string>
    <key>ExtraPaths</key>
    <array>
        <string>/opt/cisco</string>
        <string>/Library/Application Support/Cisco</string>
        <string>/private/var/db/receipts/com.cisco.*</string>
    </array>
</dict>
```

When you're ready, change its `Action` to `delete`. The `ExtraPaths` are already in place.

### Everything from one developer

```xml
<dict>
    <key>TeamIdentifier</key> <string>JWBJ5GXYC3</string>
    <key>Action</key>         <string>kill</string>
</dict>
```

In the log and in user messages, an entry with no `Name` or `BundleIdentifier` is shown as `Team JWBJ5GXYC3`.
