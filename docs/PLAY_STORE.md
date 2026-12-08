# Publishing Sakina Swipe on Google Play

Checked on 5 December 2026. Google changes these rules often, so Play Console
has the final word.

## 1. Names

Use these everywhere, spelled exactly the same.

| What | Value | Can it change later? |
| --- | --- | --- |
| Play Store title (30 characters max) | `Sakina Swipe: Dua & Adhkar` (26) | Yes |
| Name under the icon | `Sakina Swipe` (already set) | Yes |
| Package name | `com.fynux.sakina` (already set) | **Never** |
| iOS bundle ID | `com.fynux.sakina` (already set) | Not after the first upload |
| Developer name shown on Play | `Fynux` | Yes |
| Support email | `fynux.bussiness@gmail.com` (public) | Yes |
| Developer website | `https://fynux-web.vercel.app/` | Yes |
| Version | `1.0.0+1` in `pubspec.yaml` | Raise the number after `+` for every upload |

### Package name

`com . fynux . sakina` reads as *domain ending . company . app*.

* Lowercase letters, digits, underscores and dots only; each part starts with a
  letter.
* It is permanent. It cannot be edited, deleted or reused after the app is
  created.
* No public Play listing uses `com.fynux.sakina`. Play Console makes the final
  check when you create the app.
* The matching domain (`fynux.com`) is not needed to publish. If it becomes
  yours later, the website and policy can move there.

### Subscription names

How to create these and connect RevenueCat: [SUBSCRIPTIONS.md](SUBSCRIPTIONS.md).

| Where | Item | Value |
| --- | --- | --- |
| Play Console | Subscription product ID | `sakina_pro` |
| Play Console | Subscription name | `Sakina Pro` |
| Play Console | Base plan, yearly | `annual` |
| Play Console | Base plan, monthly | `monthly` |
| Play Console | Free trial offer on `annual`, 7 days | `trial-7d` |
| RevenueCat | Entitlement (the app expects this) | `sakina_swipe_pro` |
| RevenueCat | Offering, marked current | `default` |
| RevenueCat | Packages | Annual and Monthly |

Product IDs start with a lowercase letter or digit, allow `_` and `.`, and are
40 characters at most. Base plan IDs allow only lowercase letters, digits and
hyphens. Neither can be reused, so create them carefully.

The prices in the pretend checkout ($29.99 a year, $4.99 a month) are
placeholders. Choose the real ones in Play Console.

## 2. What is already on Play

* **"Sakina" is crowded.** Searching it shows many apps, among them *Sakina:
  Adhkar & Duʼa*, *Sakina: Quran, Athan & Prayer*, *Sakina: Ruqyah, Quran &
  Dhikr* and *Sakina: Quran & Hadith Mood*.
* **No app called "Sakina Swipe" turned up** on Play or in a web search. Keep
  the name, and always write both words. This is not a trade mark search; do one
  before spending money on the brand.
* **Strong competitors:** *Dua & Azkar* (1M+ downloads, 4.8), *Dua & Zikr
  (Hisnul Muslim)* by Greentech (4.9) and *Dhikr & Dua* by Life With Allah
  (4.9). Do not expect to rank for "dua" at launch.
* **Where this app differs:** a one-card swipe feed, the Quran and Hisn
  al-Muslim in one calm reader, no ads, and no account needed to read.
* **Common elsewhere, missing here:** calculated prayer times, a tasbih counter
  and more languages. See [ROADMAP.md](ROADMAP.md).

## 3. Store listing, ready to paste

**Title**

```
Sakina Swipe: Dua & Adhkar
```

**Short description** (80 characters max)

```
Daily duas, adhkar, the Quran and Hisn al-Muslim in a calm, simple reader.
```

**Full description** (4,000 characters max)

```
Sakina Swipe is a calm companion for daily remembrance. Swipe through duas, adhkar and short hadith, read the Quran and keep your routines, with no ads and no sign-up.

Read and listen
• Nearly 200 duas, adhkar and short hadith with Arabic, English and the source
• Duas from the Quran, and topics such as protection, prayer, family and travel
• A different order every day
• Recitations on selected cards, which play offline once downloaded
• The whole Quran: 114 surahs in Arabic with Pickthall's English, by surah or juz
• Hisn al-Muslim (Fortress of the Muslim): 132 chapters, searchable by topic

Your day
• Morning, evening, before sleep and after prayer routines with a repeat counter
• Enter your prayer times, get reminders and tick off each prayer
• A tasbih counter
• Save the texts you want to return to
• An optional free account backs up your prayers, streaks and saved texts

Share
• Share a text as an image or as words, or save the image to your phone

Reading works offline.

Sakina Pro (optional subscription)
• Streaks and history of your prayers and adhkar
• Four extra reading themes
• Images without the app watermark
• A daily dua widget for your home screen

The Quran, duas, prayers, reminders and recitations stay free. Subscriptions renew automatically until you cancel in Google Play.

Credits
Quran text: Tanzil Project (CC BY 3.0). English: Marmaduke Pickthall. Hisn al-Muslim data: OpenDua (CC BY 4.0). Recitation: Muhammad Jumah for OpenDua (CC BY 4.0).
```

Do not add words such as "best", "#1", "free" or "new" to the title, icon or
short description, and no emojis in the title. Do not claim that the app treats
anxiety or any other condition, and do not claim that it calculates prayer
times.

| Setting | Choose |
| --- | --- |
| App or game | App |
| Free or paid | Free (Pro is sold inside the app; a free app cannot become paid) |
| Category | Books & Reference |
| Default language | English |

### Graphics

Everything to upload is in `store/play/`.

| Asset | Requirement | File |
| --- | --- | --- |
| App icon | 512 × 512 PNG, 32-bit with alpha, 1 MB max | `icon_512.png` |
| Feature graphic | 1024 × 500, JPEG or PNG without alpha; required | `feature_graphic.png` |
| Phone screenshots | 2 to 8, 9:16 or 16:9, each side 320 to 3840 px | `phone/01…05.png` (1080 × 1920) |

Upload the screenshots in number order: swipe feed, Quran, dua book, prayers,
sharing.

To rebuild them after the app changes, capture the screens on a 1080 × 2400
emulator into `store/play/raw/`, adjust the headlines in
`tool/make_store_images.py` if needed, and run `python tool/make_store_images.py`.

## 4. Developer account

* One-time fee of US$25. You must be 18 or older.
* Choose **Personal**: Fynux is not a registered business. `Fynux` can still be
  the developer name on the store, but your legal name is shown too.
* The two types compared:

| | Personal | Organization |
| --- | --- | --- |
| Needs | Your identity | A registered business with a free D-U-N-S number |
| Shown publicly | Legal name, country, email; **your full address once you sell anything** | Business name, D-U-N-S, address, email, phone |
| Before going live | Closed test with 12 testers for 14 days in a row | That test rule is for personal accounts |

* To sell Pro you also need a merchant account. Check that Google supports
  merchants in your country before you start.
* Finish identity verification, and check the Play Console home page for
  anything about package name registration.

## 5. Steps, in order

1. Create and verify the developer account and the merchant account.
2. Publish the pages in `store/website/`. On the Fynux website, copy the folder's
   files into `public/sakina-swipe/` of its Next.js project and deploy; the
   policy is then at
   `https://fynux-web.vercel.app/sakina-swipe/privacy.html`. Any other public
   web host works too. Open the address in a private window to check it. **The
   app also has to link to the policy**; the Terms and Privacy links on the
   paywall are not connected yet.
3. Create the upload key: `python tool/create_upload_key.py --generate-password`
   ([details](SUBSCRIPTIONS.md#2-release-signing)). Keep the key and its password
   backed up and out of Git.
4. In Play Console, *Create app* with the names above.
5. Build the upload file: `flutter build appbundle --release`
6. Upload it to **internal testing**. Play needs an uploaded build with billing
   before subscriptions can be created.
7. Create `sakina_pro` and its base plans, connect Play to RevenueCat, put the
   public `goog_` key in `AppConfig`, rebuild with a higher version
   number and test with licence testers: buy, cancel, restore.
8. Fill in *App content* (below) and the store listing.
9. Run the closed test if your account requires it, then apply for production.
10. Release.

## 6. App content forms

| Form | Answer for this app |
| --- | --- |
| Privacy policy | The public address of `privacy.html` |
| Ads | No |
| Sign-in details (app access) | **Yes**, part of the app is restricted: Pro needs a signed-in account and a subscription. Give the reviewer account |
| Content rating | Answer the questionnaire truthfully; there is no violence, gambling or user chat |
| Target audience | 13 and older (including children adds the Families rules) |
| Financial features | None |
| Health | No health features |
| News, government app | No |

Google's reviewers do not buy subscriptions or use free trials, so they need
another way into Pro. **The app has none yet:** add a reviewer access code before
submitting, and put these lines in Play's instructions field, next to the
username and password of the reviewer account:

```
Reading, prayers and reminders need no account.
Streaks & history, four reading themes, images without watermark and the home-screen widget need Sakina Pro, which only a signed-in user can buy.
To sign in: Settings > Sign in or create an account, then use the email and password above.
```

Create that reviewer account first (docs/ACCOUNTS.md, *Reviewer account*): a real
email address you control, with a password, and Play's own instructions field
holds the credentials. A reviewer cannot receive the emailed code of a new
account, so give a ready account and do not ask them to register.

Keep the code out of Git, the store listing and screenshots.

### Data safety

Without an account, prayer ticks, history, bookmarks and settings stay on the
phone. A signed-in user's are backed up to Supabase, so declare:

| Data type | What it is | Required or optional | Purposes |
| --- | --- | --- | --- |
| Personal info: email address, user IDs | The account | Optional | App functionality, account management |
| Personal info: political or religious beliefs | Prayer ticks, adhkar counts, streaks | Optional | App functionality |
| App activity: other user-generated content, other actions | Prayer names and times, saved texts, reading position, settings | Optional | App functionality |
| Financial info: purchase history | Subscriptions, through RevenueCat | Required | App functionality, analytics |
| Device or other IDs | The installation ID RevenueCat creates | Required | App functionality, analytics |

For each: **collected**, not shared (Supabase and RevenueCat work for you as
service providers), not processed only in memory, and encrypted in transit.

Religious belief is sensitive data in many privacy laws. Publish the updated
privacy policy before releasing a build that backs it up.

Check this against
[RevenueCat's guide](https://www.revenuecat.com/docs/platform-resources/google-platform-resources/google-plays-data-safety)
and any warning Play Console shows. That guide requires only purchase history;
the ID is declared too because Google's definition of *Device or other IDs*
includes installation IDs. The app removes the advertising ID.

**Account deletion.** Because the app creates accounts, Play asks for a way to
delete one. In *App content > Data deletion* give the in-app route (Settings > your account > Delete account) and this web address:
`https://fynux-web.vercel.app/sakina-swipe/privacy.html#delete-account`.
Declare that deleted data is removed, except what law requires to be kept.

## 7. Before you submit

* A qualified person reviews the religious texts and listens to every recitation.
* Every item under *Before store release* in the [README](../README.md).
* The app must target Android 16 (API 36). It does.

## Sources

* [Create and set up your app](https://support.google.com/googleplay/android-developer/answer/9859152)
* [Developer account information](https://support.google.com/googleplay/android-developer/answer/13628312)
* [Registration fee](https://support.google.com/googleplay/android-developer/answer/6112435)
* [Testing rules for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
* [Metadata policy](https://support.google.com/googleplay/android-developer/answer/9898842)
* [Graphics requirements](https://support.google.com/googleplay/android-developer/answer/9866151)
* [Subscription product IDs](https://support.google.com/googleplay/android-developer/answer/140504)
* [Target API level](https://support.google.com/googleplay/android-developer/answer/11926878)
* [Package name registration](https://support.google.com/googleplay/android-developer/answer/16984799)
