# Uninstalling

## 1 · Remove the agent

On the Mac, as root:

```bash
sudo "/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uninstall.sh"
```

From Jamf Pro, run the same command in a policy's **Files and Processes › Execute Command** (policies already run as root, so leave out `sudo`). From Intune, deploy it as a shell script running as root.

The uninstaller:

- unloads the agent's LaunchDaemon and the viewer's LaunchAgent for the logged-in user
- removes the agent, the viewer, both launchd plists and the log rotation settings
- removes the agent's folder, including the status file and notification history, and the cached icons
- removes the package receipt

It leaves the log files in `/var/log/unauthorised_app_removal*.log`, so you still have a record of what the agent did. It doesn't remove swiftDialog, which other tools may use.

## 2 · Remove the profiles

Remove the settings profile and the privacy profile from your MDM, or unscope the Macs.

Do this **after** the agent is gone. If the privacy profile goes first, macOS notices an unmanaged background item and may tell the user.

To pause enforcement without uninstalling, set `Enabled` to `false` in the settings profile instead. See [[Settings Reference]].

## Apps already deleted

Uninstalling doesn't bring back apps the agent deleted. If someone needs one, reinstall it, and remove it from the blocklist first (or set its `Action` to `report`) so it isn't removed again.
