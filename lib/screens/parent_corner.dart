import 'package:material_ui/material_ui.dart';

import '../data/syllabus.dart';
import '../models/question.dart';
import '../services/audio_tts_service.dart';
import '../services/progress_service.dart';

/// Hidden settings for parents. Only reachable through the ParentGate.
class ParentCorner extends StatefulWidget {
  const ParentCorner({super.key});
  static bool open = false; // pauses the screen-time guardrail while here
  @override
  State<ParentCorner> createState() => _ParentCornerState();
}

class _ParentCornerState extends State<ParentCorner> {
  final pr = ProgressService.I;

  @override
  void initState() {
    super.initState();
    ParentCorner.open = true;
  }

  @override
  void dispose() {
    ParentCorner.open = false;
    super.dispose();
  }

  Widget _section(String title, List<Widget> children) => Card(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...children,
          ]),
        ),
      );

  void _jump(String stage) {
    final id = Syllabus.firstLevelOf(stage);
    setState(() => pr.currentLevel = id);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${stage.toUpperCase()} unlocked — child starts at stage $id.')));
  }

  @override
  Widget build(BuildContext context) {
    final stats = pr.topicStats.entries.toList()
      ..sort((a, b) => _acc(a.value).compareTo(_acc(b.value)));
    final strong = stats.where((e) => _total(e.value) >= 4 && _acc(e.value) >= .8).map((e) => e.key).toList();
    final weak = stats.where((e) => _total(e.value) >= 4 && _acc(e.value) < .6).map((e) => e.key).toList();
    final totalStars = pr.stars.values.fold<int>(0, (a, b) => a + b);
    final used = pr.secondsToday ~/ 60;

    return Scaffold(
      appBar: AppBar(title: const Text('Parent Corner'), backgroundColor: const Color(0xFF6A1B9A), foregroundColor: Colors.white),
      body: ListView(children: [
        _section('Progress', [
          Text('Current stage: ${pr.currentLevel} of ${Syllabus.levels.length}  ·  ⭐ $totalStars stars'),
          Text("Today's play time: $used min (limit ${pr.dailyLimitMinutes == 0 ? 'off' : '${pr.dailyLimitMinutes} min'}${pr.bonusMinutesToday > 0 ? ' + ${pr.bonusMinutesToday} bonus' : ''})"),
        ]),
        _section('Jump / Unlock starting class', [
          Wrap(spacing: 10, children: [
            for (final s in const [['nursery', 'Nursery'], ['lkg', 'LKG'], ['ukg', 'UKG']])
              FilledButton.tonal(onPressed: () => _jump(s[0]), child: Text(s[1])),
          ]),
          const SizedBox(height: 6),
          Text(_ranges(), style: const TextStyle(color: Colors.black54)),
        ]),
        _section('Chiku\'s language', [
          SegmentedButton<LangMode>(
            segments: const [
              ButtonSegment(value: LangMode.bilingual, label: Text('Bilingual')),
              ButtonSegment(value: LangMode.hindi, label: Text('Hindi')),
              ButtonSegment(value: LangMode.english, label: Text('English')),
            ],
            selected: {pr.langMode},
            onSelectionChanged: (s) => setState(() => pr.langMode = s.first),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 10, children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.volume_up),
              label: const Text('Test Hindi voice'),
              onPressed: () => AudioTts.I.say(const [Say.hi('नमस्ते! मैं चीकू हूँ। क से कबूतर!')]),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.volume_up),
              label: const Text('Test English voice'),
              onPressed: () => AudioTts.I.say(const [Say.en('Hello! I am Chiku. A for Apple!')]),
            ),
          ]),
          const SizedBox(height: 6),
          const Text(
            'No voice? Turn up media volume, then open Android Settings → System → Languages → Text-to-speech → '
            'choose "Speech Services by Google" → Install voice data → Hindi (India) and English (India). '
            'After that Chiku speaks fully offline.',
            style: TextStyle(color: Colors.black54),
          ),
        ]),
        _section('Daily screen limit', [
          Text(pr.dailyLimitMinutes == 0 ? 'No limit' : '${pr.dailyLimitMinutes} minutes per day'),
          Slider(
            value: pr.dailyLimitMinutes.toDouble(),
            min: 0,
            max: 90,
            divisions: 18,
            label: pr.dailyLimitMinutes == 0 ? 'Off' : '${pr.dailyLimitMinutes} min',
            onChanged: (v) => setState(() => pr.dailyLimitMinutes = v.round()),
          ),
          OutlinedButton(onPressed: () => setState(() => pr.grantBonus(10)), child: const Text('Give 10 extra minutes today')),
        ]),
        _section('Topic report', [
          if (stats.isEmpty) const Text('Play a few stages to see the report.'),
          if (strong.isNotEmpty) Text('💪 Strong: ${strong.join(', ')}', style: const TextStyle(color: Colors.green)),
          if (weak.isNotEmpty) Text('🌱 Needs practice: ${weak.join(', ')}', style: const TextStyle(color: Colors.deepOrange)),
          const SizedBox(height: 8),
          for (final e in stats)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(flex: 5, child: Text(e.key)),
                Expanded(
                  flex: 4,
                  child: LinearProgressIndicator(
                    value: _acc(e.value),
                    minHeight: 8,
                    color: _acc(e.value) >= .8 ? Colors.green : (_acc(e.value) >= .6 ? Colors.amber : Colors.deepOrange),
                  ),
                ),
                SizedBox(width: 56, child: Text(' ${(_acc(e.value) * 100).round()}%', textAlign: TextAlign.end)),
              ]),
            ),
        ]),
        _section('Reset', [
          TextButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Reset all progress?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true) {
                await pr.resetProgress();
                setState(() {});
              }
            },
            child: const Text('Reset progress', style: TextStyle(color: Colors.red)),
          ),
        ]),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Powered by srs.darkspace | Created by Sartaz Sir',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black45, fontSize: 13),
          ),
        ),
      ]),
    );
  }

  static String _ranges() {
    String r(String st, String name) {
      final ids = Syllabus.levels.where((l) => l.stage == st).map((l) => l.id);
      return ids.isEmpty ? '' : '$name: stages ${ids.first}–${ids.last}';
    }

    return [r('nursery', 'Nursery'), r('lkg', 'LKG'), r('ukg', 'UKG')].join('  ·  ');
  }

  static int _total(List<int> v) => v[0] + v[1];
  static double _acc(List<int> v) => _total(v) == 0 ? 0 : v[0] / _total(v);
}
