import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/security.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class MyOpportunitiesScreen extends StatelessWidget {
  const MyOpportunitiesScreen({super.key});

  String _status(String s) =>
      {
        'pending': tr('بانتظار موافقة الإدارة', 'Awaiting admin approval'),
        'approved': tr('منشورة', 'Published'),
        'removed': tr('محذوفة', 'Removed')
      }[s] ??
      s;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.myOpportunities;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (!app.canPublish) {
            snack(
                context,
                tr('يجب أن تتم الموافقة على حسابك أولًا',
                    'Your account must be approved first'));
            return;
          }
          _editor(context, null);
        },
        icon: const Icon(Icons.add),
        label: Text(tr('فرصة جديدة', 'New opportunity')),
      ),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.campaign_outlined,
              message: tr('لم تنشر أي فرصة بعد',
                  'You have not published any opportunity yet'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final o in list)
                  Card(
                    child: ListTile(
                      title: Text(td(o.title)),
                      subtitle: Text(tr(
                          '${td(o.type)} • ${categoryById(o.categoryId).name}\n${_status(o.status)} • ${app.applicationsFor(o.id).length} طلب',
                          '${td(o.type)} • ${categoryById(o.categoryId).name}\n${_status(o.status)} • ${app.applicationsFor(o.id).length} application(s)')),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') {
                            _editor(context, o);
                          } else if (await confirm(
                              context,
                              tr('حذف هذه الفرصة؟',
                                  'Delete this opportunity?'))) {
                            await app.removeOpportunity(o);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                              value: 'edit', child: Text(tr('تعديل', 'Edit'))),
                          PopupMenuItem(
                              value: 'delete',
                              child: Text(tr('حذف', 'Delete'))),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _editor(BuildContext context, Opportunity? existing) {
    final app = context.read<AppState>();
    final u = app.user!;
    final title = TextEditingController(text: existing?.title ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final city = TextEditingController(text: existing?.city ?? 'أونلاين');
    final deadline = TextEditingController(
        text: existing?.deadline ??
            DateTime.now()
                .add(const Duration(days: 30))
                .toIso8601String()
                .substring(0, 10));
    var type = existing?.type ?? kOpportunityTypes.first;
    var cat = existing?.categoryId ?? kCategories.first.id;
    var ages = RangeValues((existing?.minAge ?? 8).toDouble(),
        (existing?.maxAge ?? 22).toDouble());
    var minLevel = existing?.minLevel ?? 1;
    String? error;

    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  existing == null
                      ? tr('فرصة جديدة', 'New opportunity')
                      : tr('تعديل الفرصة', 'Edit opportunity'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              TextField(
                  controller: title,
                  decoration:
                      InputDecoration(labelText: tr('العنوان', 'Title'))),
              const SizedBox(height: 10),
              TextField(
                  controller: desc,
                  maxLines: 3,
                  decoration:
                      InputDecoration(labelText: tr('الوصف', 'Description'))),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: type,
                decoration: InputDecoration(labelText: tr('النوع', 'Type')),
                items: [
                  for (final t in kOpportunityTypes)
                    DropdownMenuItem(value: t, child: Text(td(t)))
                ],
                onChanged: (v) => setS(() => type = v ?? type),
              ),
              const SizedBox(height: 10),
              CategoryDropdown(
                  value: cat, onChanged: (v) => setS(() => cat = v)),
              const SizedBox(height: 10),
              TextField(
                  controller: city,
                  decoration: InputDecoration(
                      labelText: tr('المكان / أونلاين', 'Location / Online'))),
              const SizedBox(height: 10),
              TextField(
                  controller: deadline,
                  decoration: InputDecoration(
                      labelText: tr(
                          'آخر موعد (YYYY-MM-DD)', 'Deadline (YYYY-MM-DD)'))),
              const SizedBox(height: 10),
              Text(tr(
                  'الفئة العمرية: ${ages.start.round()} – ${ages.end.round()}',
                  'Age range: ${ages.start.round()} – ${ages.end.round()}')),
              RangeSlider(
                values: ages,
                min: 5,
                max: 30,
                divisions: 25,
                onChanged: (v) => setS(() => ages = v),
              ),
              DropdownButtonFormField<int>(
                value: minLevel,
                decoration: InputDecoration(
                    labelText: tr('أقل مستوى مطلوب', 'Minimum level required')),
                items: [
                  for (var i = 1; i <= 3; i++)
                    DropdownMenuItem(value: i, child: Text(kLevelNames[i])),
                ],
                onChanged: (v) => setS(() => minLevel = v ?? minLevel),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!,
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                ),
              const SizedBox(height: 8),
              Text(
                  tr('ستظهر الفرصة للمستخدمين بعد موافقة الإدارة.',
                      'The opportunity appears to users after admin approval.'),
                  style: TextStyle(fontSize: 12)),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  if (title.text.trim().isEmpty) {
                    setS(
                        () => error = tr('العنوان مطلوب', 'Title is required'));
                    return;
                  }
                  if (DateTime.tryParse(deadline.text.trim()) == null) {
                    setS(() => error =
                        tr('صيغة التاريخ غير صحيحة', 'Invalid date format'));
                    return;
                  }
                  if (existing == null) {
                    await app.saveOpportunity(
                      Opportunity(
                        id: Security.newId(),
                        title: title.text.trim(),
                        type: type,
                        categoryId: cat,
                        orgId: u.id,
                        orgName: u.displayName,
                        description: desc.text.trim(),
                        deadline: deadline.text.trim(),
                        city: city.text.trim(),
                        minAge: ages.start.round(),
                        maxAge: ages.end.round(),
                        minLevel: minLevel,
                      ),
                      isNew: true,
                    );
                  } else {
                    existing
                      ..title = title.text.trim()
                      ..type = type
                      ..categoryId = cat
                      ..description = desc.text.trim()
                      ..deadline = deadline.text.trim()
                      ..city = city.text.trim()
                      ..minAge = ages.start.round()
                      ..maxAge = ages.end.round()
                      ..minLevel = minLevel;
                    await app.saveOpportunity(existing, isNew: false);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(tr('حفظ', 'Save')),
              ),
            ]);
      }),
    );
  }
}
