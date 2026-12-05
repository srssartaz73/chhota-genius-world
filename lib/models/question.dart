/// Core data models for the level engine.
library;

enum Lang { en, hi }

/// Parent-selected voice/instruction language.
enum LangMode { bilingual, hindi, english }

/// One spoken segment. A prompt is a list of segments so a Hindi sentence
/// can contain an English letter spoken by the English voice.
class Say {
  final String text;
  final Lang lang;
  const Say(this.text, this.lang);
  const Say.en(this.text) : lang = Lang.en;
  const Say.hi(this.text) : lang = Lang.hi;
}

/// What a tile / bubble / card shows. Pictures are emoji (rendered by the
/// phone's built-in colour-emoji font) or vector drawings, so the whole game
/// works 100% offline with zero image downloads.
enum VisKind { emoji, text, color, shape, clock, coin, signal, objects, tens, sized }

class Vis {
  final VisKind kind;
  final String value;

  /// objects: how many; sized: scale 0..1; clock: minutes; text: font scale
  final double n;
  const Vis(this.kind, this.value, [this.n = 0]);

  const Vis.emoji(this.value) : kind = VisKind.emoji, n = 0;
  const Vis.text(this.value) : kind = VisKind.text, n = 0;
  const Vis.color(this.value) : kind = VisKind.color, n = 0;
  const Vis.shape(this.value) : kind = VisKind.shape, n = 0;
  const Vis.coin(int rupees) : kind = VisKind.coin, value = '', n = rupees + 0.0;
  const Vis.clock(int hour) : kind = VisKind.clock, value = '', n = hour + 0.0;
  const Vis.signal(this.value) : kind = VisKind.signal, n = 0;
  const Vis.objects(this.value, int count) : kind = VisKind.objects, n = count + 0.0;
  const Vis.tens(int number) : kind = VisKind.tens, value = '', n = number + 0.0;
  const Vis.sized(this.value, double scale) : kind = VisKind.sized, n = scale;

  /// Bubbles inside the Flame pop game can only draw text/emoji/colour.
  bool get flameDrawable =>
      kind == VisKind.emoji || kind == VisKind.text || kind == VisKind.color;
}

abstract class Question {
  /// What Chiku says when this round starts.
  final List<Say> prompt;
  const Question(this.prompt);
}

/// Pick the right option (pop bubbles, listen cards or drag-to-slot).
class ChoiceQ extends Question {
  /// Optional big picture shown above the options (e.g. "🍎🍎 + 🍎 = ?").
  final List<Vis> stage;
  final List<Vis> options;
  final int answer;

  /// How each option is spoken, used for the warm "this is X, let's find Y" hint.
  final List<List<Say>> optionNames;

  /// Spoken when the child taps an option (tap & speak).
  final bool speakOnTap;

  /// What Chiku says after the right answer (e.g. "A for Apple!").
  final List<Say> reveal;

  const ChoiceQ({
    required List<Say> prompt,
    this.stage = const [],
    required this.options,
    required this.answer,
    required this.optionNames,
    this.speakOnTap = true,
    this.reveal = const [],
  }) : super(prompt);
}

class TraceQ extends Question {
  final String glyph;
  final List<Say> name;
  final bool devanagari;
  const TraceQ(super.prompt, this.glyph, this.name, {this.devanagari = false});
}

class CountQ extends Question {
  final String emoji;
  final int count;
  final Lang numberLang;
  const CountQ(super.prompt, this.emoji, this.count, this.numberLang);
}

class WordQ extends Question {
  final List<String> pieces; // correct order
  final List<String> tiles; // shuffled pieces + distractors
  final String emoji;
  final Say word;
  final Lang pieceLang;
  const WordQ(super.prompt, this.pieces, this.tiles, this.emoji, this.word, this.pieceLang);
}

class RhymeQ extends Question {
  final String title;
  final Lang lang;
  final List<List<String>> lines; // [text, emoji]
  const RhymeQ(super.prompt, this.title, this.lang, this.lines);
}

class Level {
  final int id;
  final String stage; // nursery | lkg | ukg
  final String topic;
  final String mechanic; // pop | listen | drag | trace | rhyme
  final String gen;
  final Map<String, dynamic> args;
  const Level(this.id, this.stage, this.topic, this.mechanic, this.gen, this.args);

  factory Level.fromJson(Map<String, dynamic> j) => Level(
        j['id'] as int,
        j['stage'] as String,
        j['topic'] as String,
        j['mechanic'] as String,
        j['gen'] as String,
        Map<String, dynamic>.from(j['args'] as Map),
      );

  int argInt(String k, [int d = 0]) => (args[k] as num?)?.toInt() ?? d;
  String argStr(String k, [String d = '']) => (args[k] as String?) ?? d;
}
