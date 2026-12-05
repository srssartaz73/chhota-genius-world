import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../data/phrases.dart';
import '../data/question_factory.dart';
import '../data/syllabus.dart';
import '../games/build_games.dart';
import '../games/choice_games.dart';
import '../games/pop_game.dart';
import '../games/rhyme_game.dart';
import '../games/tracing_game.dart';
import '../models/question.dart';
import '../services/audio_tts_service.dart';
import '../services/progress_service.dart';
import '../widgets/chiku.dart';
import '../widgets/common.dart';

/// Plays one level: a few short rounds of ONE mechanic, then a reward.
class LevelScreen extends StatefulWidget {
  final Level level;
  const LevelScreen({super.key, required this.level});
  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  final audio = AudioTts.I;
  final progress = ProgressService.I;
  late final Phrases p = Phrases(progress.langMode);
  late final List<Question> qs = QuestionFactory(p).build(widget.level);
  int round = 0;
  int mistakes = 0;
  bool busy = false;
  bool reward = false;
  ChikuMood mood = ChikuMood.idle;
  BubbleGame? _bubbles;

  Question get q => qs[round];

  static const stageSky = {
    'nursery': [Color(0xFF8EDBFF), Color(0xFFC8F7C5)],
    'lkg': [Color(0xFFFFD3A5), Color(0xFFFD6585)],
    'ukg': [Color(0xFFA18CD1), Color(0xFFFBC2EB)],
  };

  @override
  void initState() {
    super.initState();
    _prepareRound();
    Future.delayed(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      await audio.say(p.levelStart(widget.level.topic));
      if (mounted) _speakPrompt();
    });
  }

  @override
  void dispose() {
    audio.stopVoice();
    super.dispose();
  }

  void _prepareRound() {
    _bubbles = (widget.level.mechanic == 'pop' && q is ChoiceQ) ? BubbleGame(q as ChoiceQ, _onBubble) : null;
  }

  Future<void> _speakPrompt() => audio.say(q.prompt);

  // ----------------------------------------------------------- answers
  bool _pick(int i) {
    final cq = q as ChoiceQ;
    if (i < 0) {
      // tile tapped (not dropped): just say its name
      audio.sfx('tap');
      final names = cq.optionNames[-1 - i];
      if (names.isNotEmpty) audio.say(names);
      return false;
    }
    if (busy) return false;
    if (i == cq.answer) {
      progress.recordAnswer(widget.level.topic, true);
      _correct([...cq.reveal, ...p.praise()]);
      return true;
    }
    mistakes++;
    progress.recordAnswer(widget.level.topic, false);
    audio.sfx('boing');
    final tapped = cq.optionNames[i];
    final target = cq.optionNames[cq.answer];
    audio.say(tapped.isNotEmpty && target.isNotEmpty ? p.wrongHint(tapped, target) : p.tryAgainSoft());
    return false;
  }

  void _onBubble(int i) {
    if (busy) return;
    final ok = _pick(i);
    if (ok) {
      audio.sfx('pop');
      _bubbles?.burst(i);
    } else {
      _bubbles?.wobble(i);
    }
  }

  Future<void> _correct(List<Say> speech) async {
    if (busy) return;
    busy = true;
    audio.sfx('sparkle');
    setState(() => mood = ChikuMood.happy);
    await audio.say(speech);
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    _next();
  }

  void _next() {
    if (round + 1 < qs.length) {
      setState(() {
        round++;
        busy = false;
        mood = ChikuMood.idle;
        _prepareRound();
      });
      audio.sfx('whoosh');
      _speakPrompt();
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final stars = mistakes == 0 ? 3 : (mistakes <= 3 ? 2 : 1);
    progress.completeLevel(widget.level.id, stars, Syllabus.levels.length);
    setState(() {
      reward = true;
      mood = ChikuMood.happy;
    });
    audio.sfx('applause');
    await audio.say(p.levelDone());
    audio.sfx('giggle');
    await Future.delayed(const Duration(milliseconds: 1400));
    if (mounted) Navigator.of(context).pop(true);
  }

  // ----------------------------------------------------------- UI
  Widget _game() {
    final m = widget.level.mechanic;
    final cur = q;
    final key = ValueKey('r$round');
    if (cur is RhymeQ) {
      return RhymeGame(
        key: key,
        q: cur,
        sing: (line) {
          audio.sfx('sparkle');
          return audio.say([Say(line, cur.lang)]);
        },
        onDone: () => _correct(p.praise()),
      );
    }
    if (cur is TraceQ) {
      return TracingGame(
        key: key,
        q: cur,
        onDone: () {
          progress.recordAnswer(widget.level.topic, true);
          _correct([...cur.name, ...p.praise()]);
        },
        onOffPath: () {
          mistakes++;
          progress.recordAnswer(widget.level.topic, false);
          audio.sfx('boing');
          audio.say(p.traceMore());
        },
        onNeedMore: () => audio.say(p.traceMore()),
      );
    }
    if (cur is CountQ) {
      return CountBasketGame(
        key: key,
        q: cur,
        onCount: (k) {
          audio.sfx('pop');
          audio.say([p.en ? Say.en('$k') : Say.hi(Syllabus.hiNumber(k))]);
        },
        onDone: () {
          progress.recordAnswer(widget.level.topic, true);
          _correct([...p.number(cur.count, Syllabus.hiNumber(cur.count)), ...p.praise()]);
        },
      );
    }
    if (cur is WordQ) {
      return WordBuildGame(
        key: key,
        q: cur,
        onPiece: (piece, ok, want) {
          if (ok) {
            audio.sfx('pop');
            audio.say([Say(piece, cur.pieceLang)]);
          } else {
            mistakes++;
            progress.recordAnswer(widget.level.topic, false);
            audio.sfx('boing');
            audio.say(p.wrongHint([Say(piece, cur.pieceLang)], [Say(want, cur.pieceLang)]));
          }
        },
        onDone: () {
          progress.recordAnswer(widget.level.topic, true);
          _correct([Say(cur.pieces.join(cur.pieceLang == Lang.en ? ', ' : ' '), cur.pieceLang), cur.word, ...p.praise()]);
        },
      );
    }
    final cq = cur as ChoiceQ;
    if (m == 'pop' && _bubbles != null && cq.options.every((o) => o.flameDrawable)) {
      return Column(children: [
        if (cq.stage.isNotEmpty) StageStrip(stage: cq.stage, cell: 90),
        Expanded(child: GameWidget(key: key, game: _bubbles!)),
      ]);
    }
    if (m == 'drag') return DragAnswerGame(key: key, q: cq, onPick: _pick);
    return ListenMatchGame(key: key, q: cq, onPick: _pick);
  }

  @override
  Widget build(BuildContext context) {
    final sky = stageSky[widget.level.stage] ?? stageSky['nursery']!;
    return Scaffold(
      body: SkyBackground(
        colors: sky,
        child: SafeArea(
          child: Stack(children: [
            // the one and only game — full focus
            Positioned.fill(
              top: 36,
              bottom: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: AnimatedSwitcher(duration: const Duration(milliseconds: 400), child: _game()),
              ),
            ),
            // tiny round-progress dots (no numbers, no timer)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < qs.length; i++)
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < round || reward ? Colors.amber : Colors.white.withValues(alpha: i == round ? .95 : .45),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // home (icon only)
            Positioned(
              top: 0,
              left: 0,
              child: IconButton(
                iconSize: 30,
                color: Colors.white.withValues(alpha: .8),
                icon: const Icon(Icons.home_rounded),
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            // Chiku — tap to hear the instruction again
            Positioned(
              left: 4,
              bottom: 8,
              child: GestureDetector(
                onTap: () {
                  audio.sfx('giggle');
                  _speakPrompt();
                },
                child: Chiku(size: 92, mood: mood),
              ),
            ),
            if (reward) ...[
              const Positioned.fill(child: Confetti()),
              Center(
                child: PopIn(
                  child: Column(mainAxisSize: MainAxisSize.min, children: const [
                    Text('⭐', style: TextStyle(fontSize: 140)),
                    Chiku(size: 160, mood: ChikuMood.happy),
                  ]),
                ),
              ),
            ],
            const Watermark(),
          ]),
        ),
      ),
    );
  }
}
