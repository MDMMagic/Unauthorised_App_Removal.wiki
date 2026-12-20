# Support

Unauthorised App Removal is made and supported by [MDM Magic](https://mdmmagic.au).

| What you need | Where to go |
|---|---|
| **Report a bug or ask for a feature** | [Open an issue on GitHub](https://github.com/MDMMagic/Unauthorised_App_Removal/issues) |
| **Questions about deploying or configuring it** | Email [info@mdmmagic.au](mailto:info@mdmmagic.au) |
| **Website** | [mdmmagic.au](https://mdmmagic.au) |
| **New versions** | [Releases page](https://github.com/MDMMagic/Unauthorised_App_Removal/releases). Click **Watch → Custom → Releases** on the repository to be told about new versions |

## Before you get in touch

Many problems are covered in [[Troubleshooting]]. The most common are a settings profile deployed at user level instead of device level, and a privacy profile that doesn't match the installed agent.

## What to include

- your agent version (`uar-agent --version`) and macOS version
- which MDM you use
- the output of `uar-agent --print-config`
- the relevant lines of `/var/log/unauthorised_app_removal.log`
- what you expected to happen, and what happened

The log and the configuration contain user names, file paths and your blocklist. Check them, and remove anything sensitive, before sending.

## Questions about your MDM

MDM Magic supports Unauthorised App Removal itself. For questions about Jamf Pro, Microsoft Intune or another MDM, contact that vendor's support.
