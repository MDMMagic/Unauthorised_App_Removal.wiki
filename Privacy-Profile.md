# Privacy Profile

`UnauthorisedAppRemoval-PPPC-BackgroundItem.mobileconfig` holds two payloads.

## Privacy Preferences Policy Control (PPPC)

Running as root isn't enough to delete apps on modern macOS. Since macOS 13, deleting or changing another app's bundle needs **App Management**, and reaching users' app data needs **Full Disk Access**. Only an MDM profile or a person in System Settings can grant these; an app can't grant them to itself.

The profile allows, for the agent only:

| Service | Why |
|---|---|
| `SystemPolicyAllFiles` (Full Disk Access) | Reading and removing app data in every user's `~/Library` |
| `SystemPolicyAppBundles` (App Management) | Deleting `.app` bundles |
| `SystemPolicyAppData` (App Data) | Removing data in other apps' containers |

**Without it**, `report` and `kill` work normally, but `delete` fails. The log shows:

```
[ERROR]   Could not delete /Applications/AnyDesk.app (check Full Disk Access / App Management for the agent)
```

### Scoped to the signed agent

Each grant names the agent by **path**, `/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent`, and by a **code requirement**: the bundle identifier `com.mdmmagic.unauthorisedappremoval.agent`, signed with a Developer ID certificate from the team that built it. So:

- nothing else on the Mac gets the access. Other root scripts don't share it, as they did when the agent was a bash script (see [[Upgrading]])
- a modified or re-signed copy of the agent doesn't get it either

Use the privacy profile that comes with the same release as the package. The code requirement has to match the team that signed that agent. If you build the agent yourself, you need a privacy profile with **your** Team ID in it.

To check which team signed the installed agent:

```bash
codesign -dv "/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent" 2>&1 | grep TeamIdentifier
```

The `leaf[subject.OU]` in the profile's code requirement must be the same value.

## Managed background item

The second payload (`com.apple.servicemanagement`) marks the LaunchDaemon `com.mdmmagic.unauthorisedappremoval` as managed. As a result:

- it appears in **System Settings › General › Login Items & Extensions** as managed by your organisation
- users can't switch it off there
- macOS doesn't show the *"Background Items Added"* notice when the package installs it

Deploy this profile before the package so users never see a prompt.

## Checking it's applied

```bash
sudo profiles show -type configuration | grep -A2 unauthorisedappremoval
```

or look in **System Settings › General › Device Management**. After it arrives, the next `delete` should succeed. There's no need to restart the agent.
