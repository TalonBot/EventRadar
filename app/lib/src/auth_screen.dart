import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'appearance.dart';
import 'profile_store.dart';
import 'visuals.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.creating,
    required this.store,
    required this.onSwitch,
    required this.onComplete,
  });
  final bool creating;
  final ProfileStore store;
  final VoidCallback onSwitch, onComplete;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _forgot = false,
      _obscure = true,
      _working = false,
      _confirmationSent = false;
  String? _error, _message;
  bool get _recovering => widget.store.recovering;
  bool get _creating => widget.creating && !_forgot && !_recovering;
  bool get _disabled =>
      _working || widget.store.busy || !widget.store.configured;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _execute(
    Future<AuthResult> Function() action, {
    bool savePassword = false,
  }) async {
    if (_disabled) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _working = true;
      _error = null;
      _message = null;
    });
    final result = await action();
    if (result.succeeded && savePassword) {
      TextInput.finishAutofillContext(shouldSave: true);
    }
    if (!mounted) return;
    if (result.succeeded) {
      _password.clear();
      _confirmation.clear();
    }
    setState(() {
      _working = false;
      _error = result.error;
      _message = result.message;
    });
  }

  Future<void> _submit() async {
    if (_disabled || !_form.currentState!.validate()) return;
    final creating = _creating;
    await _execute(() {
      if (_forgot) return widget.store.sendReset(_email.text);
      if (_recovering) return widget.store.updatePassword(_password.text);
      if (creating) {
        return widget.store.create(_username.text, _email.text, _password.text);
      }
      return widget.store.signIn(_email.text, _password.text);
    }, savePassword: !_forgot);
    if (mounted && creating && _error == null) {
      setState(() => _confirmationSent = true);
    }
  }

  void _back() {
    if (_disabled) return;
    if (_forgot) {
      setState(() {
        _forgot = false;
        _error = null;
        _message = null;
      });
    } else {
      widget.onSwitch();
    }
  }

  Widget _notice(String message, {bool error = false}) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            (error
                    ? Theme.of(context).colorScheme.error
                    : context.palette.accent)
                .withValues(alpha: .08),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: context.palette.line),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          height: 1.5,
          color: error
              ? Theme.of(context).colorScheme.error
              : context.palette.accent,
        ),
      ),
    ),
  );

  Widget _passwordField({bool confirm = false}) => TextFormField(
    key: Key(confirm ? 'confirm-password' : 'password'),
    controller: confirm ? _confirmation : _password,
    obscureText: _obscure,
    enabled: !_working && !widget.store.busy,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [
      (_creating || _recovering)
          ? AutofillHints.newPassword
          : AutofillHints.password,
    ],
    keyboardType: TextInputType.visiblePassword,
    textInputAction: (_creating || _recovering) && !confirm
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: (_) {
      if (confirm || (!_creating && !_recovering)) _submit();
    },
    validator: (value) {
      if (confirm) {
        return value == _password.text ? null : 'Gesli se ne ujemata.';
      }
      if (_creating || _recovering) return AuthRules.password(value);
      return value == null || value.isEmpty ? 'Vpiši geslo.' : null;
    },
    decoration: InputDecoration(
      labelText: confirm
          ? 'Ponovi geslo'
          : (_recovering ? 'Novo geslo' : 'Geslo'),
      prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
      suffixIcon: confirm
          ? null
          : IconButton(
              key: const Key('toggle-password'),
              tooltip: _obscure ? 'Pokaži geslo' : 'Skrij geslo',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final special = _forgot || _recovering;
    final title = _recovering
        ? 'Nov začetek.\nNovo geslo.'
        : _forgot
        ? 'Nazaj v\ntvoj svet.'
        : _creating
        ? 'Ustvari svoj\nsignal.'
        : 'Tvoj svet.\nTvoj utrip.';
    final subtitle = _recovering
        ? 'Nastavi novo geslo za svoj račun.'
        : _forgot
        ? 'Pošljemo ti povezavo za ponastavitev gesla.'
        : _creating
        ? 'Tvoje mesto. Tvoja ekipa. Tvoj radar.'
        : 'Prijavi se in odkrij, kaj se dogaja okoli tebe.';
    return Scaffold(
      body: Atmosphere(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
                return const SizedBox.shrink();
              }
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Brand(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const ThemePickerButton(),
                              ],
                            ),
                            const SizedBox(height: 34),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: context.palette.glow,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: context.palette.line,
                                    ),
                                  ),
                                  child: Icon(
                                    special
                                        ? Icons.key_rounded
                                        : Icons.graphic_eq_rounded,
                                    color: context.palette.accent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Eyebrow(
                                    special
                                        ? 'TVOJ DOSTOP'
                                        : 'POVEŽI SE Z MESTOM',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 43,
                                height: 1.08,
                                letterSpacing: -1.9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 13),
                            Text(
                              subtitle,
                              style: TextStyle(
                                color: context.palette.muted,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 26),
                            if (!widget.store.configured)
                              _notice(
                                widget.store.setupMessage ?? 'Prijava še ni povezana. Ko bo povezava pripravljena, se lahko prijaviš tukaj.',
                              ),
                            if ((_error ?? widget.store.error)
                                case final String error)
                              _notice(error, error: true),
                            if (_message case final String message)
                              _notice(message),
                            GlassPanel(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!special) ...[
                                    OutlinedButton(
                                      key: const Key('google-signin'),
                                      onPressed: _disabled
                                          ? null
                                          : () => _execute(
                                              widget.store.signInWithGoogle,
                                            ),
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFF2F2F2,
                                        ),
                                        foregroundColor: const Color(
                                          0xFF1F1F1F,
                                        ),
                                        disabledForegroundColor: const Color(
                                          0xFF666666,
                                        ),
                                        minimumSize: const Size(
                                          double.infinity,
                                          52,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Nadaljuj z Googlom',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: context.palette.line,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          child: Text(
                                            'ALI Z E-POŠTO',
                                            style: TextStyle(
                                              color: context.palette.muted,
                                              fontSize: 9,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: context.palette.line,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),
                                  ],
                                  if (_creating) ...[
                                    TextFormField(
                                      key: const Key('username'),
                                      controller: _username,
                                      enabled: !_working,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.nickname,
                                      ],
                                      validator: AuthRules.username,
                                      decoration: const InputDecoration(
                                        labelText: 'Uporabniško ime',
                                        prefixIcon: Icon(
                                          Icons.alternate_email_rounded,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (!_recovering) ...[
                                    TextFormField(
                                      key: const Key('email'),
                                      controller: _email,
                                      enabled: !_working,
                                      keyboardType: TextInputType.emailAddress,
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      textInputAction: _forgot
                                          ? TextInputAction.done
                                          : TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                        AutofillHints.username,
                                      ],
                                      validator: AuthRules.email,
                                      onFieldSubmitted: (_) {
                                        if (_forgot) _submit();
                                      },
                                      decoration: const InputDecoration(
                                        labelText: 'E-pošta',
                                        hintText: 'ti@primer.si',
                                        prefixIcon: Icon(
                                          Icons.mail_outline_rounded,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (!_forgot) ...[
                                    _passwordField(),
                                    if (_creating || _recovering) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        'Vsaj 15 znakov. Uporabi dolgo, edinstveno geslo ali upravitelja gesel.',
                                        style: TextStyle(
                                          color: context.palette.muted,
                                          fontSize: 11,
                                          height: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      _passwordField(confirm: true),
                                    ] else
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          key: const Key('forgot-password'),
                                          onPressed: _disabled
                                              ? null
                                              : () => setState(() {
                                                  _forgot = true;
                                                  _error = null;
                                                  _message = null;
                                                  _password.clear();
                                                }),
                                          child: const Text(
                                            'Pozabljeno geslo?',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ),
                                  ],
                                  const SizedBox(height: 22),
                                  NeonButton(
                                    key: const Key('submit'),
                                    label: _recovering
                                        ? 'Shrani novo geslo'
                                        : _forgot
                                        ? 'Pošlji povezavo'
                                        : _creating
                                        ? 'Ustvari račun'
                                        : 'Prijavi se',
                                    busy: _working || widget.store.busy,
                                    onPressed: _disabled ? null : _submit,
                                  ),
                                  if (_confirmationSent)
                                    TextButton(
                                      key: const Key('resend-confirmation'),
                                      onPressed: _disabled
                                          ? null
                                          : () => _execute(
                                              () => widget.store
                                                  .resendConfirmation(
                                                    _email.text,
                                                  ),
                                            ),
                                      child: const Text(
                                        'Ponovno pošlji potrditev',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (_creating)
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Stickman(
                                      key: Key('theme-avatar'),
                                      size: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        'Tvoj signal v barvi ${context.palette.label}.',
                                        style: TextStyle(
                                          color: context.palette.muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (_recovering)
                              Center(
                                child: TextButton(
                                  onPressed: _working
                                      ? null
                                      : () async {
                                          try {
                                            await widget.store.signOut();
                                          } on Object {
                                            if (mounted) {
                                              setState(
                                                () => _error = 'Odjava ni uspela. Poskusi znova.',
                                              );
                                            }
                                          }
                                        },
                                  child: const Text('Prekliči in se odjavi'),
                                ),
                              )
                            else
                              Center(
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      _forgot
                                          ? 'Se spomniš gesla?'
                                          : _creating
                                          ? 'Že imaš račun?'
                                          : 'Prvič na radarju?',
                                      style: TextStyle(
                                        color: context.palette.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    TextButton(
                                      key: const Key('switch-auth'),
                                      onPressed: _working ? null : _back,
                                      child: Text(
                                        _forgot || _creating
                                            ? 'Prijavi se'
                                            : 'Ustvari račun',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                'Tvoj naslednji dober večer se začne tukaj.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: context.palette.muted,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
