# Accounts: Supabase setup

Only a signed-in user can buy Sakina Pro. Everything else works without an
account. Accounts are email-and-password, and an emailed code proves the email
is real. Menu names in Supabase change now and then.

## How it works

| Step | What the app does | What Supabase sends |
| --- | --- | --- |
| Create an account | Email, then code, then a password | The **Magic Link** or **Confirm signup** email, with a code |
| Forgot password | Email, then code, then a new password | The **Reset Password** email, with a code |
| Sign in | Email and password | Nothing |
| Delete account | Settings > Account > Delete account | Nothing |

The code signs the user in, and the password is set on that session. Leaving the
screen before choosing a password signs the user out again.

A signed-in user's Supabase id is also the user id in RevenueCat, so Pro follows
the account to any device, and signing out takes it away from that device.
Restore purchases needs a signed-in user too.

## Set up the Supabase project

1. Create a project at <https://supabase.com> and pick a region near your users.
2. **Authentication > Sign In / Providers > Email**: switch Email on and keep
   *Confirm email* on. Keep the code length at **6** (the app expects it, see
   `CredentialRules.codeLength`), and the expiry short, for example 10 minutes.
3. **Authentication > Sign In / Providers**, password rules: minimum length
   **8**, and require letters and digits, as the app does.
4. **Authentication > Emails > Templates.** Three templates are sent in this
   flow: **Confirm signup**, **Magic Link** and **Reset Password**. A new address
   gets the first, an existing one the second. Show the code in all three:

   ```html
   <h2>Your Sakina Swipe code</h2>
   <p>Enter this code in the app:</p>
   <p style="font-size:28px;letter-spacing:6px"><strong>{{ .Token }}</strong></p>
   <p>It works once and expires soon. If you did not ask for it, ignore this email.</p>
   ```

   A template that shows `{{ .ConfirmationURL }}` instead sends a link, which
   the app cannot use.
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

6. **SQL Editor**: add the function behind *Delete account*. It deletes only the
   caller, and only a signed-in user can run it.

   ```sql
   create or replace function public.delete_my_account()
   returns void
   language sql
   security definer
   set search_path = public
   as $$
     delete from auth.users where id = auth.uid();
   $$;

   revoke all on function public.delete_my_account() from public, anon;
   grant execute on function public.delete_my_account() to authenticated;
   ```

7. **Project Settings > API Keys** (or **Data API**): copy the **Project URL**
   and the **publishable** key (`sb_publishable_…`; an older project may call it
   the *anon* key, which also works). Never put the **secret** or `service_role`
   key in the app or in Git.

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

Google's reviewers cannot receive an emailed code, so give them a ready account:
**Authentication > Users > Add user > Create new user**, an email address you
control and a password, with *Auto Confirm User* on. Put its credentials in Play
Console, *App content > App access*, and never in Git.

## Test it

1. Settings > Account > Sign in or create an account > Create an account.
2. Enter an email, press *Send code*, and read the code from the email.
3. Enter the code, choose a password, and check that you land signed in.
4. Sign out, then sign in with the password.
5. Forgot password: confirm the code arrives and the new password works.
6. Open the paywall signed out: the button says *Sign in to continue*.
7. In Supabase, **Authentication > Users** lists the account. *Delete account* in
   the app removes it.

## If something fails

| Symptom | Likely cause |
| --- | --- |
| "Accounts are not available" | A value is empty, or the app was only hot reloaded after changing it: stop and run again |
| No email arrives | The built-in mailer only sends to team members; add the Brevo SMTP sender, check that the sender is verified in Brevo, and look in spam |
| The email has a link, not a code | The template shows `{{ .ConfirmationURL }}` rather than `{{ .Token }}` |
| "Code is wrong or has expired" | The wrong code length (keep 6), an old code, or a second code that replaced it |
| "Too many attempts" | Supabase limits emails per address and per hour |
| Delete account fails | The SQL function in step 6 was not created |
