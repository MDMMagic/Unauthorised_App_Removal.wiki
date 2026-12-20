# Settings Reference

Preference domain: **`com.mdmmagic.unauthorisedappremoval`**. Deploy as a device-level profile.

| Key | Type | Default | Description |
|---|---|---|---|
| `BlockedApplications` | array | *(empty)* | The blocklist. See [[Blocking Apps]] |
| `Action` | string | `kill` | The default action: `report`, `kill` or `delete`. See [[How It Works]] |
| `Enabled` | boolean | `true` | `false` pauses the agent without uninstalling it |
| `ProcessCheckInterval` | integer | `2` | Seconds between checks of **running** apps. Limited to 1–60 |
| `CheckInterval` | integer | `3600` | Seconds between scans for **installed** apps. Limited to 15–86400 |
| `DeleteUserData` | boolean | `true` | With `delete`, also remove the app's data for every user. See [What delete removes](How-It-Works#delete) |
| `SearchPaths` | array of strings | `/Applications`, `~/Applications` | Folders the installed-app scan looks in. `~` means every user's home |
| `SearchDepth` | integer | `3` | How many folder levels deep to look in each search folder: 1–8 |
| `UseSpotlight` | boolean | `true` | Also use Spotlight to find blocked apps anywhere on the disk |
| `NotifyUser` | boolean | `true` | Show the logged-in user a message when an app is killed or deleted. See [[User Notifications]] |
| `NotificationCooldown` | integer | `3600` | Minimum seconds between messages about the same app |
| `NotificationTitle` | string | `Unauthorised Application` | The message's title |
| `KillMessage` | string | *built in* | Message text when an app is quit. `{apps}` is replaced with the list of apps |
| `DeleteMessage` | string | *built in* | Message text when an app is deleted. `{apps}` is replaced with the list of apps |
| `DialogPath` | string | `/usr/local/bin/dialog` | Path to swiftDialog. If it isn't there, a standard macOS dialog is used instead |

## How values are read

- **Booleans**: a real boolean, or the text `true`, `yes` or `1`, means true. Anything else means false.
- **Integers**: a whole number, or text made only of digits. Anything else is ignored with a warning, and the default is used.
- **Out-of-range intervals** are brought to the nearest limit: `CheckInterval` = `5` becomes `15`; `ProcessCheckInterval` = `500` becomes `60`.
- **`SearchDepth`** outside 1–8 is ignored, and the default of 3 is used.
- **Empty strings** for `DialogPath`, `NotificationTitle`, `KillMessage` and `DeleteMessage` mean "use the default".
- **An empty `SearchPaths`** means the default folders.
- **Unknown keys** are ignored.

Run `uar-agent --print-config` to see the values the agent ends up with. See [[Command Line]].

## Choosing the intervals

| Setting | Lower | Higher |
|---|---|---|
| `ProcessCheckInterval` | Blocked apps are closed sooner after opening | Slightly less work. Rarely worth changing from 2 |
| `CheckInterval` | Installed copies are removed sooner after they appear | Less disk and Spotlight activity |

The hourly default for `CheckInterval` suits most fleets: anything blocked that's actually opened is caught by the process check within seconds anyway. Lower it if you need copies **deleted** soon after they're downloaded, even if nobody opens them.

## Example profile payload

```xml
<key>Action</key>               <string>kill</string>
<key>Enabled</key>              <true/>
<key>ProcessCheckInterval</key> <integer>2</integer>
<key>CheckInterval</key>        <integer>3600</integer>
<key>DeleteUserData</key>       <true/>
<key>NotifyUser</key>           <true/>
<key>NotificationCooldown</key> <integer>3600</integer>
<key>NotificationTitle</key>    <string>Unauthorised Application</string>
<key>SearchPaths</key>
<array>
    <string>/Applications</string>
    <string>~/Applications</string>
</array>
<key>SearchDepth</key>          <integer>3</integer>
<key>UseSpotlight</key>         <true/>
<key>BlockedApplications</key>
<array>
    <dict>
        <key>Name</key>             <string>AnyDesk</string>
        <key>BundleIdentifier</key> <string>com.philandro.anydesk</string>
        <key>Action</key>           <string>delete</string>
    </dict>
</array>
```
