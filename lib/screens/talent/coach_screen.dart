import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/ai_engine.dart';
import '../../state/app_state.dart';
import '../../l10n/tr.dart';

class _Msg {
  final String text;
  final bool mine;
  _Msg(this.text, this.mine);
}

/// Chat with the TalentX coach. The reply logic lives in AiEngine.coachReply,
/// so it can later be swapped for a real LLM API call without touching the UI.
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});
  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];

  List<String> get _quick => [
        tr('ما هي مواهبي؟', 'What are my talents?'),
        tr('ما خطوتي التالية؟', 'What is my next step?'),
        tr('اقترح لي كورسات', 'Suggest courses for me'),
        tr('اقترح لي فرصًا', 'Suggest opportunities for me'),
        tr('تحدي اليوم', 'Today\'s challenge'),
        tr('ما مستوى تقدمي؟', 'What is my progress level?'),
      ];

  @override
  void initState() {
    super.initState();
    final name = td(context.read<AppState>().user!.name).split(' ').first;
    _msgs.add(_Msg(
        tr('أهلًا $name! أنا مدرّب TalentX الذكي 🤖\nاسألني عن مواهبك أو خطوات تطويرك أو الفرص المناسبة لك.',
            'Hi $name! I\'m the TalentX smart coach 🤖\nAsk me about your talents, development steps, or suitable opportunities.'),
        false));
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    final app = context.read<AppState>();
    final reply = AiEngine.coachReply(app.user!, text, app.db.opportunities);
    setState(() {
      _msgs.add(_Msg(text.trim(), true));
      _msgs.add(_Msg(reply, false));
    });
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 200,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('المدرّب الذكي', 'Smart Coach'))),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            itemCount: _msgs.length,
            itemBuilder: (_, i) {
              final m = _msgs[i];
              return Align(
                alignment: m.mine
                    ? AlignmentDirectional.centerStart
                    : AlignmentDirectional.centerEnd,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8),
                  decoration: BoxDecoration(
                    color: m.mine ? scheme.primaryContainer : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: SelectableText(m.text),
                ),
              );
            },
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final q in _quick)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ActionChip(label: Text(q), onPressed: () => _send(q)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                onSubmitted: _send,
                decoration: InputDecoration(
                    hintText: tr('اكتب سؤالك...', 'Type your question...')),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () => _send(_ctrl.text),
              icon: const Icon(Icons.send),
            ),
          ]),
        ),
      ]),
    );
  }
}
