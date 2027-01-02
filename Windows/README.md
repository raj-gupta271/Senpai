# Senpai for Windows · preview

For Windows 10/11 x64. Extract the full ZIP and open Senpai.exe inside the Senpai folder. Keep the folder together. Close the window to stay in the tray. Right-click the tray icon to quit.

The preview is unsigned and has not been tested on Windows hardware or a VM. The editor and popup were exercised in Electron on macOS. Windows may display a security warning. Only run software you trust.

Reminders, quotes and the selected custom image are stored locally in the app's roaming profile as reminders.json. Keep the app running for scheduled alerts. Overdue reminders appear when you reopen the app. Monthly schedules skip months without the selected day. Interval schedules count continuously from the first reminder. Snooze lasts ten minutes.

This preview does not include smart delivery, automatic background removal or Mac data sync.

## Build

From the repository root run `node Windows/test.js` and `bash Windows/package.sh` on macOS with Node, curl, shasum, zip and unzip. The script verifies the pinned Electron runtime, bundles the public images and writes .build/Senpai-Windows-x64.zip. Electron and Chromium license files are included.

Before a stable release, test tray activation, duplicate launches, restart persistence, display scaling, sleep and resume, and popup controls on Windows 10 and 11.
