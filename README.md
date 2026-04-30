# AK NC

A **Flutter-based content aggregator** for manga, novels, and movies — inspired by [Tachiyomi](https://tachiyomi.org/). Browse, search, and read/watch content from multiple scraping sources in a single, unified app.

> **Disclaimer:** This project is intended solely for educational purposes. Its creator does not endorse or encourage theft, piracy, or any illegal activities.

![App Screenshot](flutter_01.png)

---

## ✨ Features

- **Multi-source scraping** — Pluggable scraper architecture with a common `Scrapper` abstract class, making it easy to add new sources.
- **Three content types** — Manga / Comics, Novels, and Movies, each with dedicated viewers.
- **Manga viewer** — Full image-based chapter reader with progressive image loading and caching.
- **Novel viewer** — Text-based chapter reader with Text-to-Speech (TTS) support.
- **Movie browser** — Explore and open movie links from multiple sources.
- **Library management** — Favourite, track reading/viewing progress, and manage your collection.
- **Offline downloads** — Download chapters (images or text) for offline reading with progress tracking.
- **Chapter updates** — Dedicated update screen to check for new chapters across your library.
- **Reading history** — Automatically tracked history of everything you've read/watched.
- **Explore / Search** — Browse latest titles or search across all sources.
- **Import / Export** — Back up and restore your library data via JSON files.
- **QR sharing** — Share content via QR codes.
- **Auto-update** — In-app update checker with GitHub Releases integration.
- **Dark & Light themes** — System-aware theming with a custom `AppThemeExtension`.
- **Connectivity awareness** — Displays a banner when offline.
- **Persistent logging** — Built-in log viewer for debugging.
- **Animated splash screen** — Custom SVG stroke-drawing animation on launch.

---

## 📚 Supported Sources

### Manga / Comics
| Source | ID |
|---|---|
| MangaPark | `manga_park` |
| Comick | `comick` |

### Novels
| Source | ID |
|---|---|
| ReadNovelFull | `read_novel_full` |
| NovelBin | `novel_bin` |

### Movies
| Source | ID |
|---|---|
| HDHub4u | `hdhub4u` |
| MKVCinemas | `mkvcinemas` |
| VidNaija | `vidnaija` |
| Asiaflix | `asiaflix` |
| DramaDay | `dramaday` |
| DramaNice | `dramanice` |
| MKVDrama | `mkvdrama` |
| 1Shows | `1shows` |
| CinemaDeck | `cinemadeck` |

---

## 🏗️ Architecture

```
lib/
├── main.dart                  # App entry, splash, bottom-tab navigation
├── components/                # Reusable UI widgets (cards, buttons, images)
├── screens/                   # Full-page screens
│   ├── home_screen.dart       # Library / home
│   ├── explore_screen.dart    # Browse & search sources
│   ├── update_screen.dart     # Chapter update checker
│   ├── history_screen.dart    # Reading history
│   ├── info_screen.dart       # Title detail & chapter list
│   ├── manga_viewer_screen.dart   # Image chapter reader
│   ├── novel_viewer_screen.dart   # Text chapter reader (with TTS)
│   ├── setting_screen.dart    # App settings
│   └── logs_screen.dart       # Debug log viewer
├── db/                        # Drift (SQLite) database layer
│   ├── db.dart                # DatabaseProvider singleton
│   ├── mainDb.dart            # Schema & queries
│   └── tmpDb.dart             # Temporary/cache tables
├── theme/                     # Theming (light + dark)
└── utils/
    ├── abstract_class/        # Scrapper base class
    ├── scrappers/             # Source implementations (manga, novel, movie)
    ├── helperClass/           # Debouncer, download managers, logger, painters
    ├── helperFn/              # Utility functions (export, import, update check, etc.)
    ├── models/                # Data models
    ├── enum/                  # Enums (MainNCTypes, NCStatus, etc.)
    ├── const/                 # Constants (disclaimer text)
    └── converter/             # Data converters
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** `^3.8.1`
- **Dart SDK** (bundled with Flutter)
- **Android SDK** (for building APKs)
- **Node.js** (only for the release script)

### Setup

```bash
# Clone the repository
git clone https://github.com/anubhav-anand22/ak_nc.git
cd ak_nc

# Install Flutter dependencies
flutter pub get

# Generate Drift database code
flutter pub run build_runner build
```

### Running in development

```bash
flutter run --flavor dev -t lib/main.dart
```

### Building a release APK

```bash
flutter build apk --flavor prod -t lib/main.dart
```

---

## 📦 Release Automation

The project includes a Node.js release script (`release.js`) that automates versioning, building, and publishing:

```bash
# Install Node dependencies (first time only)
npm install

# Create a .env file with your GitHub token
echo "GITHUB_TOKEN=your_token_here" > .env

# Run the release script
node release.js
```

The script will:
1. Prompt for version bump type (patch / minor / major)
2. Update `pubspec.yaml` with the new version
3. Build the production APK
4. Create a GitHub Release on `ak_nc_release` repo and upload the APK

---

## 🛠️ Helper Scripts

| Script | Description |
|---|---|
| `scripts/run_dev.sh` | Run the app in dev flavor |
| `scripts/build_apk.sh` | Build a production APK |
| `scripts/build_db.sh` | Regenerate Drift database code |
| `scripts/adb_devices.sh` | List connected ADB devices |

---

## 🔑 Key Dependencies

| Package | Purpose |
|---|---|
| `drift` / `drift_flutter` | SQLite ORM for local database |
| `dio` | HTTP client for scraping |
| `html` | HTML parsing |
| `cached_network_image` | Image caching & loading |
| `flutter_tts` | Text-to-Speech for novel reader |
| `flutter_local_notifications` | Push notifications |
| `connectivity_plus` | Network status monitoring |
| `url_launcher` | Opening external links |
| `qr_flutter` | QR code generation for sharing |
| `webview_flutter` | In-app web views |
| `shared_preferences` | Lightweight key-value storage |
| `path_provider` | File system paths |

---

## 👤 Author

**Anubhav Anand** — [GitHub](https://github.com/anubhav-anand22)

## 📄 License

ISC
