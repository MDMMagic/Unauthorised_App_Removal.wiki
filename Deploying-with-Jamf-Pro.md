# Deploying with Jamf Pro

## 1 · Upload the package

**Settings › Computer Management › Packages › New**: upload `UnauthorisedAppRemoval-<version>.pkg`.

## 2 · Create the settings profile with the custom schema

The custom schema gives you a form in Jamf Pro, with drop-downs for the action and a list editor for blocked apps, so nobody has to write a plist by hand.

1. **Computers › Configuration Profiles › New**. Give it a name such as *Unauthorised App Removal – Settings*. Level: **Computer Level**.
2. **Application & Custom Settings › External Applications › Add › Custom Schema**.
3. **Preference domain**: `com.mdmmagic.unauthorisedappremoval`
4. **Schema**: paste the contents of `custom_schema.json`, from the release.
5. Fill in the form:
   - **Default action**: start with *Report only*. See [Rolling out safely](Getting-Started#rolling-out-safely)
   - **Blocked applications**: add one item per app. See [[Blocking Apps]]
   - leave the rest at their defaults unless you need to change them. See [[Settings Reference]]
6. Scope it to the Macs that will get the agent, and save.

> The form starts **Check interval** at 300 seconds. That's the installed-app scan; running apps are checked separately, every 2 seconds, whatever you set here. See [[How It Works]]. The form doesn't have a field for `ProcessCheckInterval`; the agent uses its 2-second default.

## 3 · Upload the privacy profile

**Computers › Configuration Profiles › Upload**: choose `UnauthorisedAppRemoval-PPPC-BackgroundItem.mobileconfig` from the release. Scope it to the same Macs. See [[Privacy Profile]] for what it grants.

You only need this for `delete`, but deploying it everywhere means you can switch an app to `delete` later without another profile change.

## 4 · Create the install policy

**Computers › Policies › New**:

- **Packages**: add the package, action *Install*
- **Trigger**: *Recurring Check-in* and *Enrollment Complete*
- **Execution Frequency**: *Once per computer*
- **Scope**: the same Macs as the profiles

## 5 · Optional: the extension attribute

The extension attribute reports what the agent last found, so you can build smart groups and see the effect of a rollout across the fleet.

**Settings › Computer Management › Extension Attributes › New**:

- **Display Name**: *Unauthorised App Removal*
- **Data Type**: String
- **Input Type**: Script
- **Script**: paste `extension_attribute.sh`, from the release

It returns one of:

| Result | Meaning |
|---|---|
| `Clean (2026-12-19 10:22:01)` | The last checks found nothing blocked |
| `killed: uTorrent; deleted: AnyDesk (2026-12-19 10:22:01)` | What the last checks did |
| `reported: Cisco Secure Client (…)` | A `report` rule matched. Nothing was changed |
| `Agent not running (last run …)` | The LaunchDaemon isn't loaded |
| `Not installed` | No status file: the package hasn't run on this Mac |

Smart group examples:

| Group | Criteria |
|---|---|
| *UAR – blocked apps found* | Unauthorised App Removal **not like** `Clean` **and** **not like** `Not installed` |
| *UAR – agent not running* | Unauthorised App Removal **like** `Agent not running` |
| *UAR – report mode hits* | Unauthorised App Removal **like** `reported:` |

The time in brackets is when the agent last ran its checks, so a Mac that hasn't reported for a while stands out. See [[Logs and Status]] for the status file behind it.

## Running a check from a policy

Normally you don't need to: the agent checks on its own. To force one immediately, for example straight after changing the blocklist, add **Files and Processes › Execute Command** to a policy:

```bash
"/Library/Application Support/MDMMagic/UnauthorisedAppRemoval/uar-agent" --once
```

The output goes to the policy log. See [[Command Line]].
