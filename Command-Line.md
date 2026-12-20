# Command Line

The agent is at:

```
/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent
```

It must run as root. All examples assume:

```bash
UAR="/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent"
```

## Options

| Command | What it does |
|---|---|
| `sudo "$UAR" --print-config` | Shows the settings the agent will use, then exits. Changes nothing |
| `sudo "$UAR" --once` | Runs one process check and one installed-app scan straight away, applying the configured actions, then exits. Running it with no option does the same |
| `sudo "$UAR" --daemon` | Runs forever. This is what the LaunchDaemon runs; you don't normally need it |
| `"$UAR" --version` | Prints the version |
| `"$UAR" --help` | Prints a short usage summary |

`--once` really does act: with `kill` or `delete` rules it quits and deletes apps. Use `report` on the Mac first if you only want to see what would happen. `--once` prints its log lines to the terminal as well as to the log file, so you can see the result straight away.

## `--print-config`

```
uar-agent 2.1.0
Preferences file : /Library/Managed Preferences/com.mdmmagic.unauthorisedappremoval.plist
Enabled          : true
Action (default) : kill
CheckInterval    : 3600s (installed-app scan)
ProcessCheckInterval: 2s (running-process check)
DeleteUserData   : true
NotifyUser       : true (cooldown 3600s, dialog /usr/local/bin/dialog)
UseSpotlight     : true
SearchDepth      : 3
SearchPaths      : /Applications ~/Applications (default)
Blocked applications: 3
  - AnyDesk                  bundle=com.philandro.anydesk        team=-            action=delete
  - TeamViewer               bundle=com.teamviewer.*             team=-            action=delete
  - uTorrent                 bundle=com.bittorrent.uTorrent      team=-            action=kill
```

Check:

- **Preferences file** is the managed preferences path. `<none found>` means no profile has arrived
- every app you expect is listed, with the action you expect
- any warnings printed above the summary, such as an unknown action or an ignored pattern

## Managing the daemon

```bash
sudo launchctl print system/com.mdmmagic.unauthorisedappremoval | head -20   # state, PID, last exit
sudo launchctl kickstart -k system/com.mdmmagic.unauthorisedappremoval       # restart it
```

To pause enforcement, set `Enabled` to `false` in the profile rather than unloading the daemon. launchd restarts the daemon if it's stopped, and the profile setting is what survives a reboot.

## Testing without an MDM

On a lab Mac without a profile, put settings in the local preferences file:

```bash
sudo defaults write /Library/Preferences/com.mdmmagic.unauthorisedappremoval Action -string report
sudo /usr/libexec/PlistBuddy -c "Add :BlockedApplications array" \
     -c "Add :BlockedApplications:0 dict" \
     -c "Add :BlockedApplications:0:Name string AnyDesk" \
     /Library/Preferences/com.mdmmagic.unauthorisedappremoval.plist
sudo "$UAR" --print-config
```

A managed profile always takes priority: if one is installed, the local file is ignored completely. Delete the local file when you've finished testing.
