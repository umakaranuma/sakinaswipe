# Accounts and backup: Supabase setup

Everything except buying Sakina Pro works without an account. An account backs
up the user's data and brings it to their other devices, and only a signed-in
user can buy. Accounts are email-and-password, and an emailed code proves the
email is real. Menu names in Supabase change now and then.

## How it works

| Step | What the app does | What Supabase sends |
| --- | --- | --- |
| Create an account | Email, then code, then a password | The **Magic Link** or **Confirm signup** email, with a code |
| Forgot password | Email, then code, then a new password | The **Reset Password** email, with a code |
| Sign in | Email and password | Nothing |
| Delete account | Settings > your account > Delete account | Nothing |

The code signs the user in, and the password is set on that session. Leaving the
screen before choosing a password signs the user out again.

A signed-in user's Supabase id is also the user id in RevenueCat, so Pro follows
the account to any device, and signing out takes it away from that device.
Restore purchases needs a signed-in user too.

## What follows the account

| In the app | Table in Supabase | Rows per user |
| --- | --- | --- |
| The account's email | `profiles` | 1 |
| Focus, theme, text size and layers | `user_settings` | 1 |
| Saved texts | `bookmarks` | 1 |
| Last place in the Quran | `reading_positions` | 1 |
| Daily practice reminders | `reminders` | 3 |
| Prayer times, reminders for them | `prayer_times` | 1 per prayer |
| Today's prayer ticks and adhkar counts | `daily_ticks` | 1 per day |
| History behind the streaks | `daily_records` | 1 per day |
| Subscription (for you to look up) | `subscriptions` | 1 |

Look at them under **Table Editor**. The home-screen widget shows texts that
ship with the app, so it has nothing of the user's to store; Sakina Pro unlocks
it on any device.

The app always works from the phone, offline too, and `lib/features/sync/` copies
changes to the account a few seconds later, and when the app is opened or left.

| Situation | What happens |
| --- | --- |
| Signing in on a new phone | The account's data appears there |
| Data made before signing in | Added to the account. Where both have a value (a setting, a prayer time), the account's is kept |
| Two phones | Saved texts, ticks and history add up. For a setting or prayer time, the phone that syncs a change last wins |
| Sign out | The data is backed up, then removed from the phone |
| Sign out while offline | The data stays on the phone until it can be backed up; another person signing in removes it |
| Delete account | The account, every row above and the data on the phone are removed |

## Set up the Supabase project

1. Create a project at <https://supabase.com> and pick a region near your users.
2. **Authentication > Sign In / Providers > Email**: switch Email on and keep
   *Confirm email* on. Keep the code length at **6** (the app expects it, see
   `CredentialRules.codeLength`), and the expiry short, for example 10 minutes.
3. **Authentication > Sign In / Providers**, password rules: minimum length
   **8**, and require letters and digits, as the app does.
4. **Authentication > Emails > Templates.** Three templates are sent in this
   flow: **Confirm signup**, **Magic Link** and **Reset Password**. A new address
   gets the first, an existing one the second. Show the code in all three, with
   the branded templates in [email/](email/):

   | Template | Subject | Body |
   | --- | --- | --- |
   | Confirm signup | `Your Sakina Swipe code` | [signup_code.html](email/signup_code.html) |
   | Magic Link | `Your Sakina Swipe code` | [signup_code.html](email/signup_code.html) |
   | Reset Password | `Reset your Sakina Swipe password` | [reset_password.html](email/reset_password.html) |

   Their logo is loaded from `store/website/icon.png`, so publish that file with
   the website. A template that shows `{{ .ConfirmationURL }}` instead of
   `{{ .Token }}` sends a link, which the app cannot use.
5. **Email sender (Brevo).** Supabase's built-in mailer only emails your own
   team and allows a handful of emails an hour, so it is for trying the flow
   only. Before release, send through your own provider. Brevo's free plan allows
   about 300 emails a day.

   In Brevo (<https://www.brevo.com>):
   1. Create an account and finish its verification questions.
   2. **Senders, domains & dedicated IPs > Senders > Add a sender**: your name
      and the address the codes come from, then confirm the email Brevo sends.
      The address must be verified or Brevo refuses to send.
   3. Open the account menu at the top right, **SMTP & API > SMTP** tab. Note the
      **SMTP login**, and press **Generate a new SMTP key**. Copy it at once: it
      is shown only once. It is the SMTP *password*, not Brevo's API key.

   In Supabase, **Authentication > Emails > SMTP Settings**, switch on *Enable
   custom SMTP* and fill in:

   | Field | Value |
   | --- | --- |
   | Sender email | The address you verified in Brevo |
   | Sender name | `Sakina Swipe` |
   | Host | `smtp-relay.brevo.com` |
   | Port | `587` |
   | Username | The SMTP login from Brevo |
   | Password | The SMTP key you generated |

   Save, then raise the emails an hour under **Authentication > Rate Limits**
   (it starts at 30). A free Gmail address as sender can land in spam, because
   Gmail's own rules say only Google may send for it. For reliable delivery, use
   an address on a domain you own and add Brevo's DNS records (DKIM and DMARC).

6. **SQL Editor > New query**: paste all of
   [supabase/schema.sql](../supabase/schema.sql) and press **Run**. It creates
   the tables above and the function behind *Delete account*. Row level security
   lets a user reach only their own rows. Running the file again is safe, and
   accounts made earlier get their `profiles` row.

7. **Project Settings > API Keys** (or **Data API**): copy the **Project URL**
   and the **publishable** key (`sb_publishable_…`; an older project may call it
   the *anon* key, which also works). Never put the **secret** or `service_role`
   key in the app or in Git.

## Subscription records

Google Play and RevenueCat decide who has Pro, and the app asks RevenueCat. To
also see subscriptions beside your users, RevenueCat tells Supabase about each
change.

1. Make up a long secret, for example:

   ```powershell
   [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
   ```

2. In Supabase, **Edge Functions > Deploy a new function > Via editor**. Name it
   `revenuecat-webhook`, replace the sample with
   [index.ts](../supabase/functions/revenuecat-webhook/index.ts) and deploy.
3. In the function's settings, switch **Verify JWT** off: RevenueCat has no
   Supabase login, and the function checks the secret instead.
4. **Edge Functions > Secrets**: add `REVENUECAT_WEBHOOK_SECRET` with your
   secret. Keep it out of the app and Git.
5. In RevenueCat, **Integrations > Webhooks > Add new**:

   | Field | Value |
   | --- | --- |
   | URL | `https://<project ref>.supabase.co/functions/v1/revenuecat-webhook` |
   | Authorization header value | The same secret |
   | Environment | Production and sandbox |

6. Press **Send test event**: it should answer `200`. A row appears in
   `subscriptions` after a signed-in user's next purchase, renewal or
   cancellation.

## Put the values in the project

The Project URL and publishable key are defaults in
`lib/core/config/app_config.dart`, so every run and build uses them. To try
another project, copy the template (Git ignores the copy), fill it in and pass it:

```powershell
Copy-Item config/supabase.example.json config/supabase.json
```

```powershell
flutter run --dart-define-from-file=config/supabase.json
```

## Reviewer account

Google's reviewers cannot receive an emailed code and do not buy subscriptions,
so give them a ready account that already has Pro. Use an account made only for
them, not your own: they see its data and may delete it.

1. In Supabase, **Authentication > Users > Add user > Create new user**: an email
   address you control and a password, with *Auto Confirm User* on.
2. Sign in to that account once in the app, so RevenueCat learns about it.
3. Copy the account's **UID** from **Authentication > Users**. It is the
   RevenueCat App User ID.
4. In RevenueCat, press **Ctrl+K** and paste the UID to open that customer. Do
   not rely on the Customers lists: their default views show only people who have
   made a purchase, and they refresh every two hours. In the **Entitlements** card
   press **Grant**, choose `sakina_swipe_pro`, choose **Until date** and set a
   date well past the review (a year or more), then press **Grant**.
5. Close and reopen the app: Settings shows *Ends on* that date.

A [granted entitlement](https://www.revenuecat.com/docs/dashboard-and-metrics/customer-profile)
charges nothing and does not renew. Writing a row in the `subscriptions` table
does **not** give Pro: the app asks RevenueCat, never that table.

Put the credentials in Play Console, *App content > App access*, and never in
Git. Before each release, check that the account still signs in and has Pro. A
deleted and re-created account has a new UID, so grant it again.

## Test it

1. Settings > Sign in or create an account > Create an account.
2. Enter an email, press *Send code*, and read the code from the email.
3. Enter the code, choose a password, and check that you land signed in.
4. Sign out, then sign in with the password.
5. Forgot password: confirm the code arrives and the new password works.
6. Open the paywall signed out: the button says *Sign in to continue*.
7. Tick a prayer, save a card and change a prayer time. *Settings > your
   account > Backup* shows when it was saved, and the tables hold it.
8. Sign in to the same account on another phone (or reinstall): it all returns.
9. In Supabase, **Authentication > Users** lists the account. *Delete account* in
   the app removes it and its rows.

## If something fails

| Symptom | Likely cause |
| --- | --- |
| "Accounts are not available" | A value is empty, or the app was only hot reloaded after changing it: stop and run again |
| No email arrives | The built-in mailer only sends to team members; add the Brevo SMTP sender, check that the sender is verified in Brevo, and look in spam |
| The email has a link, not a code | The template shows `{{ .ConfirmationURL }}` rather than `{{ .Token }}` |
| "Code is wrong or has expired" | The wrong code length (keep 6), an old code, or a second code that replaced it |
| "Too many attempts" | Supabase limits emails per address and per hour |
| Delete account fails | `supabase/schema.sql` was not run (step 6) |
| Backup says it could not back up | No internet, or `supabase/schema.sql` was not run. The log of `flutter run` shows `Sync failed:` with the reason |
| No row in `subscriptions` | The webhook answers 401 (secret differs) or the purchase was made without signing in. RevenueCat lists each delivery under the webhook |
