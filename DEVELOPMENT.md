# Development

How to build, test and work on Rasikh.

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

Android has three build flavors:

- `fdroid`: the store build (F-Droid and similar), and the default. No update checks (the
  store's client handles updates) and only free dependencies.
- `firebase`: beta builds shared with testers through Firebase App Distribution. It adds the
  App Distribution SDK, and the app offers new beta versions as they are uploaded.
- `play`: Google Play builds. Like `fdroid`, with no update checks (Play handles updates).

```sh
flutter build apk --release --flavor fdroid
flutter build apk --release --flavor firebase --target-platform android-arm64
flutter build appbundle --release --flavor play
```

Outputs: `build/app/outputs/flutter-apk/app-<flavor>-release.apk`, and for the app bundle
`build/app/outputs/bundle/playRelease/app-play-release.aab`.

**Firebase beta:** put the Firebase project's `google-services.json` (Android app
`io.github.itqanapps.rasikh`) in `android/app/src/firebase/`. The file is gitignored. Without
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
