import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.user!;
    final top = AiEngine.topCategories(u);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          CircleAvatar(
            radius: 32,
            child: Text(td(u.name).characters.first,
                style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(td(u.name), style: Theme.of(context).textTheme.titleLarge),
              Text(
                  '${u.email}${u.age != null ? tr(' • ${u.age} سنة', ' • ${u.age} years') : ''}',
                  style: const TextStyle(fontSize: 12)),
              if (u.city.isNotEmpty)
                Text(td(u.city), style: const TextStyle(fontSize: 12)),
            ]),
          ),
          IconButton(
            tooltip: tr('تعديل', 'Edit'),
            icon: const Icon(Icons.edit),
            onPressed: () => _editProfile(context),
          ),
        ]),
        if (u.bio.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 8), child: Text(td(u.bio))),
        const SizedBox(height: 8),
        ScoreBar(
            label: tr('مستوى التطور', 'Development level'),
            value: AiEngine.overallProgress(u),
            icon: Icons.trending_up),
        if (top.isNotEmpty)
          Wrap(
              spacing: 6,
              children: [for (final c in top) CategoryChip(c.categoryId)]),

        // ---------------- interests
        SectionTitle(tr('الاهتمامات', 'Interests'),
            trailing: TextButton(
                onPressed: () => _editInterests(context),
                child: Text(tr('تعديل', 'Edit')))),
        if (u.interests.isEmpty)
          Text(tr('لم تحدد اهتمامات بعد', 'No interests selected yet'))
        else
          Wrap(
              spacing: 6,
              children: [for (final i in u.interests) CategoryChip(i)]),

        // ---------------- skills
        SectionTitle(tr('المهارات', 'Skills'),
            trailing: IconButton(
                onPressed: () => _addSkill(context),
                icon: const Icon(Icons.add_circle))),
        if (u.skills.isEmpty)
          Text(tr('أضف مهاراتك لتحسين دقة الاقتراحات',
              'Add your skills for more accurate suggestions'))
        else
          for (final s in u.skills)
            Card(
              child: ListTile(
                leading: Icon(categoryById(s.categoryId).icon),
                title: Text(td(s.name)),
                subtitle:
                    LinearProgressIndicator(value: s.level / 5, minHeight: 6),
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.removeSkill(s)),
              ),
            ),

        // ---------------- projects
        SectionTitle(tr('الأعمال والمشروعات', 'Work and projects'),
            trailing: IconButton(
                onPressed: () => _addProject(context),
                icon: const Icon(Icons.add_circle))),
        if (u.projects.isEmpty)
          Text(tr('لا توجد مشروعات بعد', 'No projects yet'))
        else
          for (final p in u.projects)
            Card(
              child: ListTile(
                title: Text(td(p.title)),
                subtitle: Text(
                    '${categoryById(p.categoryId).name}${p.description.isEmpty ? '' : '\n${td(p.description)}'}'),
                isThreeLine: p.description.isNotEmpty,
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.removeProject(p.id)),
              ),
            ),

        // ---------------- achievements
        SectionTitle(tr('الشهادات والإنجازات', 'Certificates and achievements'),
            trailing: IconButton(
                onPressed: () => _addAchievement(context),
                icon: const Icon(Icons.add_circle))),
        if (u.achievements.isEmpty)
          Text(tr('لا توجد إنجازات بعد', 'No achievements yet'))
        else
          for (final a in u.achievements)
            Card(
              child: ListTile(
                leading: const Icon(Icons.military_tech, color: Colors.amber),
                title: Text(td(a.title)),
                subtitle: Text(
                    '${a.issuer.isEmpty ? '' : '${td(a.issuer)} • '}${a.date}'),
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => app.removeAchievement(a.id)),
              ),
            ),

        // ---------------- privacy
        SectionTitle(tr('الخصوصية والأمان', 'Privacy and safety')),
        Card(
          child: Column(children: [
            SwitchListTile(
              value: u.shareWithOrgs,
              onChanged: (v) async {
                if (v && u.isMinor && !u.guardianConsent) {
                  snack(
                      context,
                      tr('مشاركة الملف تتطلب موافقة ولي الأمر',
                          'Sharing your profile requires guardian consent'));
                  return;
                }
                await app.updateProfile(share: v);
              },
              title: Text(tr('السماح للمؤسسات المعتمدة برؤية ملفي',
                  'Let approved organizations see my profile')),
              subtitle: Text(tr(
                  'مغلق افتراضيًا. تظهر للمؤسسات المعلومات الأساسية فقط، ويُعرض الاسم الأول فقط للقاصرين.',
                  'Off by default. Organizations see basic information only, and minors appear by first name only.')),
            ),
            if (u.isMinor)
              ListTile(
                leading: Icon(
                    u.guardianConsent
                        ? Icons.verified_user
                        : Icons.warning_amber,
                    color: u.guardianConsent ? Colors.green : Colors.orange),
                title: Text(u.guardianConsent
                    ? tr('موافقة ولي الأمر مسجّلة', 'Guardian consent recorded')
                    : tr('لا توجد موافقة ولي أمر', 'No guardian consent')),
                subtitle: Text(u.guardianName.isEmpty
                    ? ''
                    : tr('ولي الأمر: ${td(u.guardianName)}',
                        'Guardian: ${td(u.guardianName)}')),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        const LanguageButton(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => app.logout(),
          icon: const Icon(Icons.logout),
          label: Text(tr('تسجيل الخروج', 'Log out')),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ forms

  void _editProfile(BuildContext context) {
    final app = context.read<AppState>();
    final u = app.user!;
    final name = TextEditingController(text: u.name);
    final bio = TextEditingController(text: u.bio);
    final city = TextEditingController(text: u.city);
    showForm(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr('تعديل الملف الشخصي', 'Edit profile'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        TextField(
            controller: name,
            decoration: InputDecoration(labelText: tr('الاسم', 'Name'))),
        const SizedBox(height: 10),
        TextField(
            controller: city,
            decoration: InputDecoration(labelText: tr('المدينة', 'City'))),
        const SizedBox(height: 10),
        TextField(
            controller: bio,
            maxLines: 3,
            decoration:
                InputDecoration(labelText: tr('نبذة عنك', 'About you'))),
        const SizedBox(height: 14),
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () async {
              await app.updateProfile(
                  name: name.text, bio: bio.text, city: city.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(tr('حفظ', 'Save')),
          ),
        ),
      ]),
    );
  }

  void _editInterests(BuildContext context) {
    final app = context.read<AppState>();
    final selected = {...app.user!.interests};
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('اختر اهتماماتك', 'Choose your interests'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final c in kCategories)
                  FilterChip(
                    label: Text(c.name),
                    avatar: Icon(c.icon, size: 16),
                    selected: selected.contains(c.id),
                    onSelected: (v) => setS(
                        () => v ? selected.add(c.id) : selected.remove(c.id)),
                  ),
              ]),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  await app.updateProfile(interests: selected.toList());
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(tr('حفظ', 'Save')),
              ),
            ]);
      }),
    );
  }

  void _addSkill(BuildContext context) {
    final app = context.read<AppState>();
    final name = TextEditingController();
    var cat = kCategories.first.id;
    var level = 2.0;
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('إضافة مهارة', 'Add skill'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              TextField(
                  controller: name,
                  decoration: InputDecoration(
                      labelText: tr('اسم المهارة', 'Skill name'))),
              const SizedBox(height: 10),
              CategoryDropdown(
                  value: cat, onChanged: (v) => setS(() => cat = v)),
              const SizedBox(height: 10),
              Text(tr('مستواك: ${level.round()} / 5',
                  'Your level: ${level.round()} / 5')),
              Slider(
                  value: level,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (v) => setS(() => level = v)),
              FilledButton(
                onPressed: () async {
                  if (name.text.trim().isEmpty) return;
                  await app.addSkill(Skill(
                      name: name.text.trim(),
                      categoryId: cat,
                      level: level.round()));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(tr('إضافة', 'Add')),
              ),
            ]);
      }),
    );
  }

  void _addProject(BuildContext context) {
    final app = context.read<AppState>();
    final title = TextEditingController();
    final desc = TextEditingController();
    var cat = kCategories.first.id;
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('إضافة مشروع', 'Add project'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              TextField(
                  controller: title,
                  decoration: InputDecoration(
                      labelText: tr('عنوان المشروع', 'Project title'))),
              const SizedBox(height: 10),
              TextField(
                  controller: desc,
                  maxLines: 3,
                  decoration: InputDecoration(
                      labelText: tr('وصف مختصر', 'Short description'))),
              const SizedBox(height: 10),
              CategoryDropdown(
                  value: cat, onChanged: (v) => setS(() => cat = v)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  if (title.text.trim().isEmpty) return;
                  await app.addProject(
                      title.text.trim(), desc.text.trim(), cat);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(tr('إضافة', 'Add')),
              ),
            ]);
      }),
    );
  }

  void _addAchievement(BuildContext context) {
    final app = context.read<AppState>();
    final title = TextEditingController();
    final issuer = TextEditingController();
    var cat = kCategories.first.id;
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('إضافة إنجاز / شهادة', 'Add achievement / certificate'),
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              TextField(
                  controller: title,
                  decoration:
                      InputDecoration(labelText: tr('العنوان', 'Title'))),
              const SizedBox(height: 10),
              TextField(
                  controller: issuer,
                  decoration: InputDecoration(
                      labelText: tr('الجهة المانحة', 'Issuer'))),
              const SizedBox(height: 10),
              CategoryDropdown(
                  value: cat, onChanged: (v) => setS(() => cat = v)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  if (title.text.trim().isEmpty) return;
                  await app.addAchievement(
                      title.text.trim(), issuer.text.trim(), cat);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(tr('إضافة', 'Add')),
              ),
            ]);
      }),
    );
  }
}
