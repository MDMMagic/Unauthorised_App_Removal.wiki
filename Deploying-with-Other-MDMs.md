# Deploying with Other MDMs

Any MDM that can deploy a custom configuration profile and an installer package will do.

1. Download `UnauthorisedAppRemoval-Settings.mobileconfig` from the release.
2. Edit the settings inside its payload: the blocklist, the action and anything else from [[Settings Reference]]. See [[Blocking Apps]] for the blocklist format.
3. Deploy it as a **device-level** (System scope) custom profile. A user-level profile isn't read: the agent runs as root and reads `/Library/Managed Preferences`.
4. Deploy `UnauthorisedAppRemoval-PPPC-BackgroundItem.mobileconfig`. See [[Privacy Profile]].
5. Deploy the package.

The sample profile sets `PayloadRemovalDisallowed`, so users can't remove it in System Settings. Keep that for production.

If your MDM signs or re-wraps profiles, check that the payload type stays `com.mdmmagic.unauthorisedappremoval`. That's the preference domain the agent reads.

## Checking the profile arrived

```bash
sudo ls -l "/Library/Managed Preferences/com.mdmmagic.unauthorisedappremoval.plist"
sudo "/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent" --print-config
```

`--print-config` should show that file as the **Preferences file**, with your rules listed. See [[Command Line]].

## Example: block Zoom and Transporter

The release includes `UnauthorisedAppRemoval-Zoom-Transformer.mobileconfig`, a small example profile. It quits Zoom whenever it's opened and deletes Apple's Transporter, with a 30-second notification cooldown. It's useful for a quick test on a lab Mac.
