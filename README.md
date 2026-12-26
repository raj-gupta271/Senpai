<p align="center">
  <img src="Assets/Senpai.iconset/icon_128x128@2x.png" width="112" alt="Senpai’s mint ninja cat bell">
</p>

# Senpai

**[Visit the Senpai website](https://raj-gupta271.github.io/Senpai/)** to try the interactive demo and download the app for free.

A macOS menu bar companion for reminders that are easy to notice while you work. A character appears with your message and an optional quote. Choose **Done** to finish or **Snooze** to bring it back in ten minutes.

**macOS 15+** · SwiftUI and AppKit · Local storage · No account required

## Try a reminder

1. Open Senpai and click the cat icon in the menu bar.
2. Select **Water preset** for hourly reminders on weekdays from 9 AM to 6 PM. Adjust the hours or message and click **Add reminder**.
3. Open **Customize** to choose a companion, screen position, animation and opacity. Add one quote per line for a random quote with each reminder.
4. Click **Preview** to try the animation.

| Schedule | Example |
| --- | --- |
| Once | In 15 minutes, tomorrow morning, or a date from the calendar |
| Daily or weekly | Stand-up every Monday, Wednesday and Friday at 10 AM |
| Interval | Stretch every 45 minutes between 9 AM and 6 PM |
| Monthly | Submit expenses on the 25th |

Intervals start at the selected time and repeat through the end time on the same day. Months without the selected day are skipped. Click the calendar’s month or year to jump directly to another date.

Keep Senpai running for reminders. Repeating reminders use local time and missed intervals are not replayed after sleep or shutdown. Opening a second copy activates the running copy for that Mac user.

## Build and run

Use a Mac with the macOS 15 SDK or newer and Swift 6 from Xcode or the Command Line Tools. The build uses the host architecture. There are no external package dependencies.

```bash
git clone https://github.com/raj-gupta271/Senpai.git
cd Senpai
./build.sh
open .build/Senpai.app
```

If a previous copy is running, quit it from the menu bar first to try the new build. To install locally, copy the built app to your Applications folder.

## Development

| Path | Purpose |
| --- | --- |
| [Sources](Sources) | App entry point, reminder store, schedules, editor, calendar and companions |
| [Assets](Assets) | Logo and macOS icon sizes |
| [Resources](Resources) | Bundle metadata |
| [Tests](Tests) | Schedule, migration, calendar and interactive checks |
| [Scripts](Scripts) | Tests and packaging |

```bash
./Scripts/test.sh
./Scripts/test.sh --interactive
```

The first command runs scheduling, persistence and offscreen calendar checks. The optional interactive run also shows sample reminders and plays their notification sound. Use a logged-in macOS desktop for UI tests.

## Automated builds

[Build Senpai](.github/workflows/build.yml) runs on pushes, pull requests and manual dispatches. It builds the app, verifies the signature, runs the tests and uploads a ZIP for 14 days. Open **Actions → Build Senpai**, select a successful run and download its artifact. Extract the app ZIP inside the artifact.

To reproduce the package locally, run the following from the repository root.

```bash
CI=true ./build.sh
./Scripts/test.sh
./Scripts/package.sh
```

The ZIP appears in `.build/`. These builds use ad hoc signing for development. Public distribution requires a separate signing and notarization process for a trusted installation experience.

## Privacy and artwork

Senpai stores reminders, quotes, preferences and imported image data in the current user’s macOS preferences. Background removal runs on the Mac. The app keeps its original bundle identifier, `local.deskchime.mac`, so existing reminders survive upgrades.

The repository includes Pip, Kiri, Surya and Bijli. You can also choose a photo in **Customize**. Optional personal sprite sets in `Local/Sprites/` are ignored by Git and excluded from CI builds. Only complete sets appear in the picker. Keep third-party artwork private unless you have redistribution rights.
