import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../l10n/tr.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  UserRole _role = UserRole.talent;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _age = TextEditingController();
  final _org = TextEditingController();
  final _gName = TextEditingController();
  final _gEmail = TextEditingController();
  bool _consent = false;
  bool _busy = false;
  String? _error;

  int? get _ageValue => int.tryParse(_age.text.trim());
  bool get _isMinor =>
      _role == UserRole.talent && _ageValue != null && _ageValue! < 18;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await context.read<AppState>().register(
          name: _name.text,
          email: _email.text,
          password: _pass.text,
          role: _role,
          age: _ageValue,
          orgName: _org.text,
          guardianName: _gName.text,
          guardianEmail: _gEmail.text,
          guardianConsent: _consent,
        );
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orgLike = _role.isOrgLike;
    return Scaffold(
      appBar: AppBar(title: Text(tr('إنشاء حساب', 'Create account'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(tr('نوع الحساب', 'Account type'),
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<UserRole>(
            segments: [
              ButtonSegment(
                  value: UserRole.talent,
                  label: Text(tr('موهبة', 'Talent')),
                  icon: Icon(Icons.person)),
              ButtonSegment(
                  value: UserRole.trainer,
                  label: Text(tr('مدرب', 'Trainer')),
                  icon: Icon(Icons.school)),
              ButtonSegment(
                  value: UserRole.organization,
                  label: Text(tr('مؤسسة', 'Organization')),
                  icon: Icon(Icons.business)),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(
                labelText: orgLike
                    ? tr('اسمك', 'Your name')
                    : tr('الاسم الكامل', 'Full name')),
          ),
          const SizedBox(height: 12),
          if (orgLike) ...[
            TextField(
              controller: _org,
              decoration: InputDecoration(
                  labelText: _role == UserRole.trainer
                      ? tr('اسم الجهة / النشاط التدريبي',
                          'Training center / activity name')
                      : tr('اسم المؤسسة أو المدرسة',
                          'Organization or school name')),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration:
                InputDecoration(labelText: tr('البريد الإلكتروني', 'Email')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: true,
            decoration: InputDecoration(
                labelText: tr('كلمة المرور (8 أحرف على الأقل)',
                    'Password (at least 8 characters)')),
          ),
          if (_role == UserRole.talent) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _age,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: tr('العمر', 'Age')),
            ),
          ],
          if (_isMinor) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('موافقة ولي الأمر', 'Guardian consent'),
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        tr(
                            'لأنك أقل من 18 سنة، نحتاج بيانات ولي أمرك وموافقته. '
                                'لن تُعرض بياناتك على أي مؤسسة بدون هذه الموافقة.',
                            'Because you are under 18, we need your guardian\'s details and consent. Your data will not be shown to any organization without it.'),
                        style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _gName,
                      decoration: InputDecoration(
                          labelText: tr('اسم ولي الأمر', 'Guardian name')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _gEmail,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                          labelText: tr('بريد ولي الأمر', 'Guardian email')),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _consent,
                      onChanged: (v) => setState(() => _consent = v ?? false),
                      title: Text(
                          tr('أقرّ بأن ولي الأمر وافق على إنشاء هذا الحساب',
                              'I confirm my guardian agreed to create this account'),
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (orgLike)
            Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                  tr('سيراجع مدير النظام حسابك قبل أن تتمكن من نشر الفرص (التحقق من المدربين والمؤسسات).',
                      'An administrator will review your account before you can publish opportunities (verification of trainers and organizations).'),
                  style: TextStyle(fontSize: 12)),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(tr('إنشاء الحساب', 'Create account')),
          ),
        ],
      ),
    );
  }
}
