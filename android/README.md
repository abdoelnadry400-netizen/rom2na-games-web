# Alfeen — Android wrapper (ألفين و٥٠٠)

A minimal WebView shell that bundles the games page inside the APK, so the app runs
fully offline with no browser chrome.

- package: `com.rom2na.alfeen`
- app label: «ألفين و٥٠٠»
- minSdk 21, targetSdk 34, portrait, fullscreen (system bars hidden)
- bundled page: `app/assets/alfeen.html` — نسخة حرفية (نفس البايتس) من
  `preview/alfeen-v4-final.html`، والملفين بيتحدّثوا مع بعض في كل إصدار

## إعادة البناء (Rebuild)

```bash
cd android
./build.sh                       # يبني من app/assets/alfeen.html المدمج
./build.sh ../../preview/alfeen-v4-final.html   # أو ينسخ صفحة معيّنة الأول
```

The first run downloads the Android command line tools + platform 34 + build-tools 34
(free, from Google). Output: `android/Alfeen-<version>.apk`.

## Shipping an update

1. Bump `version.properties` (`VERSION_CODE` must always increase).
2. Run the build (or let `.github/workflows/android.yml` do it on push).
3. Send the new APK. It installs over the old one without uninstalling, as long as it is
   signed with the same key.

**The keystore is not in this repo and is not in the source zip.** Keep your own copy
outside the project and pass it to the build through environment variables:

```bash
export ALFEEN_KS=/path/to/alfeen-release.keystore
export ALFEEN_KS_ALIAS=alfeen
read -rs ALFEEN_KS_PASS && export ALFEEN_KS_PASS   # يتكتب في الترمنال، مش في أي ملف
./build.sh
```

In CI the key comes from the repo secrets `ALFEEN_KEYSTORE_B64`,
`ALFEEN_KEYSTORE_PASSWORD` and `ALFEEN_KEY_ALIAS`.

**Do not lose or regenerate the keystore.** A build signed with a different key cannot
install over an existing install — the user would have to uninstall first. The certificate
of the current key has SHA-256 fingerprint
`E2:0C:5A:16:0F:0F:67:2F:FD:C6:42:A0:BA:25:0F:75:44:A7:47:3C:F2:AB:22:48:34:19:1D:21:74:9E:88:3D`
(`CN=Abdulrhman Rom2na`).
