# Alfeen — Android wrapper (ألفين و٥٠٠)

A minimal WebView shell that bundles the games page inside the APK, so the app runs
fully offline with no browser chrome.

- package: `com.rom2na.alfeen`
- app label: «ألفين و٥٠٠»
- minSdk 21, targetSdk 34, portrait, fullscreen (system bars hidden)
- bundled page: `app/assets/alfeen.html` (the live build from
  `preview/alfeen-v4-final.html` in this repo)

## Rebuild

```bash
cd android
./build.sh ../../preview/alfeen-v4-final.html
```

The first run downloads the Android command line tools + platform 34 + build-tools 34
(free, from Google). Output: `android/Alfeen-<version>.apk`.

## Shipping an update

1. Bump `version.properties` (`VERSION_CODE` must always increase).
2. Run the build (or let `.github/workflows/android.yml` do it on push).
3. Send the new APK. It installs over the old one without uninstalling, because it is
   signed with the same key in `keystore/alfeen-release.keystore`.

**Do not lose or regenerate the keystore.** A build signed with a different key cannot
install over an existing install — the user would have to uninstall first.

The keystore is committed so builds are reproducible. It is a test/app-signing key for a
sideloaded app; keep the repo private if you don't want anyone able to sign as this app.
