# Menu Bar Viewer

**UARViewer** is a small menu-bar app, installed with the agent. It shows the person at the Mac what your MDM has configured. It's read-only: it can't change anything, and it doesn't control the agent.

It needs **macOS 27.2 or later**. On older versions the agent works normally without it.

## What it shows

Click the MDM Magic icon in the menu bar:

| Section | Contents |
|---|---|
| **Status** | *Enforcement enabled*, *Enforcement disabled*, or *No configuration pushed* |
| **Warnings** | Anything in the profile the agent can't use, such as an unknown action or an entry with no identifiers |
| **Permissions** | A reminder that `delete` needs Full Disk Access and App Management, with buttons that open those panes of System Settings and show the agent in the Finder |
| **Blocked applications** | Each rule, with its bundle ID, Team ID and extra paths, and the action that applies, colour-coded: blue for report, orange for kill, red for delete |
| **Settings** | The default action, check interval, user data, notifications, Spotlight and search settings |
| **Messages** | The kill and delete message text |
| **Source** | When the profile was last pushed |

It reads the profile with the agent's own code, so what it shows is what the agent applies, warnings included. Click **Reload** after pushing a change.

## Why the Permissions buttons are there

macOS doesn't let a program grant itself Full Disk Access or App Management. Normally the [[Privacy Profile]] grants them. If it hasn't, these buttons take an administrator straight to the right place in System Settings to approve `uar-agent` by hand.

## How it runs

The viewer is started in every user's session by the LaunchAgent `com.mdmmagic.unauthorisedappremoval.viewer`. It has `KeepAlive`, so if it's quit (from Activity Monitor or with Force Quit) launchd starts it again within 2 seconds. It doesn't appear in the Dock.

The app is installed at `/Library/Application Support/MDMMagic/UARViewer.app`, owned by root, so users can't change it.
