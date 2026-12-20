# Getting Started

## Requirements

- **macOS 13 Ventura or later** for the agent, on Apple silicon or Intel (it's a universal binary)
- **macOS 27.2 or later** for the optional [[Menu Bar Viewer]]. On older versions the agent works normally and the viewer simply doesn't start
- An MDM that can deploy a **device-level** configuration profile and an installer package: Jamf Pro, Microsoft Intune, or any other
- For `delete`: the [[Privacy Profile]], which grants the agent Full Disk Access and App Management. `report` and `kill` work without it

## What the package installs

One signed, notarised installer package, `UnauthorisedAppRemoval-<version>.pkg`, from the [Releases page](https://github.com/MDMMagic/Unauthorised_App_Removal/releases).

| Path | What it is |
|---|---|
| `/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent` | The agent: a signed universal Swift binary |
| `/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uninstall.sh` | The uninstaller. See [[Uninstalling]] |
| `/Library/LaunchDaemons/com.mdmmagic.unauthorisedappremoval.plist` | Starts the agent at boot, as root, and restarts it within 2 seconds if it ever stops |
| `/Library/Application Support/MDMMagic/UARViewer.app` | The [[Menu Bar Viewer]] |
| `/Library/LaunchAgents/com.mdmmagic.unauthorisedappremoval.viewer.plist` | Starts the viewer in each user's session |
| `/etc/newsyslog.d/com.mdmmagic.unauthorisedappremoval.conf` | Log rotation. See [[Logs and Status]] |
| `/usr/local/bin/dialog` | [swiftDialog](https://github.com/swiftDialog/swiftDialog), used for the messages users see. See [[User Notifications]] |

The agent's folder is readable by root only. The installer starts the agent straight away, and starts the viewer for whoever is logged in. Other users get the viewer at their next login.

## Deployment order

Deploy in this order, scoped to the same Macs:

1. **Settings profile**: the blocklist, the action and the check frequency. See [[Blocking Apps]] and [[Settings Reference]].
2. **Privacy profile**: Full Disk Access, App Management and the managed background item. See [[Privacy Profile]].
3. **The package**.

If the package arrives first, nothing goes wrong: with no settings the agent logs `No configuration found` and waits. It picks the profile up within seconds of it arriving. Deploying the privacy profile before the package avoids macOS asking the user to approve a new background item.

Step-by-step guides:

- [[Deploying with Jamf Pro]]
- [[Deploying with Microsoft Intune]]
- [[Deploying with Other MDMs]]

## Rolling out safely

Start gently, so you can see what would be affected before anything is quit or deleted:

1. **Report.** Deploy with `Action` = `report`. Nothing is changed. Read the log, or the Jamf extension attribute, to see which Macs have which apps. See [[Logs and Status]].
2. **Kill.** Switch the default to `kill`. Blocked apps are closed whenever they're opened, but nothing is removed.
3. **Delete.** Move individual apps to `delete` with a per-app `Action`. Deploy the privacy profile first.

## Checking it's working

On a test Mac:

```bash
sudo "/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent" --print-config   # the settings the agent sees
sudo launchctl print system/com.mdmmagic.unauthorisedappremoval | head -20                    # is it running?
tail -f /var/log/unauthorised_app_removal.log                                                # what it's doing
```

Then open a blocked app and watch the log. See [[Command Line]] and [[Troubleshooting]].

## Updating

Deploy the newer package over the top. The installer stops the running agent and viewer, replaces them and starts them again. Your profiles don't change, and the notification history and status file are kept.
