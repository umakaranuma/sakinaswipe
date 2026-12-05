# Sakina Swipe

A calm, vertical-swipe feed for daily Duas, Adhkar and short Hadith, with the
full Quran and Hisn al-Muslim to read from beginning to end.
App id: `com.fynux.sakina`.

## Run

```
flutter pub get
flutter run
```

Recitations stream from the bucket's public URL, which is set in
`lib/core/config/app_config.dart`. To use another one for a single build:

```
flutter run --dart-define=AUDIO_BASE_URL=https://audio.example.com
```

Everything except first-time audio downloads works offline.

## Recitation audio (Cloudflare R2)

```
developer machine --(secret keys in .env)--> R2 bucket --(public URL)--> app
```

The app only ever reads public files. **The R2 keys must never be built into
the app**: anything inside an APK or IPA can be extracted.

1. Copy `.env.example` to `.env` and fill in an API token with *Object Read &
   Write* on the bucket. `.env` is gitignored.
2. `pip install -r tool/requirements.txt`
3. `python tool/r2_audio.py check`
4. Name each recording `<card id>.mp3` (64-128 kbps), then
   `python tool/r2_audio.py upload path/to/folder --dry-run`, and again without
   `--dry-run`. Mark those cards `"has_audio": true` in `cards.json`; cards
   without it show no Listen button.
5. `python tool/r2_audio.py status` compares the bucket with `cards.json`.
6. In Cloudflare, open the bucket's settings and enable public access: the
   r2.dev development URL for testing, a custom domain for production.
7. `python tool/r2_audio.py verify <public URL>`, and set that URL in
   `AppConfig.audioBaseUrl` if it changes.

In the app, each recitation is downloaded on first play and then plays offline.
A replaced recording is picked up about a week later, or immediately after
*Settings > Downloaded audio*, which lists every recitation and can download or
delete them.

### Where the current recordings come from

Recitation by Muhammad Jumah for [OpenDua](https://opendua.org/licence/audio),
licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The licence
requires that credit; the app shows it under Settings. Some files are excerpts
cut from longer recordings.

`tool/recitations.json` maps each card to its source file and cut points. To
rebuild the files (needs `ffmpeg`) and publish them:

```
python tool/fetch_recitations.py path/to/folder
python tool/r2_audio.py upload path/to/folder
```

## Quran and dua book

The book button on the home screen opens both. They ship inside the app (about
2.5 MB of text), work offline, and are read only when first opened.

| Content | Holds | Source and licence |
| --- | --- | --- |
| [Quran](assets/quran/README.md) | 114 surahs, 6,236 verses, 30 juz | Arabic: Tanzil Project, CC BY 3.0. English: Pickthall, public domain |
| [Hisn al-Muslim](assets/duas/README.md) | 132 chapters, 267 items | OpenDua dataset, CC BY 4.0 |

* The Arabic Quran file must stay byte for byte as Tanzil publishes it.
  `.gitattributes` stops Git from changing its line endings.
* The licences require the credits under *Settings > Sources & credits* (also
  linked from *Licences*) and on shared passages. Keep them.
* Rebuild the files with `python -I tool/build_library.py <sources folder>`; the
  script lists the download addresses.
* The dua book has no audio in the app yet.

## Sharing and downloads

The share screen renders a card as a 1080 px wide PNG with the app's watermark.
*Share Image* hands it to the system share sheet (`share_plus`). *Download*
writes it to `Download/Sakina Swipe` on Android, through the app's own platform
channel (`DownloadsChannel.kt`), and to Photos on iOS.

## Logo and icons

The mark is a crescent crossed by a rising gold line. Its master is
`tool/brand/logo.svg`; every launcher, notification and launch-screen image, the
Play Store icon and the mark drawn inside the app are generated from it:

```
python tool/make_icons.py
dart format lib/core/widgets/brand_paths.dart
```

## Check

```
flutter analyze
flutter test
```

## Structure

```
lib/
  main.dart
  app/        composition root (bootstrap), providers, MaterialApp
  core/       config, theme tokens, shared widgets
  features/
    content/        card model and the bundled library
    quran/          surah list, verse reader and reading position
    duas/           Hisn al-Muslim chapters and items
    credits/        sources and credits, and the licences screens
    feed/           home screen and its filters
    reader/         swipe deck, card, counter, action bar
    audio/          recitation playback, caching and the downloads list
    bookmarks/      saved cards
    routines/       daily Adhkar sets and progress
    library/        "Saved & Adhkar" and "Quran & Duas" screens
    prayers/        the user's prayer times, reminders and daily ticks
    share/          share image rendering and export
    reminders/      local daily notifications (shared by prayers)
    onboarding/     first-run flow
    settings/       preferences
    subscription/   paywall and billing boundary
```

Inside a feature:

| Folder          | Holds                                            | May depend on          |
| --------------- | ------------------------------------------------ | ---------------------- |
| `domain/`       | Plain models and rules                           | other `domain/`        |
| `data/`         | Storage and platform plugins, behind interfaces  | `domain/`              |
| `application/`  | `ChangeNotifier` controllers                     | `domain/`, `data/`     |
| `presentation/` | Screens and widgets                              | everything above       |

Only `app/bootstrap.dart` chooses concrete implementations, so tests swap in
fakes (see `test/support/`).

Developer scripts live in `tool/`.

## Content

See [assets/data/README.md](assets/data/README.md). The bundled cards are a
development starter set and need scholarly review before release.

## Not connected yet

| Item           | Where it plugs in                                                    |
| -------------- | -------------------------------------------------------------------- |
| RevenueCat     | Implement `SubscriptionService`, then swap it in `bootstrap.dart`    |
| Premium gating | Nothing is locked until billing exists                               |
| Firebase       | Not used yet; reminders are local notifications                      |

## Before store release

- Have someone who knows the texts listen to every recitation, the cut
  excerpts first (Al-Ikhlas, Al-Falaq, An-Nas, the travel dua).
- Sixteen cards (seven Hadith, three Quran duas, six after-prayer Adhkar) have
  no recording yet.
- Have someone qualified spot-check the Quran and the dua book on a device. The
  dua translations contain some transcription slips in the source (the notes
  especially); report them to OpenDua rather than editing them silently.
- Prayer times are typed in by the user; nothing calculates them.
- Reminders use inexact alarms, so Android may deliver them a few minutes late.
- Content and feature ideas: [docs/ROADMAP.md](docs/ROADMAP.md).
- A custom domain for audio; the r2.dev address is rate-limited.
- Release signing key (release builds still use the debug key).
- Confirm you own the logo, or have the right to use it as a trade mark.
- Terms of use and privacy policy links on the paywall.
- Home-screen widgets and streaks are advertised on the paywall but not built.
- iOS has been configured but not built (requires macOS).
