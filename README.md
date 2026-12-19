# Rasikh / راسخ

A Quran memorization and revision tracker: plan new memorization, follow revision rules
(near and far revision, khatm cycles), and see what is solid and what needs attention.
Arabic-first (RTL), English supported, local-first (no account, works offline), free and open source.

**Status:** first release (0.1.0), Android.

Offline first: everything works without internet. No account, no ads, no tracking: all data
stays on the device and can be exported to a JSON file. The app connects only to send a problem
report the user wrote and chose to send (in-app form, delivered to a
[GlitchTip](https://glitchtip.com) project; the optional error log is shown before sending).

## Install

F-Droid: coming soon.

## Build

Requires Flutter (stable, 3.50 or later), the Android SDK with platform 37, and the Android
NDK version that Flutter selects (used to compile SQLite).

```sh
flutter pub get
flutter analyze
flutter test
(cd packages/rasikh_core && dart test)
flutter run                  # on a connected device or emulator (fdroid flavor)
```

Android has two build flavors:

- `fdroid`: the store build (F-Droid and similar), and the default. No update checks (the
  store's client handles updates) and only free dependencies.
- `firebase`: beta builds shared with testers through Firebase App Distribution. It adds the
  App Distribution SDK, and the app offers new beta versions as they are uploaded.

```sh
flutter build apk --release --flavor fdroid
flutter build apk --release --flavor firebase --target-platform android-arm64
```

Outputs: `build/app/outputs/flutter-apk/app-<flavor>-release.apk`.

**Firebase beta:** put the Firebase project's `google-services.json` (Android app
`io.github.yamen_malik.rasikh`) in `android/app/src/firebase/`. The file is gitignored. Without
it the firebase flavor still builds, but update checks report that updates are unavailable.
The Firebase setup lives in `android/app/firebase.gradle` and `android/app/src/firebase/`.

SQLite is not downloaded: the `sqlite3` package's build hook compiles the vendored
amalgamation in `third_party/sqlite/` (see `hooks:` in `pubspec.yaml`) with the NDK's clang
for Android, and with the system C compiler for host tests.

Release signing: put a `key.properties` file in `android/` with `storeFile`,
`storePassword`, `keyAlias` and `keyPassword`. Without it, release builds are signed with
the debug key.

After changing the database schema (`lib/data/database.dart`), regenerate code and
schema snapshots:

```sh
dart run build_runner build
dart run drift_dev make-migrations
```

## Layout

- `lib/`: the Flutter app (UI, storage).
- `packages/rasikh_core/`: pure Dart core (Quran structure, scheduling engine).
- `third_party/sqlite/`: SQLite source, compiled at build time (no prebuilt binaries).

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
Third-party credits are in [NOTICE.md](NOTICE.md).
