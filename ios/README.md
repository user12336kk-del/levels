# Levels for iOS (native app + WidgetKit widget)

Built unsigned on GitHub Actions (macOS runner) and signed on the phone with AltStore / SideStore
using a free Apple ID. No Mac, no Apple Developer account.

## What is in here

- `Levels/` — SwiftUI app: three tabs (اليوم / الجيم / التقدم), local JSON storage, gist sync.
- `LevelsWidget/` — WidgetKit extension: small, medium, lock-screen circular / rectangular / inline.
- `Shared/` — scoring model ported from the web app (`app.js`), plus the gist payload writer.
- `ci/build.sh` — builds with signing disabled and packages `Levels.ipa`.
- `ci/ios-build.yml` — the workflow to copy to `.github/workflows/ios-build.yml`.

## Why the widget reads the gist and not the app

A free Apple ID does not get a usable App Group, so an app and its widget cannot share a container.
The widget fetches `levels.json` from the same gist the Scriptable widgets already read. The app
writes that gist on every change (about 1.5s after the last edit).

The widget finds the URL in one of two places:

1. a shared App Group (`levels.gistURL`), if the sideloader happened to provision one;
2. `LevelsGistURL` in the widget's Info.plist, baked at build time from `ios/GistURL.txt` or the
   `LEVELS_GIST_URL` repository variable.

## Install (one time, needs a computer)

1. Install AltServer on a computer and AltStore on the iPhone with the same Apple ID.
2. Download the `Levels-ipa` artifact from the latest Actions run and open it with AltStore.
3. Keep the widget extension when the sideloader asks — it is the widget.
4. Settings → General → VPN & Device Management → trust the developer certificate.
5. Re-sign every 7 days (AltStore does it in the background over Wi-Fi).

Free Apple ID limits: 3 sideloaded apps, 10 App IDs per week. This app uses two App IDs (app +
widget), so leave room for it.
