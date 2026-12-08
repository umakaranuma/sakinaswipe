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

## Release build (Android)

Create the upload key once, then build the bundle for Play:

```
python tool/create_upload_key.py --generate-password
flutter build appbundle --release
```

The public RevenueCat key and Supabase values are built in. Signing is explained in
[release signing](docs/SUBSCRIPTIONS.md#2-release-signing).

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
  script lists the download addresses. Then run `python tool/build_cards.py`,
  which makes feed cards out of them.
* The dua book has no audio in the app yet.

## Sharing and downloads

The share screen renders a card as a 1080 px wide PNG with the app's watermark.
*Share Image* hands it to the system share sheet (`share_plus`). *Download*
writes it to `Download/Sakina Swipe` on Android, through the app's own platform
channel (`DownloadsChannel.kt`), and to Photos on iOS. Sakina Pro can remove the
watermark; the text's reference and credit always stay on the image.

## Sakina Pro

| Free | Pro |
| --- | --- |
| Quran, dua book, cards, routines, tasbih, prayers, reminders, recitations, bookmarks | Streaks and history |
| Parchment and Emerald Night themes | Warm Sand, Midnight Calm, Rose Dawn and Olive Grove themes |
| Sharing and downloads, with watermark | Images without watermark |
| | Daily dua home-screen widget (Android only) |

`ProFeature` lists everything that is locked. Screens ask `FeatureAccess`, or
call `ensurePro`, which opens the paywall.

### Payments

The app's public Android key is built in (`AppConfig`), so **every build takes
payments through Google Play**, `flutter run` included. Which checkout a build
uses follows from the keys it ends up with (`BillingSetup.resolve`):

| Build | Keys | Checkout |
| --- | --- | --- |
| Debug or release | The built-in Android key | Google Play. Licence testers are not charged |
| Debug | Test Store key | [RevenueCat Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store) |
| Debug | Android key emptied | The app's pretend checkout: pay, decline or cancel |
| Release | Android key emptied, or a test key | Nothing can be bought |

Keys are replaced for one run with `--dart-define-from-file=config/revenuecat.json`
or `--dart-define`. For the pretend checkout, for example, on a device without
Google Play:

```
flutter run --dart-define=REVENUECAT_ANDROID_KEY=
```

*Settings > Sakina Pro > End test subscription* locks the pretend purchase again.

**Trying Google Play payments on a device**

* Sign in to Google Play with a licence tester (*Play Console > Manage account >
  Play apps settings > Monetization settings > License testing*). Your own
  developer account counts as one. **Any other account pays real money.**
* The device needs Google Play and the Play Store app. The package name must be
  `com.fynux.sakina`.
* Google Play re-signs every published build with its own key (Play App Signing),
  and only sells to a build carrying that key. A build made on your computer, in
  any mode, is refused with `DEVELOPER_ERROR` ("not configured for billing" or
  "ensure the app is signed correctly"). The prices still load, because those
  come from RevenueCat. To test real purchases, install the build **from Play**
  (internal testing, as a licence tester).
* Uninstall a local build before installing from Play, and the other way round:
  the two are signed with different keys.

### Accounts and backup

Only signed-in users can buy or restore Pro; everything else needs no account.
Accounts are on Supabase: the user gives an email, enters the code emailed to it,
and then chooses a password. Forgetting the password works the same way. The
account's id is also the RevenueCat user, so Pro follows the user to any device.

A signed-in user's prayers, streaks, reminders, saved texts and settings are
backed up too. The app always works from the device; `features/sync/` keeps the
account up to date behind it, one `SyncSection` per table.

Setup, including the email templates, the database (`supabase/schema.sql`) and
the subscription webhook, is in [docs/ACCOUNTS.md](docs/ACCOUNTS.md). The
project's public URL and key are built into `AppConfig`.

### Connecting RevenueCat

Step by step, including Play Console: [docs/SUBSCRIPTIONS.md](docs/SUBSCRIPTIONS.md).
In short:

1. In RevenueCat, create an entitlement named `sakina_swipe_pro`, attach the store products
   to it, and put them in the current offering as the Annual and Monthly
   packages. The paywall shows the store's own prices.
2. Put the Android app's **public** key (`goog_…`) in `AppConfig`. Never put a
   secret `sk_` key anywhere; the app refuses it.
3. Optionally copy `config/revenuecat.example.json` to `config/revenuecat.json`,
   which is gitignored, to replace keys for your own runs.

## Permissions

| Android permission | Used for |
| --- | --- |
| Internet, network state | Recitation downloads and purchases |
| Notifications, run at start-up, vibrate | Reminders; the app asks when one is switched on |
| Write storage (Android 10 and older) | Saving images to Downloads |
| Billing | Google Play purchases |

The advertising ID permission is removed in the manifest, and RevenueCat is told
not to collect device identifiers.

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
    tasbih/         the free dhikr counter
    library/        "Saved & Adhkar" and "Quran & Duas" screens
    prayers/        the user's prayer times, reminders and daily ticks
    share/          share image rendering and export
    reminders/      local daily notifications (shared by prayers)
    onboarding/     first-run flow
    settings/       preferences
    subscription/   Pro features, paywall and purchases
    history/        streaks and past days
    daily_widget/   the Android home-screen widget
    auth/           sign in, sign up and password reset
    sync/           backs up the user's data to their account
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

| Item       | State                                                               |
| ---------- | ------------------------------------------------------------------- |
| RevenueCat | Connected to Google Play; App Store key not set                     |
| Supabase   | Accounts and backup (docs/ACCOUNTS.md)                              |
| Firebase   | Not used; reminders are local notifications                         |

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
- Names, store listing and Play Console steps: [docs/PLAY_STORE.md](docs/PLAY_STORE.md).
- A custom domain for audio; the r2.dev address is rate-limited.
- Create the upload key and back it up (see *Release build*).
- Confirm you own the logo, or have the right to use it as a trade mark.
- Create the subscriptions in Play Console and App Store Connect, and test a
  real purchase, renewal, cancellation and restore with sandbox testers.
- `purchases_flutter` still applies the Kotlin Gradle plugin, which a future
  Flutter release may reject; update the package when it moves off it.
- iOS has been configured but not built (requires macOS).
