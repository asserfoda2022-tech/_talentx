import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

/// Lets verified organizations browse only the profiles that users agreed
/// to share (and, for minors, whose guardian consented).
class TalentSearchScreen extends StatefulWidget {
  const TalentSearchScreen({super.key});
  @override
  State<TalentSearchScreen> createState() => _TalentSearchScreenState();
}

class _TalentSearchScreenState extends State<TalentSearchScreen> {
  String _cat = kCategories.first.id;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.user!.verified) {
      return EmptyState(
          icon: Icons.lock_outline,
          message: tr('البحث عن المواهب متاح بعد التحقق من حسابك',
              'Talent search is available after your account is verified'));
    }

    final scored = <MapEntry<UserAccount, double>>[];
    for (final t in app.shareableTalents) {
      final s = AiEngine.rankCategories(t)
          .firstWhere((c) => c.categoryId == _cat)
          .score;
      if (s > 0) scored.add(MapEntry(t, s));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CategoryDropdown(
            value: _cat,
            label: tr('ابحث حسب المجال', 'Search by field'),
            onChanged: (v) => setState(() => _cat = v)),
        const SizedBox(height: 8),
        Text(
            tr('تظهر فقط الملفات التي سمح أصحابها (وأولياء أمورهم للقاصرين) بمشاركتها.',
                'Only profiles whose owners (and guardians, for minors) allowed sharing are shown.'),
            style: TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        if (scored.isEmpty)
          EmptyState(
              icon: Icons.person_search,
              message: tr('لا توجد ملفات مطابقة حاليًا',
                  'No matching profiles right now'))
        else
          for (final e in scored)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                    child: Text(td(e.key.publicName).characters.first)),
                title: Text(td(e.key.publicName)),
                subtitle: Text(tr(
                    '${e.key.age != null ? tr('${e.key.age} سنة • ', '${e.key.age} years • ') : ''}${td(e.key.city)}\n'
                        'مستوى ${kLevelNames[AiEngine.levelFor(e.key, _cat)]} • '
                        '${e.key.projects.length} مشروع • ${e.key.achievements.length} إنجاز',
                    '${e.key.age != null ? tr('${e.key.age} سنة • ', '${e.key.age} years • ') : ''}${td(e.key.city)}\nLevel ${kLevelNames[AiEngine.levelFor(e.key, _cat)]} • ${e.key.projects.length} project(s) • ${e.key.achievements.length} achievement(s)')),
                isThreeLine: true,
                trailing: Text('${e.value.round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () => _details(context, e.key),
              ),
            ),
      ],
    );
  }

  void _details(BuildContext context, UserAccount t) {
    showForm(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(td(t.publicName), style: Theme.of(context).textTheme.titleLarge),
        if (t.bio.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 6), child: Text(td(t.bio))),
        SectionTitle(tr('المهارات', 'Skills')),
        Wrap(spacing: 6, children: [
          for (final s in t.skills)
            Chip(label: Text('${td(s.name)} (${s.level}/5)')),
        ]),
        SectionTitle(tr('الأعمال', 'Work')),
        for (final p in t.projects)
          ListTile(
              dense: true,
              title: Text(td(p.title)),
              subtitle: Text(td(p.description))),
        SectionTitle(tr('الإنجازات', 'Achievements')),
        for (final a in t.achievements)
          ListTile(
              dense: true,
              leading: const Icon(Icons.military_tech),
              title: Text(td(a.title))),
        const SizedBox(height: 8),
        Text(
            tr('التواصل يتم عبر الفرص والتقديمات داخل المنصة فقط، دون عرض بيانات الاتصال.',
                'Contact happens only through opportunities and applications inside the platform, without showing contact details.'),
            style: TextStyle(fontSize: 12)),
      ]),
    );
  }
}
