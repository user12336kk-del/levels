# Levels for iOS (native app + WidgetKit widget)

Built unsigned on GitHub Actions (macOS runner) and signed on the phone with AltStore / SideStore
using a free Apple ID. No Mac, no Apple Developer account.

## What is in here

- `Levels/` — SwiftUI app: three tabs (اليوم / الجيم / التقدم), local JSON storage, gist sync.
- `LevelsWidget/` — WidgetKit extension: small, medium, lock-screen circular / rectangular / inline.
- `Shared/` — scoring model ported from the web app (`app.js`), plus the gist payload writer.
- `ci/build.sh` — builds with signing disabled and packages `Levels.ipa`.
- `ci/ios-build.yml` — the workflow to copy to `.github/workflows/ios-build.yml`.

## How the widget gets its numbers

Through a WidgetKit App Group, not the network. The app writes a small snapshot (today, level,
week, streak, 28-day rows) into the group container on every change and calls
`WidgetCenter.reloadAllTimelines()`; the widget reads it from the same container. No gist, no token,
no URL, and it works offline.

The tricky part on a free Apple ID is that the group id is not the one written at build time. The
sideloader re-signs the app for the user's own team, provisions its own group and publishes the real
identifier under `ALTAppGroups` in the Info.plist. So:

- the build ad-hoc signs both the app and the appex with `ci/appgroup.entitlements`, which is what
  tells the sideloader a group is needed (a fully unsigned build carries no entitlement request);
- `SharedStore.groupId` resolves the real id in this order: `ALTAppGroups` from the Info.plist (AltStore's
  mechanism), then the `com.apple.security.application-groups` entries inside `embedded.mobileprovision`
  that actually have a container (SideStore renames the group per signing team and does not rewrite the
  Info.plist), then the build-time id;
- if the container is missing (`containerURL(forSecurityApplicationGroupIdentifier:)` returns nil),
  the app still works normally and the widget shows a one-line setup message. The gist path in
  `WidgetSource` stays as a fallback but is no longer required.

## Install (one time, needs a computer)

1. Install AltServer on a computer and AltStore on the iPhone with the same Apple ID.
2. Download the `Levels-ipa` artifact from the latest Actions run and open it with AltStore.
3. Keep the widget extension when the sideloader asks — it is the widget.
4. Settings → General → VPN & Device Management → trust the developer certificate.
5. Re-sign every 7 days (AltStore does it in the background over Wi-Fi).

Free Apple ID limits: 3 sideloaded apps, 10 App IDs per week. This app uses two App IDs (app +
widget), so leave room for it.

## Known gaps in this first build

- **Reminders two-way sync is not ported yet.** The web app pulled `reminders.json` from the gist so
  that ticking items in the iOS Reminders list counted towards the day. The native app owns the data
  on the device and does not read that file, so those Shortcuts automations will tick Reminders
  without the app noticing. Either port the pull or retire the Reminders scripts.
- The widget shows today, level, week, streak and the 28-day rows. It does not offer deep links or
  interactive buttons yet.
- The app is Arabic and right-to-left only, matching the web app.
