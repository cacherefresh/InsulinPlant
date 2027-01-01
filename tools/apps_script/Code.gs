/**
 * Insulin Plant contact form handler (single-file Google Apps Script web app).
 *
 * The source of truth is tools/apps_script/Code.gs in the InsulinPlant repo.
 * Copy this whole file into the Apps Script editor, then deploy it as a web app:
 *   Deploy > New deployment > Web app
 *   Execute as: Me
 *   Who has access: Anyone
 * See tools/apps_script/README.md for the full steps.
 * After any edit, deploy a new version of the existing deployment.
 */

// Every message goes to this fixed address. This public project alias forwards
// to Rob's main mailbox.
// The visitor cannot choose the recipient: nothing in the request changes it.
const TO_ADDRESS = 'insulinplant@cacherefresh.com';

// The sender name shown on the email. The email is still sent by the Google
// account that deployed this script.
const SENDER_NAME = 'Insulin Plant site';

// A single address with a local part, one @, and a domain containing a dot.
const EMAIL_PATTERN = /^[^\s@<>,;:"()\[\]\\]+@[^\s@<>,;:"()\[\]\\]+\.[^\s@<>,;:"()\[\]\\]+$/;

// Maximum number of emails for the whole deployment in any 60-second window.
// This limit is shared by all visitors, because a public web app cannot
// reliably identify each visitor.
const MAX_SENDS_PER_MINUTE = 5;

// The name of the cached list of recent send times.
const RATE_CACHE_KEY = 'contact_form_send_times';

// Reject a request body larger than this, before trying to parse it.
const MAX_BODY_LENGTH = 50000;

// Maximum length (in characters) of each field. Longer values are cut down,
// except the email address, which is rejected instead: cutting an address
// could turn it into a different, valid address.
const FIELD_LIMITS = {
  purpose: 100,
  name: 201,
  firstName: 100,
  lastName: 100,
  email: 254,
  organization: 200,
  phone: 50,
  subject: 200,
  message: 5000
};

// The website form requires all of these. Organization and phone are optional.
// A simpler form may instead send only name, email, and message.
const REQUIRED_FIELDS = ['purpose', 'firstName', 'lastName', 'email', 'subject', 'message'];

// The purposes offered by the website. Keep in sync with contactPurposes in
// lib/data/contact.dart.
const ALLOWED_PURPOSES = ['Funding Support', 'Science Support', 'Other Questions'];

/**
 * Every response is JSON with Content-Type application/json.
 * Apps Script always answers with HTTP 200 (or a redirect) for ContentService,
 * so the website decides success or failure from the "ok" field.
 */
function jsonResponse_(value) {
  return ContentService.createTextOutput(JSON.stringify(value))
    .setMimeType(ContentService.MimeType.JSON);
}

/** A short error that is safe to show to a visitor. */
function errorResponse_(message, code) {
  return jsonResponse_({ ok: false, error: message, code: code || 'invalid' });
}

/**
 * Opening the /exec URL in a browser runs this function.
 * It only reports that the web app is deployed. It never sends an email.
 */
function doGet(e) {
  return jsonResponse_({ ok: true, service: 'Insulin Plant contact form' });
}

/**
 * Run this from the Apps Script editor (select it and press Run) if you want
 * to authorize the script before deploying. It sends no email.
 */
function authorizeContactForm() {
  MailApp.getRemainingDailyQuota();
  CacheService.getScriptCache().get(RATE_CACHE_KEY);
  LockService.getScriptLock();
}

/**
 * Reads the submitted fields.
 * The website sends an application/x-www-form-urlencoded POST. Apps Script
 * decodes that body and puts each field in e.parameter, keyed by field name.
 * This content type avoids the browser's CORS preflight request, which Apps
 * Script does not handle.
 * As a fallback, a JSON object in e.postData.contents is also accepted.
 */
function readRequest_(e) {
  if (!e) return { error: 'The request was empty.' };

  const post = e.postData;
  const raw = post && typeof post.contents === 'string' ? post.contents : '';

  if (raw.length > MAX_BODY_LENGTH) {
    return { error: 'The message is too long.' };
  }

  // Fallback: JSON bodies start with { (or [ if someone sent an array).
  // Form-encoded bodies start with a field name, so they never look like this.
  const trimmed = raw.trim();
  const type = post && typeof post.type === 'string' ? post.type.toLowerCase() : '';
  const isForm = type.indexOf('application/x-www-form-urlencoded') === 0;
  if (!isForm && (trimmed.charAt(0) === '{' || trimmed.charAt(0) === '[' ||
      type.indexOf('application/json') === 0)) {
    let parsed;
    try {
      parsed = JSON.parse(trimmed);
    } catch (err) {
      return { error: 'The request could not be read.' };
    }
    if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
      return { error: 'The request could not be read.' };
    }
    return { data: parsed };
  }

  // Main path: copy the known fields from the parameters Apps Script decoded.
  const params = e.parameter;
  if (params && typeof params === 'object') {
    const data = {};
    const names = Object.keys(FIELD_LIMITS).concat(['website']);
    let found = false;
    for (let i = 0; i < names.length; i++) {
      const key = names[i];
      if (Object.prototype.hasOwnProperty.call(params, key)) {
        data[key] = params[key];
        found = true;
      }
    }
    if (found) return { data: data };
  }

  if (trimmed) return { error: 'The request could not be read.' };
  return { error: 'The request was empty.' };
}

/** Read a property only if the object itself defines it. */
function own_(data, key) {
  return Object.prototype.hasOwnProperty.call(data, key) ? data[key] : undefined;
}

/** Cut text to a maximum length without leaving half of an emoji behind. */
function truncate_(text, max) {
  if (text.length <= max) return text;
  let cut = text.substring(0, max);
  const last = cut.charCodeAt(cut.length - 1);
  if (last >= 0xD800 && last <= 0xDBFF) cut = cut.substring(0, cut.length - 1);
  return cut.trim();
}

/**
 * Reserves one send in the rate limit. The script lock makes sure two
 * simultaneous requests cannot both read the same old count.
 * Returns an error code, or null when the send may proceed.
 */
function reserveSend_() {
  const lock = LockService.getScriptLock();
  // Wait up to 10 seconds for another request to finish.
  if (!lock.tryLock(10000)) return 'busy';
  try {
    const cache = CacheService.getScriptCache();
    const now = Date.now();
    let times = [];
    const saved = cache.get(RATE_CACHE_KEY);
    if (saved) {
      try {
        const parsed = JSON.parse(saved);
        if (Array.isArray(parsed)) times = parsed;
      } catch (err) {
        times = [];
      }
    }

    // Keep only the sends from the last minute.
    times = times.filter(function (t) {
      return typeof t === 'number' && now - t < 60000;
    });
    if (times.length >= MAX_SENDS_PER_MINUTE) return 'rate_limited';

    // Google's daily email quota is separate from this per-minute limit.
    if (MailApp.getRemainingDailyQuota() < 1) return 'quota';

    // Count the attempt before sending, so repeated mail failures are limited too.
    times.push(now);
    cache.put(RATE_CACHE_KEY, JSON.stringify(times), 120);

    // The caller sends the email, then releases the lock. Holding it until the
    // email is sent keeps the whole check-and-send sequence in order.
    reservedLock_ = lock;
    return null;
  } finally {
    // If no send was reserved, release the lock now.
    if (reservedLock_ !== lock) lock.releaseLock();
  }
}

// The lock held by the current request while it sends. Each Apps Script
// execution runs separately, and doPost clears this in its finally block.
let reservedLock_ = null;

/**
 * Receives a contact form submission and emails it to TO_ADDRESS.
 * Expected fields: purpose, firstName, lastName, email, organization, phone,
 * subject, message, and the honeypot field website (which must stay empty).
 * Simpler forms may send only name, email, and message.
 */
function doPost(e) {
  try {
    const request = readRequest_(e);
    if (request.error) return errorResponse_(request.error);
    const data = request.data;

    // Honeypot: the website field is hidden from people. If anything filled it
    // in, pretend the submission worked and send nothing.
    const website = own_(data, 'website');
    if (website !== undefined && website !== null && website !== '') {
      return jsonResponse_({ ok: true });
    }

    // Copy, check, and trim each known field. Ignore everything else,
    // including any attempt to supply a different recipient.
    const fields = {};
    const names = Object.keys(FIELD_LIMITS);
    for (let i = 0; i < names.length; i++) {
      const name = names[i];
      let value = own_(data, name);
      if (value === undefined || value === null) value = '';
      if (typeof value !== 'string') {
        return errorResponse_('The ' + name + ' field must be text.');
      }
      value = value.trim();

      // Fields other than the message are single-line. Remove line breaks and
      // other control characters so they cannot alter the email headers.
      if (name !== 'message') {
        value = value.replace(/[\u0000-\u001F\u007F\u2028\u2029]+/g, ' ').trim();
      }
      fields[name] = value;
    }

    // The website sends both "name" (for compatibility with the original simple
    // script) and the separate firstName and lastName fields. When the separate
    // fields are present, this hardened script uses them.
    // The minimal format applies only when the visitor sends a single "name"
    // and none of the website's split-name fields or purpose or subject.
    const minimal = Object.prototype.hasOwnProperty.call(data, 'name') &&
      ['purpose', 'firstName', 'lastName', 'subject'].every(function (key) {
        return !fields[key];
      });
    const required = minimal ? ['name', 'email', 'message'] : REQUIRED_FIELDS;
    for (let i = 0; i < required.length; i++) {
      const name = required[i];
      if (!fields[name]) {
        return errorResponse_('The ' + name + ' field is required.');
      }
    }

    // Accept exactly one basic email address, used as the Reply-To address.
    if (fields.email.length > FIELD_LIMITS.email || !EMAIL_PATTERN.test(fields.email)) {
      return errorResponse_('That does not look like an email address.');
    }

    // Minimal submissions use the same defaults as the website's generic case.
    if (minimal) {
      fields.purpose = 'Other Questions';
      fields.subject = 'Website contact message';
    }

    if (ALLOWED_PURPOSES.indexOf(fields.purpose) === -1) {
      return errorResponse_('Choose one of the available purposes.');
    }

    // Shorten fields that are longer than their limits.
    for (let i = 0; i < names.length; i++) {
      const name = names[i];
      if (name !== 'email') fields[name] = truncate_(fields[name], FIELD_LIMITS[name]);
    }

    // Same subject and body layout as ContactMessage in lib/data/contact.dart.
    const subject = fields.purpose + ': ' + fields.subject;
    const fullName = minimal ? fields.name : fields.firstName + ' ' + fields.lastName;
    const lines = [
      'Purpose: ' + fields.purpose,
      'Name: ' + fullName,
      'Email: ' + fields.email
    ];
    if (fields.organization) lines.push('Organization: ' + fields.organization);
    if (fields.phone) lines.push('Phone: ' + fields.phone);
    lines.push('');
    lines.push(fields.message);

    const limited = reserveSend_();
    if (limited === 'rate_limited' || limited === 'busy') {
      return errorResponse_('Too many messages right now. Try again in a minute.', limited);
    }
    if (limited === 'quota') {
      return errorResponse_('The form cannot send more messages today.', 'quota');
    }

    try {
      // Plain text only, so visitor input is never rendered as HTML.
      // replyTo lets you press Reply in Gmail and answer the visitor.
      MailApp.sendEmail({
        to: TO_ADDRESS,
        subject: subject,
        body: lines.join('\n'),
        replyTo: fields.email,
        name: SENDER_NAME
      });
    } catch (err) {
      // Do not log the visitor's details or return internal errors.
      console.error('Contact form email could not be sent.');
      return errorResponse_('The message could not be sent.', 'send_failed');
    }

    return jsonResponse_({ ok: true });
  } catch (err) {
    // Catch everything so the browser receives JSON instead of a Google error page.
    console.error('Contact form request failed.');
    return errorResponse_('The message could not be sent.', 'server_error');
  } finally {
    if (reservedLock_) {
      try {
        reservedLock_.releaseLock();
      } finally {
        reservedLock_ = null;
      }
    }
  }
}
