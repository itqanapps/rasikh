# Third-party notices

Rasikh / راسخ
Copyright (C) 2026 Itqan Applications and Rasikh contributors

Rasikh is free software: you can redistribute it and/or modify it under the terms of the GNU
General Public License as published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version (SPDX-License-Identifier: GPL-3.0-or-later).
It is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even
the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
General Public License in `LICENSE` for more details.

It includes or is derived from the following third-party works, each under its own license.

## Fonts (SIL Open Font License 1.1)

Bundled in `assets/fonts/`, downloaded from the [google/fonts](https://github.com/google/fonts) repository.
The full license text sits next to each family as `OFL.txt`. Files were renamed only
(e.g. `NotoSansArabic[wdth,wght].ttf` to `NotoSansArabic-Variable.ttf`); font data is unmodified.

| Family | Use | Copyright |
|---|---|---|
| Noto Sans Arabic | UI text | The Noto Project Authors |
| Noto Kufi Arabic | Titles | The Noto Project Authors |
| Amiri | Surah names and ranges | The Amiri Project Authors |
| Inter | Latin text | The Inter Project Authors |

## Quran structure data (GPL-3.0)

Page, juz, hizb and rub' boundaries, ayah counts and surah names for the Madani 604-page mushaf
are derived from [quran_android](https://github.com/quran/quran_android) (Quran for Android),
licensed under the GNU General Public License v3.0.

## SQLite (public domain)

`third_party/sqlite/` holds the unmodified [SQLite](https://sqlite.org) amalgamation, which is in
the public domain. It is compiled into the app as its database engine.
