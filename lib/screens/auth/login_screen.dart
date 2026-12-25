import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../data/seed.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'register_screen.dart';
import '../../l10n/tr.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await context.read<AppState>().login(_email.text, _pass.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  void _fill(String e, String p) {
    _email.text = e;
    _pass.text = p;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: LanguageButton(onChanged: () {
                      if (mounted) setState(() => _error = null);
                    }),
                  ),
                  const Icon(Icons.auto_awesome, size: 64, color: kBrand),
                  const SizedBox(height: 8),
                  const Text('TalentX',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: kBrand)),
                  const Text('Discover • Develop • Connect',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(
                      tr('كل موهبة تستحق فرصة',
                          'Every talent deserves a chance'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                        labelText: tr('البريد الإلكتروني', 'Email'),
                        prefixIcon: Icon(Icons.email)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    obscureText: _hide,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: tr('كلمة المرور', 'Password'),
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_error!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(tr('تسجيل الدخول', 'Log in')),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen())),
                    child: Text(tr('ليس لديك حساب؟ أنشئ حسابًا',
                        'No account? Create one')),
                  ),
                  const Divider(height: 32),
                  Text(
                      tr('حسابات تجريبية (اضغط للتعبئة):',
                          'Demo accounts (tap to fill):'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      ActionChip(
                          avatar: const Icon(Icons.person, size: 16),
                          label: Text(tr('موهبة', 'Talent')),
                          onPressed: () => _fill(kDemoEmail, kDemoPassword)),
                      ActionChip(
                          avatar: const Icon(Icons.business, size: 16),
                          label: Text(tr('مؤسسة', 'Organization')),
                          onPressed: () => _fill(kOrgEmail, kOrgPassword)),
                      ActionChip(
                          avatar:
                              const Icon(Icons.admin_panel_settings, size: 16),
                          label: Text(tr('مدير', 'Admin')),
                          onPressed: () => _fill(kAdminEmail, kAdminPassword)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  RoleBanner(
                    text: tr('نسخة تجريبية: البيانات محفوظة على جهازك فقط.',
                        'Demo version: data is stored on your device only.'),
                    color: Colors.blueGrey,
                    icon: Icons.info_outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
