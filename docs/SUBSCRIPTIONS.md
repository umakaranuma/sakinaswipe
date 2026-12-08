# Setting up Sakina Pro: Google Play and RevenueCat

Checked against Google's and RevenueCat's documentation on 5 December 2026.
Menu names change now and then.

## The order

1. **Play Console:** payments profile, first upload, subscription (Part B).
2. **Connect RevenueCat to Play** (Part C).
3. **Put RevenueCat's public key in the project** (Part D). No Dart code
   changes.
4. **Test** with real Play accounts (Part E).

## How the pieces connect

```
App ──► RevenueCat SDK ──► Google Play Billing      (the user pays Google)
 ▲              │
 │              ▼
 └──── RevenueCat server ◄──► Google Play
        "is Pro active?"       service account: RevenueCat reads purchases
                               notifications:   Google reports changes
```

These names must match exactly:

| Google Play | RevenueCat |
| --- | --- |
| Subscription `sakina_pro` | |
| Base plan `annual` | Product `sakina_pro:annual`, in package **Annual** |
| Base plan `monthly` | Product `sakina_pro:monthly`, in package **Monthly** |
| | Both products attached to entitlement `sakina_swipe_pro` |
| | Both packages in offering `default`, set as the default |
| Package name `com.fynux.sakina` | Google Play app in the project |

## Part A (optional): try it today with RevenueCat's Test Store

No Play Console setup is needed. Purchases are simulated, in debug builds only.

1. Create an account and a project at <https://app.revenuecat.com>. A new project
   comes with a Test Store.
2. **Product catalog > Entitlements > New entitlement**: identifier
   `sakina_swipe_pro`. A new project may already have it.
3. **Product catalog > Products**: in the Test Store, have one yearly and one
   monthly subscription. Attach both to `sakina_swipe_pro`.
4. **Product catalog > Offerings**: offering `default` with an **Annual** and a
   **Monthly** package holding those products. Make it the default offering.
5. Copy the Test Store key (`test_…`) from **API keys**.
6. Create your local key file, which Git ignores:

   ```powershell
   Copy-Item config/revenuecat.example.json config/revenuecat.json
   ```

7. Put the key in `REVENUECAT_TEST_KEY`, then run:

   ```powershell
   flutter run --dart-define-from-file=config/revenuecat.json
   ```

8. Open *Settings > Sakina Pro*, buy a plan and check that Pro unlocks.

## Part B: Google Play Console

### 1. Payments profile

**Settings > Payments profile > Create payments profile.** It needs your legal
name, address (no PO box), a support email and a card statement name such as
`SAKINA PRO`. Check first that your country is in Google's list of merchant
locations. The country cannot be changed later, and your bank account must be in
the same one.

### 2. Release signing

Create the upload key once:

```powershell
python tool/create_upload_key.py --generate-password
```

Leave out `--generate-password` to choose the password yourself.

It saves the key as `android/sakina-upload.jks` and writes
`android/key.properties`. Git ignores both. Gradle signs release builds with
that key. Without the file, `flutter run --release` falls back to the debug key and
`flutter build appbundle` stops with an error.

Because Git ignores them, a fresh clone does not have these files, and
`git clean -x` or deleting the project folder removes them. Back up the key file
and password somewhere safe, outside this computer. On another computer, copy
the key file into `android/` and run the script again.

### 3. Upload a build to internal testing

Play only allows subscriptions after it has received a build with billing.

1. Build. This first upload needs no RevenueCat key:

   ```powershell
   flutter build appbundle --release
   ```

2. **Test and release > Testing > Internal testing > Create new release.**
   Accept Play App Signing and upload
   `build/app/outputs/bundle/release/app-release.aab`.
3. Add your testers' Gmail addresses, then roll the release out.

Every later upload needs a higher number after `+` in `pubspec.yaml`
(`1.0.0+2`, `1.0.0+3`, …).

### 4. Create the subscription

**Monetize with Play > Products > Subscriptions > Create subscription.**

| Field | Value |
| --- | --- |
| Product ID | `sakina_pro` |
| Name | `Sakina Pro` |

Under *Edit subscription details*, add up to four benefits:

* `Streaks and history`
* `Four extra reading themes`
* `Images without the app watermark`
* `Daily dua home-screen widget`

Product and base plan IDs can never be changed or reused.

### 5. Base plans

**Add base plan**, once for each:

| Field | Yearly | Monthly |
| --- | --- | --- |
| Base plan ID | `annual` | `monthly` |
| Type | Auto-renewing | Auto-renewing |
| Billing period | Yearly | Monthly |
| Grace period, account hold | Keep the defaults | Keep the defaults |

Under *Price and availability*, choose the countries and set your price (the
app's pretend checkout shows $29.99 and $4.99 as placeholders). **Save**, then
**Activate** each plan. The app shows whatever price Google returns.

### 6. Free trial (optional)

**Add offer** on the `annual` base plan:

| Field | Value |
| --- | --- |
| Offer ID | `trial-7d` |
| Eligibility | New customer acquisition, *Never had this subscription* |
| Phase | Free trial, 7 days |

**Save** and **Activate**. The paywall shows the trial only to people Google
says are eligible.

## Part C: connect RevenueCat to Google Play

### 7. Add the app in RevenueCat

Create an account and project at <https://app.revenuecat.com> if Part A was
skipped. Under **Apps and providers**, add a **Google Play** app with package
name `com.fynux.sakina`.

### 8. Service account

This lets RevenueCat read your purchases. Follow
[RevenueCat's credentials guide](https://www.revenuecat.com/docs/service-credentials/creating-play-service-credentials):

1. Create or pick a Google Cloud project.
2. Run RevenueCat's script from that guide in Google Cloud Shell, with your
   project ID. It creates the service account and `revenuecat-key.json`.
3. Download the file, then delete the Cloud Shell copy:
   `rm ~/revenuecat-key.json`.

### 9. Give it access in Play Console

**Users and permissions > Invite new users.** Enter the `client_email` found in
the JSON file, add Sakina Swipe under app permissions, and grant these account
permissions:

* View app information and download bulk reports (read-only)
* View financial data, orders, and cancellation survey responses
* Manage orders and subscriptions
* Manage store presence

### 10. Upload the file to RevenueCat

In the Google Play app's settings, add the JSON under **Service Account
Credentials JSON** and save. **It can take up to 36 hours to work.** Saving a
small change to the subscription's description in Play Console often speeds it
up. Afterwards keep the file in a password manager or delete it. Never put it in
the project.

### 11. Real-time notifications

1. In the same RevenueCat page, press **Connect to Google** and copy the Pub/Sub
   topic ID.
2. In Play Console, **Monetize with Play > Monetization setup > Real-time
   developer notifications**: paste it, choose *Subscriptions, voided purchases,
   and all one-time products*, and save.
3. Press **Send test notification**. RevenueCat should show *Last received*.

### 12. Products, entitlement and offering

1. **Product catalog > Products**: import or add `sakina_pro:annual` and
   `sakina_pro:monthly` for the Google Play app.
2. **Entitlements > `sakina_swipe_pro`**: attach both.
3. **Offerings > `default`**: add `sakina_pro:annual` to the **Annual** package
   and `sakina_pro:monthly` to the **Monthly** package. It must be the default
   offering.

## Part D: the key in the project

### 13. Public key and final build

The Google Play app's public key (`goog_…`, from **Apps > Sakina Swipe (Play
Store) > Public API Key**) is built into `lib/core/config/app_config.dart`, next
to the entitlement name, which must match your entitlement's identifier
(`sakina_swipe_pro`). Every build, `flutter run` included, therefore takes
payments through Google Play. No key file is needed.

Raise the number after `+` in `pubspec.yaml`, then build and upload to internal
testing as in step 3:

```powershell
flutter build appbundle --release
```

Only a signed-in user can buy; the accounts are set up in
[ACCOUNTS.md](ACCOUNTS.md).

To replace a key for one run, or to get the pretend checkout, see *Payments* in
the [README](../README.md#payments).

## Part E: test real purchases

1. **License testing** (from the Play Console account menu: **Manage account >
   Play apps settings > Monetization settings > License testing**): add the
   testers' email list and save. They are not charged.
2. On a real Android phone with a screen lock, signed in to Google Play with a
   tester account, open the internal testing opt-in link, accept, and install
   from Play.
3. In RevenueCat, switch on **View sandbox data**.

| Check | Expected |
| --- | --- |
| Open the paywall | Both plans with your Play prices; trial on yearly |
| Cancel at Google's payment sheet | Nothing unlocks |
| Pay with the test card that declines | An error; nothing unlocks |
| Pay with the test card that approves | Pro unlocks; the purchase shows in RevenueCat |
| *Settings > Manage subscription* | Opens Google Play, where it can be cancelled |
| Reinstall, then *Restore purchases* | Pro returns |
| Wait after cancelling | Pro ends |

Test subscriptions renew fast: a month lasts 5 minutes and a year 30 minutes, at
most six times.

## If something fails

| Symptom | Likely cause |
| --- | --- |
| No plans, or an error loading them | Base plans not active, offering not default, or credentials still pending |
| "Invalid Play Store credentials" | Wait up to 36 hours; check the four permissions |
| Item not available | The tester has not accepted the opt-in link, or the country is not selected |
| Nothing can be bought in a release | The built-in `goog_` key was removed, or emptied with `--dart-define=REVENUECAT_ANDROID_KEY=` |
| Debug build ignores the real store | A `REVENUECAT_TEST_KEY` is set (for example in `config/revenuecat.json`); a debug build prefers it |
| `DEVELOPER_ERROR` when paying ("not configured for billing", "ensure the app is signed correctly") | Normal for a build made on your computer: Play only sells to the copy it signed. Install from Play (internal testing). "Ensure the specific App version has been published" means that version number is not live on a track |
| Install from the computer fails | The copy installed earlier is signed with another key: uninstall it first |

## Keys: what may go where

| Key | In the app? |
| --- | --- |
| `goog_…` public key | Yes, built into `AppConfig` |
| `test_…` Test Store key | Debug builds only |
| `sk_…` secret key | **Never** |
| `revenuecat-key.json`, upload key, passwords | **Never**, and never in Git |

## Before sending the app for review

* Give Google's reviewers an account that already has Pro (see
  [ACCOUNTS.md](ACCOUNTS.md#reviewer-account)).

## Sources

* [Create and manage subscriptions](https://support.google.com/googleplay/android-developer/answer/140504)
* [Create a payments profile](https://support.google.com/googleplay/android-developer/answer/7161426)
* [License testing](https://support.google.com/googleplay/android-developer/answer/6062777)
* [RevenueCat: Play service credentials](https://www.revenuecat.com/docs/service-credentials/creating-play-service-credentials)
* [RevenueCat: Google notifications](https://www.revenuecat.com/docs/platform-resources/server-notifications/google-server-notifications)
* [RevenueCat: Entitlements](https://www.revenuecat.com/docs/getting-started/entitlements) and [Offerings](https://www.revenuecat.com/docs/offerings/overview)
* [RevenueCat: Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store) and [testing on Google Play](https://www.revenuecat.com/docs/test-and-launch/sandbox/google-play-store)
