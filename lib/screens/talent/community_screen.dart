import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../l10n/tr.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});
  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String? _cat;

  void _compose(BuildContext context) {
    final app = context.read<AppState>();
    final text = TextEditingController();
    var cat = app.user!.interests.isNotEmpty
        ? app.user!.interests.first
        : kCategories.first.id;
    showForm(
      context,
      StatefulBuilder(builder: (ctx, setS) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('مشاركة جديدة', 'New post'),
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
                tr('تذكّر: لا تنشر رقم هاتفك أو عنوانك أو أي بيانات شخصية.',
                    'Remember: do not share your phone number, address or any personal data.'),
                style: TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            TextField(
              controller: text,
              maxLines: 4,
              maxLength: 400,
              decoration: InputDecoration(
                  labelText: tr(
                      'شارك إنجازك أو عملك', 'Share your achievement or work')),
            ),
            CategoryDropdown(value: cat, onChanged: (v) => setS(() => cat = v)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                if (text.text.trim().isEmpty) return;
                await app.addPost(text.text, cat);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(tr('نشر', 'Publish')),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final me = app.user!;
    var posts = app.visiblePosts;
    if (_cat != null) posts = posts.where((p) => p.categoryId == _cat).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _compose(context),
        icon: const Icon(Icons.add),
        label: Text(tr('مشاركة', 'Post')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Text(tr('مجتمع المواهب', 'Talent community'),
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(tr('اعرض أعمالك وتعرّف على من يشاركك اهتماماتك',
              'Show your work and meet people who share your interests')),
          SizedBox(
            height: 52,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6, top: 8),
                child: ChoiceChip(
                    label: Text(tr('الكل', 'All')),
                    selected: _cat == null,
                    onSelected: (_) => setState(() => _cat = null)),
              ),
              for (final c in kCategories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6, top: 8),
                  child: ChoiceChip(
                      label: Text(c.name),
                      selected: _cat == c.id,
                      onSelected: (_) => setState(() => _cat = c.id)),
                ),
            ]),
          ),
          if (posts.isEmpty)
            EmptyState(
                icon: Icons.forum_outlined,
                message: tr('لا توجد مشاركات بعد. كن أول من يشارك!',
                    'No posts yet. Be the first to share!'))
          else
            for (final p in posts) _PostCard(post: p, myId: me.id),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Post post;
  final String myId;
  const _PostCard({required this.post, required this.myId});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final liked = post.likes.contains(myId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                radius: 16,
                child: Text(post.authorName.isEmpty
                    ? '?'
                    : td(post.authorName).characters.first)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(td(post.authorName),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Text(post.date, style: const TextStyle(fontSize: 11)),
          ]),
          const SizedBox(height: 8),
          Text(td(post.text)),
          const SizedBox(height: 6),
          Row(children: [
            CategoryChip(post.categoryId),
            const Spacer(),
            IconButton(
              onPressed: () => app.toggleLike(post),
              icon: Icon(liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.red : null),
            ),
            Text('${post.likes.length}'),
            if (post.authorId != myId)
              IconButton(
                tooltip: tr('إبلاغ', 'Report'),
                icon: const Icon(Icons.flag_outlined),
                onPressed: () async {
                  if (await confirm(
                      context,
                      tr('هل تريد الإبلاغ عن هذه المشاركة؟',
                          'Do you want to report this post?'))) {
                    await app.reportPost(post, 'محتوى غير مناسب');
                    if (context.mounted)
                      snack(
                          context,
                          tr('تم إرسال البلاغ للمراجعة',
                              'Report sent for review'));
                  }
                },
              ),
          ]),
        ]),
      ),
    );
  }
}
