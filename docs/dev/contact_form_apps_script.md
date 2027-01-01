# Contact form with Google Apps Script

## Why the form changed

The website is a static Flutter web app hosted on GitHub Pages, so it has no server of its own. The contact form used to build a `mailto:` link, which opened the visitor's mail program. Rob wanted visitors to be able to press Submit and send the message from the page. A Google Apps Script web app now receives the form and sends the email.

## From the Flutter form to Apps Script

The form is in `lib/pages/contact_page.dart`, and its data and settings are in `lib/data/contact.dart`. When an endpoint is configured, the form sends a POST with `Content-Type: application/x-www-form-urlencoded` and these ten fields:

| Field | Required | Maximum length kept by the script |
|---|---|---|
| `purpose` | Yes | 100 characters |
| `name` | Used by the original simple script | 201 characters |
| `firstName` | Yes | 100 characters |
| `lastName` | Yes | 100 characters |
| `email` | Yes | 254 characters; a longer address is rejected |
| `organization` | No | 200 characters |
| `phone` | No | 50 characters |
| `subject` | Yes | 200 characters |
| `message` | Yes | 5,000 characters |
| `website` | No | Honeypot; always empty for a real visitor |

The values are URL-encoded by the `http` package, for example:

```text
purpose=Funding+Support&name=Ada+Lovelace&firstName=Ada&lastName=Lovelace&email=ada%40example.com&organization=&phone=&subject=Hello&message=My+message&website=
```

### Compatibility with both versions of the script

The same form post works with both the original simple script and the hardened script in this repository. It sends `name`, `email`, and `message`, where `name` is the first name and last name joined by a space. It also sends `purpose`, `firstName`, `lastName`, `organization`, `phone`, and `subject`, plus the honeypot `website`. The hardened script uses the separate name fields when they are present and still accepts a submission containing only `name`, `email`, and `message`.

This compatibility covers the submitted fields only. The website confirms success only for a JSON response with `{"ok":true}`. If the original simple script sends the email but returns a different response, the page will report that it could not confirm sending, even though the email arrived. The original script also does not provide the hardened script's spam controls. Rob confirmed that the hardened `tools/apps_script/Code.gs` is now deployed.

### Why this content type

The Flutter form sends an HTTP POST with `Content-Type: application/x-www-form-urlencoded`. The [Fetch standard](https://fetch.spec.whatwg.org/#cors-safelisted-request-header) lists this content type, along with `text/plain` and `multipart/form-data`, as CORS-safelisted. A POST with only this header is sent directly, without an `OPTIONS` preflight request. `application/json` would trigger a preflight, and Apps Script web apps only handle `doGet` and `doPost`.

This form-encoded approach matches the version of the script that reads `e.parameter`, and Apps Script decodes the fields itself. The form sends no custom headers and no cookies.

After receiving a POST, a public Apps Script `/exec` deployment answers with HTTP 302 and redirects to a one-time URL where the [Content service](https://developers.google.com/apps-script/guides/content) returns the result. The browser follows the redirect automatically and changes the redirected request to GET. The POST itself has already been processed; the browser does not send it again. For the page to read the result, both the redirect and the final response need a CORS header such as `Access-Control-Allow-Origin`. The script cannot set that header itself; Google controls it.

What was checked:

- When the deployed `/exec` URL was first captured on January 1, 2027, a GET returned HTTP 403 without a CORS header, and Chrome blocked the page from reading it. Later the same day, a GET returned a 302 redirect followed by HTTP 200, and both responses included `Access-Control-Allow-Origin: *`. Chrome followed that redirect and read the response body. The web app must remain set to **Who has access** = **Anyone**.
- A local Chrome test of a form-encoded POST sent no preflight request. When both the 302 and the final response allowed cross-origin reads, Chrome followed the redirect with GET and read the JSON. When the initial response was a 403 without CORS headers, or the final response lacked CORS headers, Chrome failed the request.
- A published example from Google's developer community shows `Access-Control-Allow-Origin: *` on an Apps Script 302 redirect: [Google Apps Script curl behavior](https://dev.to/googleworkspace/youre-probably-using-curl-wrong-with-your-google-apps-script-web-app-1ed8). Developers have also reported reading JSON responses from simple POSTs to public Apps Script deployments.

The Google header check above used GET. Rob later tested live submissions to the deployment; see the live deployment checks in the repository's `docs/dev/contact_form_apps_script.md`. Send one successful message from the site after granting the script's permissions.

The website uses a normal CORS request and shows success only when it can read a 2xx response containing `{"ok":true}`. It does not use `mode: no-cors`, and it does not treat an unreadable response as a probable success. The browser gives the page the same error for a restricted deployment's 403, a CORS-blocked response, and a network failure, so treating that error as success would hide a deployment that rejects every visitor. In all of these cases, as well as for readable error responses, invalid JSON, and timeouts, the page keeps the visitor's text, says it could not confirm sending, and offers to open the message in the visitor's mail program.

### How doPost reads the request

1. It reads the known fields from `e.parameter`, which Apps Script fills in automatically for a form-encoded body.
2. If the request is not form-encoded and `e.postData.contents` holds a JSON object, it uses that object as a fallback.
3. If the `website` field is filled in, it returns success and sends nothing.
4. It checks the required fields, trims the values, rejects an invalid email address, and shortens fields that exceed the limits above. A request body over 50,000 characters is rejected outright.
5. It checks the rate limit and the remaining Google email quota, sends the email, and returns JSON.

A successful response is `{"ok":true}`. An error response is `{"ok":false,"error":"...","code":"..."}`. Apps Script returns errors with a normal HTTP status, so the website treats only `ok: true` as success. Opening the URL with GET runs `doGet`, which returns a small JSON message and never sends email.

## From Apps Script to email

The script uses `MailApp.sendEmail`. The only recipient is the `TO_ADDRESS` constant, set to `insulinplant@cacherefresh.com`. `insulinplant@cacherefresh.com` is an alias that forwards to Rob's main mailbox. The email is sent as **Insulin Plant site** from the Google account that deployed the script.

The subject is `<purpose>: <subject>`. For a minimal submission with only `name`, `email`, and `message`, the subject is `Other Questions: Website contact message`.

The body matches `ContactMessage.body`:

```text
Purpose: Funding Support
Name: Ada Lovelace
Email: ada@example.com
Organization: Example organization
Phone: 555 0100

The visitor's message.
```

The Organization and Phone lines are left out when those fields are empty. The email's `replyTo` is the visitor's email address, so pressing Reply answers the visitor. The visitor's address is not verified, so it may contain a typo or be falsified.

## Where the mail lands

The script executes as Rob's own Google account, so every contact message is sent from his account to his own alias, `insulinplant@cacherefresh.com`, which Gmail treats as self-mail. The message therefore appears in his main mailbox under Sent and under his existing alias label, rather than in the Inbox. Four test sends were verified to land this way.

Two remedies:

1. Create a Gmail filter for the subject "Insulin Plant Contact" that applies a dedicated, visible label. Note that the hardened script in this repository uses the subject format `<purpose>: <subject>`, for example `Funding Support: ...`, and does not include "Insulin Plant Contact". Once that script is deployed, filter on these subject beginnings instead: `subject:("Funding Support:" OR "Science Support:" OR "Other Questions:")`, together with `to:insulinplant@cacherefresh.com`.
2. Deploy the script from a separate Google account, so the mail arrives as external mail.

### Spam controls

- **Honeypot.** The `website` field is offstage, excluded from screen readers, and cannot receive keyboard focus. If a submission fills it in, the script returns success without sending anything.
- **Rate limit.** The script allows 5 send attempts in any rolling 60 seconds for the whole script. It stores recent times in `CacheService` and uses `LockService` so simultaneous requests cannot exceed the limit. Deployments of the same script project share this limit.

## Deploy the script

These steps create a new project. If you already deployed the original simple script, edit that existing project and follow **Redeploy after an edit** below so the website URL stays the same.

1. On a computer, open the browser and go to script.google.com. Sign in with the Google account that should send the emails.
2. Click **New project**.
3. At the top left, click **Untitled project**, type **Insulin Plant contact form**, and click **Rename**.
4. In the editor, click inside the file named **Code.gs**. Select everything in it and delete it.
5. Open `tools/apps_script/Code.gs` in this repository, copy the entire file, and paste it into the editor.
6. Save with Ctrl+S (Command+S on a Mac), or click the save icon above the editor.
7. In the toolbar above the editor, open the function menu next to **Run** and choose **authorizeContactForm**. Click **Run**. This function does not send an email.
8. If Google asks for authorization, click **Review permissions**, choose your account, and click **Allow** for the email permission. If Google shows an **unverified app** warning, continue only because this is your own script: click **Advanced**, then the link to go to your project, then **Allow**.
9. At the top right, click **Deploy**, then **New deployment**.
10. Next to **Select type**, click the gear icon and choose **Web app**.
11. Set **Description** to **Contact form**. Set **Execute as** to **Me**. Set **Who has access** to **Anyone**.
12. Click **Deploy**. If Google shows **Authorize access**, click it and allow access the same way as in step 8.
13. Under **Web app**, click **Copy**. The copied URL ends in `/exec`. Do not use the test URL, which ends in `/dev`, because only editors of the script can open it.
14. Open a new browser tab and paste the copied URL. The page should show `{"ok":true,"service":"Insulin Plant contact form"}`. This check does not send an email.
15. On a new feature branch of the website repository, open `lib/data/contact.dart` and paste the URL as the `defaultValue` of `contactEndpoint`. The currently deployed URL is already there; change it only if you created a new deployment with a different URL. Open a pull request into `development`. The live site changes after Rob releases `development` to `sanctuary`.
16. On the updated site, open **Contact** and send one test message. Check that it arrived and that replying to it addresses the visitor's email.

### Redeploy after an edit

1. Update `tools/apps_script/Code.gs` in the repository first.
2. Go to script.google.com and open **Insulin Plant contact form**.
3. Replace the contents of the editor with the updated file and save.
4. Click **Deploy**, then **Manage deployments**.
5. Select the existing web app deployment and click the pencil icon (**Edit**).
6. Open the **Version** menu and choose **New version**.
7. Check that **Execute as** is **Me** and **Who has access** is **Anyone**, then click **Deploy**. The existing `/exec` URL stays the same, so the website does not need another change.
8. If the edit added a permission, run **authorizeContactForm** again and allow it before deploying.

## Point the website at the web app

The deployed web app URL is already set in `lib/data/contact.dart`. To change it:

1. Open `lib/data/contact.dart`.
2. Change the `defaultValue` of `contactEndpoint` to the new `/exec` URL:

   ```dart
   const contactEndpoint = String.fromEnvironment(
     'CONTACT_ENDPOINT',
     defaultValue: 'https://script.google.com/macros/s/DEPLOYMENT_ID/exec',
   );
   ```

3. To point a single build elsewhere, pass `--dart-define=CONTACT_ENDPOINT=...` to `flutter build web`. That overrides the default for that build only. The current GitHub Actions workflow does not pass this option.
4. Merge the change through a feature branch into `development`, then release it to `sanctuary`. The value is compiled into the site, so it takes effect with the next build.

If `contactEndpoint` is an empty string, either as the default or as a build override, the form keeps its original behavior and opens the visitor's mail program. When the endpoint is set, the Submit button is disabled while sending. Success shows "Thanks, your message was sent" and clears the form. If sending fails, the visitor's text stays in the form and a button offers to open the same message in their mail program.

## Live deployment checks

Rob tested the live deployment:

- The endpoint in `lib/data/contact.dart` exactly matches Rob's deployment. No change is needed.
- `doGet` returns `{"ok":true,"service":"Insulin Plant contact form"}`, confirming that the hardened version is deployed.
- An invalid email address returns `{"ok":false,...,"code":"invalid"}`.
- A filled `website` honeypot returns `{"ok":true}` and sends nothing.
- Every real send returned `server_error`. The hardened script uses MailApp, LockService, and CacheService, which need authorization that the original GmailApp-only script never requested. Rob is running `authorizeContactForm` in the editor to grant it.

Troubleshooting: if sends fail with `server_error` right after deploying a new version, run `authorizeContactForm` once from the editor and accept the permission prompt.

## Submit button states

While sending, the button is disabled and shows a small progress indicator and **Sending**. On success it turns orange and shows **Submitted**, and remains disabled to prevent sending the same message twice. Editing any field returns it to **Submit**. On failure it returns to **Submit** and shows the error and the mailto fallback. The orange colors are defined in `lib/theme.dart` for both light and dark themes.
## Where the script lives

The source is `tools/apps_script/Code.gs`. Google keeps its own copy in the Apps Script project. Merging a change into this repository does not update that copy: paste the update into Apps Script and deploy a new version by hand. If you edit the script in Google's editor, copy that change back into the repository.

## Limits and gotchas

- Each email sent by this script counts against the daily quota of the Google account that deployed it. As checked on January 1, 2027, Google lists 100 email recipients per day for consumer accounts and 1,500 per day for Google Workspace accounts. Trial accounts can have lower limits, and Google can change these numbers. See [Google's Apps Script quotas](https://developers.google.com/apps-script/guides/services/quotas). If the quota runs out, the form keeps the visitor's text and offers the mail program fallback.
- The web app must be deployed with **Execute as** set to **Me** and **Who has access** set to **Anyone**. Otherwise Google rejects anonymous visitors.
- The `/exec` URL is not a credential, but do not advertise it. Anyone who has it can submit messages to the fixed project address.
- There is no spam filtering beyond the honeypot and the rate limit.
- The rate limit is shared by all visitors, so a burst of spam can temporarily block real messages. Apps Script caches are best effort, and Google may clear a cached value early.
- If the page times out after 30 seconds, the email may still have been sent. The failure message says that sending could not be confirmed.
- A Google Workspace administrator can prevent web apps from being set to **Anyone**. In that case, the administrator must allow it, or another account must deploy the script.
