# Contact form Apps Script

This folder contains the Google Apps Script web app that receives the website's contact form and emails the message to `insulinplant@cacherefresh.com`. That address is an alias that forwards to Rob's main mailbox.

For how the pieces fit together, see [the developer documentation](../../docs/dev/contact_form_apps_script.md).

## Deploy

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

## About the web app URL

The `/exec` URL is not a password or a credential. It does not give anyone access to your Google account or your mailbox. It only lets anyone who has it submit the contact form, which can only send email to the fixed project address. Anyone can still find it in the published website's code, but do not advertise it separately. If it is being abused, open **Deploy**, then **Manage deployments**, edit the deployment and restrict access, or archive that deployment. Creating a new deployment gives a new URL, which must then be put into the website.

## Redeploy after editing the script

Saving the editor does not change the deployed web app. Publish a new version:

1. Update `tools/apps_script/Code.gs` in the repository first.
2. Go to script.google.com and open **Insulin Plant contact form**.
3. Replace the contents of the editor with the updated file and save.
4. Click **Deploy**, then **Manage deployments**.
5. Select the existing web app deployment and click the pencil icon (**Edit**).
6. Open the **Version** menu and choose **New version**.
7. Check that **Execute as** is **Me** and **Who has access** is **Anyone**, then click **Deploy**. The existing `/exec` URL stays the same, so the website does not need another change.
8. If the edit added a permission, run **authorizeContactForm** again and allow it before deploying.

Do not use **New deployment** for routine updates. That creates a different URL.

## Test the deployment

Open the `/exec` URL in a browser, preferably in a private window so you see what a visitor sees. You should see `{"ok":true,"service":"Insulin Plant contact form"}`. This runs `doGet` and sends no email. If you see a Google sign-in page or an access error, check that **Execute as** is **Me** and **Who has access** is **Anyone**.

## Email quota

Each email sent by this script counts against the daily quota of the Google account that deployed it. As checked on January 1, 2027, Google lists 100 email recipients per day for consumer accounts and 1,500 per day for Google Workspace accounts. Trial accounts can have lower limits, and Google can change these numbers. See [Google's Apps Script quotas](https://developers.google.com/apps-script/guides/services/quotas). If the quota runs out, the form keeps the visitor's text and offers the mail program fallback.

## How the browser sends the form

The Flutter form sends an HTTP POST with `Content-Type: application/x-www-form-urlencoded`. The [Fetch standard](https://fetch.spec.whatwg.org/#cors-safelisted-request-header) lists this content type, along with `text/plain` and `multipart/form-data`, as CORS-safelisted. A POST with only this header is sent directly, without an `OPTIONS` preflight request. `application/json` would trigger a preflight, and Apps Script web apps only handle `doGet` and `doPost`.

This form-encoded approach matches the version of the script that reads `e.parameter`, and Apps Script decodes the fields itself. The form sends no custom headers and no cookies.

After receiving a POST, a public Apps Script `/exec` deployment answers with HTTP 302 and redirects to a one-time URL where the [Content service](https://developers.google.com/apps-script/guides/content) returns the result. The browser follows the redirect automatically and changes the redirected request to GET. The POST itself has already been processed; the browser does not send it again. For the page to read the result, both the redirect and the final response need a CORS header such as `Access-Control-Allow-Origin`. The script cannot set that header itself; Google controls it.

What was checked:

- When the deployed `/exec` URL was first captured on January 1, 2027, a GET returned HTTP 403 without a CORS header, and Chrome blocked the page from reading it. Later the same day, a GET returned a 302 redirect followed by HTTP 200, and both responses included `Access-Control-Allow-Origin: *`. Chrome followed that redirect and read the response body. The web app must remain set to **Who has access** = **Anyone**.
- A local Chrome test of a form-encoded POST sent no preflight request. When both the 302 and the final response allowed cross-origin reads, Chrome followed the redirect with GET and read the JSON. When the initial response was a 403 without CORS headers, or the final response lacked CORS headers, Chrome failed the request.
- A published example from Google's developer community shows `Access-Control-Allow-Origin: *` on an Apps Script 302 redirect: [Google Apps Script curl behavior](https://dev.to/googleworkspace/youre-probably-using-curl-wrong-with-your-google-apps-script-web-app-1ed8). Developers have also reported reading JSON responses from simple POSTs to public Apps Script deployments.

The Google header check above used GET. Rob later tested live submissions to the deployment; see [live deployment checks](../../docs/dev/contact_form_apps_script.md#live-deployment-checks). Send one successful message from the site after granting the script's permissions.

The website uses a normal CORS request and shows success only when it can read a 2xx response containing `{"ok":true}`. It does not use `mode: no-cors`, and it does not treat an unreadable response as a probable success. The browser gives the page the same error for a restricted deployment's 403, a CORS-blocked response, and a network failure, so treating that error as success would hide a deployment that rejects every visitor. In all of these cases, as well as for readable error responses, invalid JSON, and timeouts, the page keeps the visitor's text, says it could not confirm sending, and offers to open the message in the visitor's mail program.

## Limits

There is no spam filtering beyond the hidden honeypot field and the rate limit of 5 send attempts per minute across the whole script. A bot that posts directly to the web app and leaves the honeypot empty can still send messages up to that limit.

## Troubleshooting

If sends fail with `server_error` right after deploying a new version, run `authorizeContactForm` once from the editor and accept the permission prompt.
