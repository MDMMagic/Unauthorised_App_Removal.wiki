# Troubleshooting

Start with these three commands on the Mac:

```bash
UAR="/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent"
sudo "$UAR" --print-config                                                     # what the agent thinks it should do
sudo launchctl print system/com.mdmmagic.unauthorisedappremoval | head -20     # is it running?
tail -50 /var/log/unauthorised_app_removal.log                                 # what it has done
```

---

## Common problems

| Symptom | Likely cause and fix |
|---|---|
| **`--print-config` shows `Preferences file : <none found>`** | The settings profile hasn't arrived, or was deployed at user level. It must be a **device-level** profile for the domain `com.mdmmagic.unauthorisedappremoval`. Check with `sudo profiles show -type configuration` |
| **The profile is installed, but the rules don't match what you set** | Check the domain is spelt exactly `com.mdmmagic.unauthorisedappremoval`. In Jamf, check the custom schema form was saved with your entries. A local file in `/Library/Preferences` is ignored when a profile is installed |
| **A blocked app keeps running** | Its action is `report`, or the rule doesn't match. Compare the app's real bundle ID with the rule (see [[Blocking Apps]]): bundle IDs are case-sensitive. Name rules don't match a renamed app whose internal name differs |
| **A blocked app is quit, but reopens and is quit again** | Expected with `kill`: it's quit each time it's opened. Use `delete` to remove it |
| **An installed (not running) app isn't deleted** | The installed-app scan runs every `CheckInterval` seconds (an hour by default). Run `sudo "$UAR" --once` to scan now. Check it's inside `SearchPaths` within `SearchDepth` levels, or that Spotlight indexes that volume. Rules with only a Team ID aren't found by Spotlight |
| **`Could not delete … (check Full Disk Access / App Management for the agent)`** | The [[Privacy Profile]] is missing, or its Team ID doesn't match the agent's signature. Check both. See [Privacy Profile](Privacy-Profile#scoped-to-the-signed-agent) |
| **`Refusing to delete …`** | A [[Safety]] check stopped it, usually an `ExtraPaths` entry that's too broad, such as `/opt`. Make the path more specific |
| **Nothing is shown to the user** | `NotifyUser` is off; the cooldown for that app hasn't passed; another message is still on screen; or nobody was logged in. The log says which. See [[User Notifications]] |
| **A plain macOS dialog appears instead of swiftDialog** | swiftDialog isn't at `DialogPath`. Check `/usr/local/bin/dialog` exists, or reinstall the package |
| **`Agent not running` in the extension attribute** | The LaunchDaemon isn't loaded. Reinstall the package, or run `sudo launchctl bootstrap system /Library/LaunchDaemons/com.mdmmagic.unauthorisedappremoval.plist` |
| **`Not installed` in the extension attribute** | The package hasn't run on that Mac yet, so there's no status file |
| **macOS shows "Background Items Added"** | The privacy profile wasn't installed before the package. It does no harm; deploy the profile and it becomes managed |
| **The menu-bar icon doesn't appear** | The viewer needs macOS 27.2 or later. Otherwise, check the LaunchAgent: `launchctl print gui/$(id -u)/com.mdmmagic.unauthorisedappremoval.viewer` |
| **The viewer shows *No configuration pushed*** | Same as `<none found>` above: the settings profile isn't there |
| **Warnings in the viewer or in `--print-config`** | A setting the agent can't use. The warning names the entry. See [[Blocking Apps]] |
| **A new profile didn't seem to apply** | Running apps pick it up within `ProcessCheckInterval` (2 seconds); the installed-app scan within 15 seconds. Check the log for `Preferences changed — reloading` |

---

## Seeing exactly what happens

Switch the Mac to `report`, or use a test Mac, then:

```bash
sudo "$UAR" --once
```

`--once` runs both checks immediately and prints every log line to the terminal. With `report` nothing is changed, so you can see what each rule matches.

For a live view while you open an app:

```bash
tail -f /var/log/unauthorised_app_removal.log
```

## Information for support

If you contact [[Support]], include:

- the output of `uar-agent --version` and your macOS version
- the output of `--print-config`
- the relevant part of `/var/log/unauthorised_app_removal.log`
- which MDM you use

The log contains user names and file paths. Check it before sending.
