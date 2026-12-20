# Deploying with Microsoft Intune

## 1 · Settings: a preference file

1. Download `com.mdmmagic.unauthorisedappremoval.plist` from the release and edit it to suit. It's an ordinary property list: the keys are in [[Settings Reference]] and the blocklist format is in [[Blocking Apps]].
2. **Devices › macOS › Configuration › Create › New policy**. Profile type: **Templates › Preference file**.
3. **Preference domain name**: `com.mdmmagic.unauthorisedappremoval`
4. **Property list file**: the plist you edited.
5. Assign it to a device group, and create.

The example file blocks AnyDesk, TeamViewer, uTorrent and BitTorrent, and reports Cisco Secure Client. Replace these with your own list, and start with `Action` = `report`. See [Rolling out safely](Getting-Started#rolling-out-safely).

Check the plist before uploading:

```bash
plutil -lint com.mdmmagic.unauthorisedappremoval.plist
```

## 2 · Privacy profile: a custom profile

1. **Devices › macOS › Configuration › Create › New policy**. Profile type: **Templates › Custom**.
2. **Deployment channel**: *Device channel*.
3. **Configuration profile file**: `UnauthorisedAppRemoval-PPPC-BackgroundItem.mobileconfig` from the release.
4. Assign it to the same group.

See [[Privacy Profile]] for what it grants.

## 3 · The package

1. **Apps › macOS › Add › macOS app (PKG)**.
2. Upload `UnauthorisedAppRemoval-<version>.pkg`.
3. Leave **Ignore app version** set to *No* so newer releases are installed as updates.
4. Assign it as **Required** to the same group.

## Reporting

Intune has no equivalent of a Jamf extension attribute. To see results, either:

- collect `/var/log/unauthorised_app_removal.log` with Intune's diagnostic log collection, or
- add a **custom attribute** shell script that prints the `actions=` line of the status file:

```bash
#!/bin/bash
sed -n 's/^actions=//p' "/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/status"
```

See [[Logs and Status]].
