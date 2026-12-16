import 'package:flutter/material.dart';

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
  final VoidCallback onSwitch;
  final VoidCallback onComplete;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  AvatarTone _tone = AvatarTone.blue;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      error = widget.creating
          ? await widget.store.create(_username.text, _tone)
          : await widget.store.signIn(_username.text);
    } on Object {
      error = 'Nekaj je šlo narobe. Poskusi znova.';
    }
    if (!mounted) return;
    if (error == null) {
      widget.onComplete();
      return;
    }
    setState(() {
      _error = error;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.creating;
    return Scaffold(
      body: Atmosphere(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth <= 0 || constraints.maxHeight <= 0
                ? const SizedBox.shrink()
                : SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 22,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight > 44
                                ? constraints.maxHeight - 44
                                : 0,
                          ),
                          child: Form(
                            key: _form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Brand(),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (creating)
                                      IconButton(
                                        onPressed: _busy
                                            ? null
                                            : widget.onSwitch,
                                        tooltip: 'Nazaj na prijavo',
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: RadarColors.muted,
                                        ),
                                      )
                                    else
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: RadarColors.line,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const Text(
                                          'BETA',
                                          style: TextStyle(
                                            color: RadarColors.muted,
                                            fontSize: 9,
                                            letterSpacing: 1.6,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (!creating) ...[
                                  const SizedBox(height: 22),
                                  const RadarHero(),
                                  const SizedBox(height: 13),
                                  const Eyebrow('MESTO IMA SVOJ RITEM'),
                                  const SizedBox(height: 13),
                                  const Text(
                                    'Tvoj svet.\nTvoj utrip.',
                                    style: TextStyle(
                                      fontSize: 46,
                                      height: 1.08,
                                      letterSpacing: -2.4,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  const Text(
                                    'Prijavi se in ujemi signal okoli sebe.',
                                    style: TextStyle(
                                      color: RadarColors.muted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 29),
                                ] else ...[
                                  const SizedBox(height: 44),
                                  const Eyebrow('NASTAVI SVOJO FREKVENCO'),
                                  const SizedBox(height: 15),
                                  const Text(
                                    'Izberi svoj\nsignal.',
                                    style: TextStyle(
                                      fontSize: 44,
                                      height: 1.08,
                                      letterSpacing: -2.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Eno ime. Tvoja barva. Tvoj radar.',
                                    style: TextStyle(
                                      color: RadarColors.muted,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                ],
                                const Text(
                                  'Uporabniško ime',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                TextFormField(
                                  key: const Key('username'),
                                  controller: _username,
                                  enabled: !_busy,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  textInputAction: creating
                                      ? TextInputAction.done
                                      : TextInputAction.go,
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: ProfileStore.validateUsername,
                                  decoration: InputDecoration(
                                    hintText: creating
                                        ? 'Tvoje ime na radarju'
                                        : 'Vpiši svoje ime',
                                    prefixIcon: const Icon(
                                      Icons.alternate_email_rounded,
                                      size: 20,
                                      color: RadarColors.muted,
                                    ),
                                  ),
                                ),
                                if (creating) ...[
                                  const SizedBox(height: 10),
                                  const Text(
                                    '3–20 znakov. Naj bo po tvoje.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: RadarColors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 26),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    spacing: 16,
                                    runSpacing: 8,
                                    children: [
                                      const Text(
                                        'Izberi karakter',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        _tone == AvatarTone.blue
                                            ? 'MODER SIGNAL'
                                            : 'ROŽNAT SIGNAL',
                                        style: TextStyle(
                                          fontSize: 9,
                                          letterSpacing: 1.3,
                                          color: RadarColors.tone(_tone),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      for (final tone in AvatarTone.values) ...[
                                        if (tone == AvatarTone.pink)
                                          const SizedBox(width: 14),
                                        Expanded(
                                          child: AvatarChoice(
                                            key: Key('avatar-${tone.name}'),
                                            tone: tone,
                                            selected: _tone == tone,
                                            onTap: () {
                                              if (!_busy) {
                                                setState(() => _tone = tone);
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.fiber_manual_record,
                                        size: 8,
                                        color: RadarColors.muted,
                                      ),
                                      SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          'Tvoja barva te spremlja tudi na zemljevidu.',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: RadarColors.muted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (_error != null) ...[
                                  const SizedBox(height: 14),
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      _error!,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 24),
                                NeonButton(
                                  key: const Key('submit'),
                                  label: creating
                                      ? 'Ustvari račun'
                                      : 'Prijavi se',
                                  busy: _busy,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 15),
                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        creating
                                            ? 'Že imaš svoj signal?'
                                            : 'Prvič na radarju?',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: RadarColors.muted,
                                        ),
                                      ),
                                      TextButton(
                                        key: const Key('switch-auth'),
                                        onPressed: _busy
                                            ? null
                                            : widget.onSwitch,
                                        child: Text(
                                          creating
                                              ? 'Prijavi se'
                                              : 'Ustvari račun',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 22),
                                const Center(
                                  child: Text(
                                    'LOKALNI PROFIL · BREZ GESLA',
                                    style: TextStyle(
                                      color: RadarColors.muted,
                                      fontSize: 9,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
