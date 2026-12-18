# Rasikh / راسخ

A Quran memorization and revision tracker: plan new memorization, follow revision rules
(near and far revision, khatm cycles), and see what is solid and what needs attention.
Arabic-first (RTL), English supported, local-first (no account, works offline), free and open source.

**Status:** early development. Not usable yet.

## Build

Requires Flutter (stable) and the Android SDK.

```sh
flutter pub get
flutter analyze
flutter test
(cd packages/rasikh_core && dart test)
flutter run                  # on a connected device or emulator
flutter build apk --debug
```

## Layout

- `lib/`: the Flutter app (UI, storage).
- `packages/rasikh_core/`: pure Dart core (Quran structure, scheduling engine).

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
Third-party credits are in [NOTICE.md](NOTICE.md).
