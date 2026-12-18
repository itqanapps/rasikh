# SQLite amalgamation

Unmodified [SQLite](https://sqlite.org) 3.55.0 amalgamation (`sqlite3.c`, `sqlite3.h`,
`sqlite3ext.h`), public domain.

The `sqlite3` Dart package compiles it in its build hook (configured under `hooks:` in the
root `pubspec.yaml`), so builds do not download prebuilt SQLite binaries.

Source: https://sqlite.org/2026/sqlite-amalgamation-3550000.zip
(SHA3-256 `d1ae05ff834bde94ce8d795034d3727ea12fae09711b96703539ba580b824214`).

To update: download the new amalgamation zip from https://sqlite.org/download.html, check its
SHA3-256 against the download page, replace the three files and update this README.
