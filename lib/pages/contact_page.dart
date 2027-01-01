import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../data/contact.dart';
import '../theme.dart';
import '../widgets/crystal.dart';
import '../widgets/common.dart';
import '../widgets/safflower_backdrop.dart';

/// The contact form. When [contactEndpoint] is set, submitting posts the
/// message to the Google Apps Script web app, which emails it. Otherwise it
/// opens the reader's own mail program with everything filled in.
class ContactPage extends StatefulWidget {
  const ContactPage({
    super.key,
    @visibleForTesting this.endpoint,
    @visibleForTesting this.client,
    @visibleForTesting this.launcher,
  });

  /// Overrides for tests, which never use the network or a mail program.
  final String? endpoint;
  final http.Client? client;
  final Future<bool> Function(Uri uri)? launcher;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  String _purpose = contactPurposes.first;
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _organization = TextEditingController();
  final _phone = TextEditingController();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  final _website = TextEditingController();
  final _websiteFocus = FocusNode(canRequestFocus: false, skipTraversal: true);
  String? _error;
  bool _sending = false;
  bool _sent = false;
  bool _showFallback = false;

  String get _endpoint => (widget.endpoint ?? contactEndpoint).trim();
  bool get _direct => _endpoint.isNotEmpty;

  @override
  void dispose() {
    for (final c in [
      _first,
      _last,
      _email,
      _organization,
      _phone,
      _subject,
      _message,
      _website,
    ]) {
      c.dispose();
    }
    _websiteFocus.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This one is needed' : null;

  String? _checkEmail(String? v) {
    final required = _required(v);
    if (required != null) return required;
    final t = v!.trim();
    // Enough to catch a slip, not enough to reject an unusual address.
    if (!t.contains('@') ||
        t.startsWith('@') ||
        t.endsWith('@') ||
        t.contains(' ')) {
      return 'That does not look like an email address';
    }
    if (_direct && !contactEmailLooksValid(t)) {
      return 'That does not look like an email address';
    }
    return null;
  }

  // Only user edits reset the button. Clearing the form after a successful
  // send is programmatic and leaves it showing Submitted.
  void _fieldEdited() {
    if (!_sent || _sending) return;
    setState(() => _sent = false);
  }

  ContactMessage _currentMessage() => ContactMessage(
    purpose: _purpose,
    firstName: _first.text.trim(),
    lastName: _last.text.trim(),
    email: _email.text.trim(),
    organization: _organization.text,
    phone: _phone.text,
    subject: _subject.text.trim(),
    message: _message.text.trim(),
  );

  Future<void> _openMail(ContactMessage m) async {
    try {
      final uri = contactMailto(m);
      final ok = widget.launcher != null
          ? await widget.launcher!(uri)
          : await launchUrl(uri);
      if (!ok) throw Exception('the mail program did not open');
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error =
            'Could not open your mail program. Write to $contactAddress instead.',
      );
    }
  }

  Future<void> _submit() async {
    if (_sending || _sent) return;
    if (!_formKey.currentState!.validate()) return;
    final m = _currentMessage();
    if (!_direct) {
      await _openMail(m);
      return;
    }

    setState(() {
      _sending = true;
      _sent = false;
      _error = null;
      _showFallback = false;
    });

    final client = widget.client ?? http.Client();
    var confirmed = false;
    // A browser reports both a CORS-blocked 403 and a network failure the same
    // way. Neither is treated as success.
    var failure =
        'Could not confirm that your message was sent. Your text is still here.';
    try {
      // application/x-www-form-urlencoded is CORS-safelisted, so the browser
      // sends the POST without an OPTIONS preflight. Add no other headers.
      // Passing a map makes the http package encode the body and set
      // Content-Type to application/x-www-form-urlencoded.
      final response = await client
          .post(
            Uri.parse(_endpoint),
            body: contactPayload(m, website: _website.text),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('unexpected status');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map && decoded['ok'] == true) {
        confirmed = true;
      } else if (decoded is Map) {
        final code = decoded['code'];
        final detail = decoded['error'];
        if (code == 'rate_limited' || code == 'busy') {
          failure =
              'Too many messages right now. Try again in a minute. Your text is still here.';
        } else if (code == 'invalid' &&
            detail is String &&
            detail.length <= 120) {
          failure = 'Your message was not sent. $detail';
        }
      }
    } catch (e) {
      confirmed = false;
    } finally {
      if (widget.client == null) client.close();
    }

    if (!mounted) return;
    setState(() {
      _sending = false;
      if (confirmed) {
        _sent = true;
        for (final c in [
          _first,
          _last,
          _email,
          _organization,
          _phone,
          _subject,
          _message,
          _website,
        ]) {
          c.clear();
        }
      } else {
        _error = failure;
        _showFallback = true;
      }
    });
  }

  Widget _submitButton(BuildContext context) {
    final palette = Palette.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final label = _sending
        ? 'Sending'
        : _sent
        ? 'Submitted'
        : 'Submit';
    final foreground = _sent
        ? palette.onSubmitted
        : _sending
        ? palette.textSoft
        : palette.onAccent;

    return FilledButton(
      key: const Key('contact_submit'),
      onPressed: _sending || _sent ? null : _submit,
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(foreground),
        iconColor: WidgetStatePropertyAll(foreground),
        backgroundBuilder: (context, states, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Crystal(
                  key: const Key('contact_submit_crystal'),
                  color: palette.accent,
                  solid: true,
                  enabled: !states.contains(WidgetState.disabled),
                  hot:
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused),
                  down: states.contains(WidgetState.pressed),
                  child: null,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    key: const Key('contact_submit_background'),
                    duration: duration,
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      color: _sent
                          ? palette.submitted
                          : palette.submitted.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              ?child,
            ],
          );
        },
      ),
      child: AnimatedSwitcher(
        duration: duration,
        child: Row(
          key: ValueKey(label),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_sending)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            else
              Icon(
                _sent ? Icons.check : Icons.outgoing_mail,
                size: 18,
                color: foreground,
              ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: SafflowerBackdrop(
        child: Form(
          key: _formKey,
          child: PageBody(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Lead(
                    headline: 'Get in touch',
                    body: _direct
                        ? 'Fill this in and press Submit to send your message directly '
                              'from this page. I will reply to the email address you give.'
                        : 'Fill this in and your own mail program opens with the message '
                              'ready. You press send, so you keep a copy and I can reply to you.',
                  ),
                  // Honeypot: hidden from people, screen readers, and the keyboard.
                  // The server silently drops a submission that fills it in.
                  SizedBox(
                    width: 0,
                    height: 0,
                    child: Offstage(
                      child: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: IgnorePointer(
                            child: TextField(
                              key: Key('contact_honeypot'),
                              controller: _website,
                              focusNode: _websiteFocus,
                              enableSuggestions: false,
                              autocorrect: false,
                              decoration: InputDecoration(labelText: 'Website'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              DropdownButtonFormField<String>(
                initialValue: _purpose,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Purpose'),
                items: [
                  for (final p in contactPurposes)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: _sending
                    ? null
                    : (v) {
                        final next = v ?? contactPurposes.first;
                        if (next != _purpose) _fieldEdited();
                        setState(() => _purpose = next);
                      },
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      readOnly: _sending,
                      onChanged: (_) => _fieldEdited(),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'First name',
                      ),
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      readOnly: _sending,
                      onChanged: (_) => _fieldEdited(),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Last name'),
                      validator: _required,
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _email,
                readOnly: _sending,
                onChanged: (_) => _fieldEdited(),
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: _checkEmail,
              ),
              TextFormField(
                controller: _organization,
                readOnly: _sending,
                onChanged: (_) => _fieldEdited(),
                decoration: const InputDecoration(
                  labelText: 'Organization (optional)',
                ),
              ),
              TextFormField(
                controller: _phone,
                readOnly: _sending,
                onChanged: (_) => _fieldEdited(),
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number (optional)',
                ),
              ),
              TextFormField(
                controller: _subject,
                readOnly: _sending,
                onChanged: (_) => _fieldEdited(),
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  helperText: 'The purpose is added in front of this.',
                ),
                validator: _required,
              ),
              TextFormField(
                controller: _message,
                readOnly: _sending,
                onChanged: (_) => _fieldEdited(),
                minLines: 5,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  alignLabelWithHint: true,
                ),
                validator: _required,
              ),
              if (_error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_showFallback)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('contact_mailto_fallback'),
                    icon: const Icon(Icons.mail_outline),
                    label: const Text(
                      'Open this message in your mail program instead',
                    ),
                    onPressed: _sending
                        ? null
                        : () => _openMail(_currentMessage()),
                  ),
                ),
              if (_sent)
                Semantics(
                  liveRegion: true,
                  child: const Text('Thanks, your message was sent'),
                ),
              _submitButton(context),
            ],
          ),
        ),
      ),
    );
  }
}
