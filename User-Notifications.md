# User Notifications

When `NotifyUser` is on (the default), the person logged in at the Mac sees a message when the agent **quits** or **deletes** an app. `report` never shows a message.

## What the user sees

A centred window that stays on top, with the blocked app's icon, your title, the message and an **OK** button. It closes by itself after 5 minutes if nobody clicks it.

The default text:

> The following application is not permitted on this device and has been closed:
>
> - AnyDesk
>
> Please contact IT if you need it for your work.

For a delete, *"has been closed"* reads *"has been removed"*.

The message is shown with [swiftDialog](https://github.com/swiftDialog/swiftDialog), which the package installs. If swiftDialog isn't at `DialogPath`, a standard macOS dialog with an OK button is shown instead, with a caution icon rather than the app's icon. The agent uses a dialog rather than a notification banner: macOS drops banners from background scripts unless the user has allowed them.

The app's icon is saved when the app is found, before a delete removes it. Icons are kept in `/Library/Application Support/MDMMagic/Icons`. If the icon can't be read, a red shield is shown.

## Customising the text

| Key | Default |
|---|---|
| `NotificationTitle` | `Unauthorised Application` |
| `KillMessage` | *The following application is not permitted on this device and has been closed: … Please contact IT if you need it for your work.* |
| `DeleteMessage` | *… has been removed: …* |

In `KillMessage` and `DeleteMessage`:

- `{apps}` is replaced with a bulleted list of the apps
- the text is Markdown, so `**bold**` and links work with swiftDialog
- write `\n` (a backslash and an `n`) for a line break

Example:

```xml
<key>KillMessage</key>
<string>**{apps}** isn't approved for use at Example Corp and has been closed.\n\nRequest it through the [Self Service portal](https://selfservice.example.com).</string>
```

## Throttling

Some people relaunch a blocked app again and again. To avoid a flood of messages:

- **Cooldown per app.** After a message about an app, there's no other message about the same app, for the same action, for `NotificationCooldown` seconds (an hour by default). The app is still quit every time; only the message is skipped. The log says:
  `Message not shown for uTorrent: NotificationCooldown (3600s) has not passed`
- **One message at a time.** While a message is still on screen, no new one is shown. The apps in a skipped message are announced at a later check, and the skip doesn't use up their cooldown.
- **Deletes first.** If an app is deleted and another is quit at the same moment, the delete message is shown and the kill message waits.

The cooldown history is kept in the agent's folder and survives restarts and upgrades.

## Turning messages off

Set `NotifyUser` to `false`. The agent still acts and logs as normal.

No message is shown when nobody is logged in at the Mac (at the login window, or during Setup Assistant).
