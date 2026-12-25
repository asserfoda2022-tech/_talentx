import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';
import '../data/resources.dart';
import '../state/app_state.dart';
import '../l10n/tr.dart';

/// "TalentX" wordmark shown at the top of screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsetsDirectional.only(end: 8),
        child: Text.rich(
          TextSpan(text: 'Talent', children: [
            TextSpan(text: 'X', style: TextStyle(color: Color(0xFF2F62B5))),
          ]),
          textDirection: TextDirection.ltr,
          style: TextStyle(
              color: Color(0xFF15234A),
              fontSize: 20,
              fontWeight: FontWeight.w800),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(text,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
}

class CategoryChip extends StatelessWidget {
  final String categoryId;
  const CategoryChip(this.categoryId, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = categoryById(categoryId);
    return Chip(
      avatar: Icon(c.icon, size: 16),
      label: Text(c.name, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }
}

class ScoreBar extends StatelessWidget {
  final String label;
  final double value; // 0..100
  final IconData? icon;
  const ScoreBar(
      {super.key, required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 6)
              ],
              Expanded(child: Text(label)),
              Text('${value.round()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (value / 100).clamp(0.0, 1.0),
                minHeight: 8,
              ),
            ),
          ],
        ),
      );
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const StatTile(
      {super.key,
      required this.icon,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );
}

/// Opens [url] in the browser; if that fails the link is copied instead.
Future<void> openLink(BuildContext context, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (ok) return;
  await Clipboard.setData(ClipboardData(text: url));
  if (context.mounted)
    snack(
        context,
        tr('تعذّر فتح الرابط، تم نسخه: $url',
            'Could not open the link, so it was copied: $url'));
}

class ResourceTile extends StatelessWidget {
  final Resource resource;
  final String? why;
  const ResourceTile({super.key, required this.resource, this.why});

  @override
  Widget build(BuildContext context) {
    final meta = '${resource.provider} • ${resource.kind.label} • '
        '${kLevelNames[resource.level]}${resource.ar ? tr(' • عربي', ' • Arabic') : ''}';
    return ListTile(
      leading: Icon(resource.kind.icon),
      title: Text(resource.title),
      subtitle: Text(why == null ? meta : '$meta\n$why'),
      isThreeLine: why != null,
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => openLink(context, resource.url),
    );
  }
}

void snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

Future<bool> confirm(BuildContext context, String message) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('إلغاء', 'Cancel'))),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(tr('تأكيد', 'Confirm')),
        ),
      ],
    ),
  );
  return r ?? false;
}

class CategoryDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  const CategoryDropdown(
      {super.key, required this.value, required this.onChanged, this.label});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label ?? tr('المجال', 'Field')),
        items: [
          for (final c in kCategories)
            DropdownMenuItem(value: c.id, child: Text(c.name)),
        ],
        onChanged: (v) => v == null ? null : onChanged(v),
      );
}

/// Bottom sheet helper with keyboard-safe padding.
Future<T?> showForm<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(child: child),
      ),
    );

class RoleBanner extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const RoleBanner(
      {super.key, required this.text, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      );
}

/// Switches the whole app between Arabic and English.
class LanguageButton extends StatelessWidget {
  final VoidCallback? onChanged;
  const LanguageButton({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        icon: const Icon(Icons.language),
        label: Text(gEnglish ? 'العربية' : 'English'),
        onPressed: () async {
          await context.read<AppState>().toggleLanguage();
          onChanged?.call();
          // const widgets do not rebuild by themselves, so refresh the tree.
          void refresh(Element e) {
            e.markNeedsBuild();
            e.visitChildren(refresh);
          }

          WidgetsBinding.instance.rootElement?.visitChildren(refresh);
        },
      );
}
