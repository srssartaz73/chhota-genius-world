import 'dart:math';

import '../models/question.dart';
import 'phrases.dart';
import 'syllabus.dart';

/// Turns one curriculum entry (lib/data/syllabus/curriculum.json) into the
/// rounds a child plays. Every generator draws from the JSON packs, so the
/// whole Nursery → UKG syllabus is data-driven.
class QuestionFactory {
  final Phrases p;
  final Random r;
  QuestionFactory(this.p, {int? seed}) : r = Random(seed);

  static const rounds = 4;

  List<Question> build(Level lv) {
    final out = _build(lv);
    return out.isEmpty ? _numberPop(1, 5) : out;
  }

  List<Question> _build(Level lv) {
    final a = lv.args;
    int from = (a['from'] as num?)?.toInt() ?? 0;
    int to = (a['to'] as num?)?.toInt() ?? 0;
    switch (lv.gen) {
      case 'letter_pop':
        return _letterPop(from, to, lv.argStr('case', 'upper') == 'lower');
      case 'letter_phonics':
        return _letterPhonics(from, to);
      case 'trace_letters':
        return Syllabus.englishLetters.sublist(from, to).map((l) {
          final lower = lv.argStr('case', 'upper') == 'lower';
          final g = (lower ? l['lower'] : l['upper']) as String;
          final name = [Say.en(lower ? 'small ${l['upper']}' : '${l['upper']}')];
          return TraceQ(p.traceThis(name), g, name);
        }).toList();
      case 'swar_pop':
        return _hindiPop(Syllabus.swar, from, to);
      case 'vyanjan_pop':
        return _hindiPop(Syllabus.vyanjan, from, to);
      case 'swar_words':
        return _hindiWords(Syllabus.swar, from, to);
      case 'vyanjan_words':
        return _hindiWords(Syllabus.vyanjan, from, to);
      case 'trace_swar':
        return _hindiTrace(Syllabus.swar, from, to);
      case 'trace_vyanjan':
        return _hindiTrace(Syllabus.vyanjan, from, to);
      case 'number_pop':
        return _numberPop(from, to);
      case 'count_basket':
        return List.generate(3, (_) {
          final n = from + r.nextInt(to - from + 1);
          final objs = (Syllabus.math['count_objects'] as List).cast<String>();
          final e = objs[r.nextInt(objs.length)];
          return CountQ(p.countInto(n, _num(n), 'things'), e, n, p.en ? Lang.en : Lang.hi);
        });
      case 'trace_numbers':
        return [for (var n = from; n <= to; n++) TraceQ(p.traceThis(_num(n)), '$n', _num(n))];
      case 'shapes':
        return _shapes(lv.argInt('count', 4));
      case 'big_small':
        return _bigSmall(false);
      case 'tall_short':
        return _bigSmall(true);
      case 'color_pop':
        return _colors(from, to);
      case 'evs_listen':
        return _evs(lv.argStr('cat'), pop: false);
      case 'evs_pop':
        return _evs(lv.argStr('cat'), pop: true);
      case 'animal_sounds':
        return _animalSounds(lv.argStr('cat'));
      case 'habits':
        return _habits();
      case 'case_match':
        return _caseMatch(from, to);
      case 'sight_words':
        return _sightWords(from, to);
      case 'word_build':
        return _wordBuild(lv.argStr('list', 'cvc'), from, to);
      case 'number_names':
        return _numberNames(from, to);
      case 'missing':
        return _sequence(from, to, 'missing');
      case 'before':
        return _sequence(from, to, 'before');
      case 'after':
        return _sequence(from, to, 'after');
      case 'between':
        return _sequence(from, to, 'between');
      case 'greater_smaller':
        return _compare(lv.argInt('max', 10), a['equal'] == true);
      case 'pattern':
        return _pattern(lv.argInt('level', 1));
      case 'addition':
        return _arith(lv.argInt('max', 5), true);
      case 'subtraction':
        return _arith(lv.argInt('max', 5), false);
      case 'skip':
        return _skip(lv.argInt('step', 2));
      case 'tens_count':
        return _tens(from, to);
      case 'clock':
        return _clock();
      case 'coins':
        return _coins();
      case 'traffic':
        return _traffic();
      case 'sentences':
        return _sentences(from, to);
      case 'matra_join':
        return _matraJoin(lv.argInt('index'));
      case 'matra_words':
        return _matraWords(from, to);
      case 'hindi_word_build':
        return _hindiWordBuild(from, to);
      case 'rhyme':
        final rh = Syllabus.rhymes[lv.argInt('index') % Syllabus.rhymes.length];
        return [
          RhymeQ(
            p.rhymeIntro(rh['title'] as String),
            rh['title'] as String,
            rh['lang'] == 'hi' ? Lang.hi : Lang.en,
            (rh['lines'] as List).map((e) => (e as List).cast<String>()).toList(),
          )
        ];
    }
    return _numberPop(1, 5);
  }

  // ------------------------------------------------------------ helpers
  List<Say> _num(int n) => p.number(n, Syllabus.hiNumber(n.clamp(0, 100)));

  /// Pick [k] distinct indices from 0..n-1 excluding [correct], then insert
  /// the correct one at a random position. Returns (indices, answerPos).
  (List<int>, int) _choices(int n, int correct, int k) {
    final pool = List.generate(n, (i) => i)..remove(correct);
    pool.shuffle(r);
    final picked = pool.take(min(k, pool.length)).toList();
    final pos = r.nextInt(picked.length + 1);
    picked.insert(pos, correct);
    return (picked, pos);
  }

  List<int> _targets(int from, int to, [int count = rounds]) {
    final l = List.generate(to - from, (i) => from + i)..shuffle(r);
    while (l.length < count) {
      l.add(from + r.nextInt(max(1, to - from)));
    }
    return l.take(min(max(count, to - from), 6)).toList();
  }

  // ------------------------------------------------------------ english
  List<Question> _letterPop(int from, int to, bool lower) {
    final L = Syllabus.englishLetters;
    Say name(int i) => Say.en(lower ? 'small ${L[i]['upper']}' : '${L[i]['upper']}');
    return _targets(from, to).map((t) {
      final (idx, pos) = _choices(26, t, 3);
      return ChoiceQ(
        prompt: p.popThe([name(t)]),
        options: idx.map((i) => Vis.text((lower ? L[i]['lower'] : L[i]['upper']) as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => [name(i)]).toList(),
        reveal: [Say.en('${L[t]['upper']} for ${L[t]['word']}!')],
      );
    }).toList();
  }

  List<Question> _letterPhonics(int from, int to) {
    final L = Syllabus.englishLetters;
    return _targets(from, to).map((t) {
      final (idx, pos) = _choices(26, t, 2);
      final u = L[t]['upper'];
      final s = L[t]['sound'];
      return ChoiceQ(
        prompt: [
          Say.en('$u says $s, $s.'),
          if (p.en) Say.en('Which picture starts with $u?') else ...[Say.en('$u'), const Say.hi('से क्या शुरू होता है?')],
        ],
        options: idx.map((i) => Vis.emoji(L[i]['emoji'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => [Say.en(L[i]['word'] as String)]).toList(),
        reveal: [Say.en('$u for ${L[t]['word']}!')],
      );
    }).toList();
  }

  List<Question> _caseMatch(int from, int to) {
    final L = Syllabus.englishLetters;
    return _targets(from, to).map((t) {
      final (idx, pos) = _choices(26, t, 2);
      final u = L[t]['upper'] as String;
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('Find small $u for big $u!')]
            : [const Say.hi('बड़े'), Say.en(u), const Say.hi('का छोटा दोस्त खींचो!')],
        stage: [Vis.text(u)],
        options: idx.map((i) => Vis.text(L[i]['lower'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => [Say.en('small ${L[i]['upper']}')]).toList(),
      );
    }).toList();
  }

  List<Question> _sightWords(int from, int to) {
    final w = (Syllabus.englishWords['sight'] as List).cast<String>();
    return _targets(from, min(to, w.length)).map((t) {
      final (idx, pos) = _choices(w.length, t, 2);
      return ChoiceQ(
        prompt: p.find([Say.en(w[t])]),
        options: idx.map((i) => Vis.text(w[i])).toList(),
        answer: pos,
        optionNames: idx.map((i) => [Say.en(w[i])]).toList(),
      );
    }).toList();
  }

  List<Question> _wordBuild(String list, int from, int to) {
    final words = (Syllabus.englishWords[list] as List).cast<Map>();
    const abc = 'abcdefghijklmnopqrstuvwxyz';
    return words.sublist(from, min(to, words.length)).map((m) {
      final w = m['word'] as String;
      final pieces = w.split('');
      final tiles = [...pieces];
      while (tiles.length < pieces.length + 2) {
        final c = abc[r.nextInt(26)];
        if (!tiles.contains(c)) tiles.add(c);
      }
      tiles.shuffle(r);
      return WordQ(p.buildWord(Say.en(w)), pieces, tiles, m['emoji'] as String, Say.en(w), Lang.en);
    }).toList();
  }

  List<Question> _sentences(int from, int to) {
    final s = (Syllabus.englishWords['sentences'] as List).cast<Map>();
    return [
      for (var t = from; t < min(to, s.length); t++)
        () {
          final (idx, pos) = _choices(s.length, t, 2);
          return ChoiceQ(
            prompt: [
              Say.en(s[t]['text'] as String),
              p.en ? const Say.en('Tap the picture!') : const Say.hi('इसकी तस्वीर पर टैप करो!'),
            ],
            options: idx.map((i) => Vis.emoji(s[i]['emoji'] as String)).toList(),
            answer: pos,
            optionNames: idx.map((i) => [Say.en(s[i]['text'] as String)]).toList(),
            speakOnTap: false,
            reveal: [Say.en(s[t]['text'] as String)],
          );
        }()
    ];
  }

  // ------------------------------------------------------------ hindi
  List<Question> _hindiPop(List<Map<String, dynamic>> list, int from, int to) {
    return _targets(from, to).map((t) {
      final (idx, pos) = _choices(list.length, t, 3);
      final c = list[t]['char'] as String;
      return ChoiceQ(
        prompt: p.en
            ? [const Say.en('Pop the bubble with'), Say.hi(c)]
            : [Say.hi(c), const Say.hi('वाला गुब्बारा फोड़ो!')],
        options: idx.map((i) => Vis.text(list[i]['char'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => [Say.hi(list[i]['char'] as String)]).toList(),
        reveal: list[t]['word'] != c ? [Say.hi('$c से ${list[t]['word']}!')] : [Say.hi(c)],
      );
    }).toList();
  }

  List<Question> _hindiWords(List<Map<String, dynamic>> list, int from, int to) {
    final valid = [for (var i = 0; i < list.length; i++) if (list[i]['word'] != list[i]['char']) i];
    var targets = valid.where((i) => i >= from && i < to).toList();
    if (targets.isEmpty) targets = valid.sublist(max(0, valid.length - 3));
    targets.shuffle(r);
    return targets.map((t) {
      final others = valid.where((i) => i != t).toList()..shuffle(r);
      final idx = [t, others[0], others[1]]..shuffle(r);
      final c = list[t]['char'];
      final w = list[t]['word'];
      return ChoiceQ(
        prompt: [Say.hi('$c से $w।'), Say.hi('$w कहाँ है?')],
        options: idx.map((i) => Vis.emoji(list[i]['emoji'] as String)).toList(),
        answer: idx.indexOf(t),
        optionNames: idx.map((i) => [Say.hi(list[i]['word'] as String)]).toList(),
        reveal: [Say.hi('$c से $w!')],
      );
    }).toList();
  }

  List<Question> _hindiTrace(List<Map<String, dynamic>> list, int from, int to) =>
      list.sublist(from, min(to, list.length)).map((m) {
        final c = m['char'] as String;
        return TraceQ(
          p.en ? [const Say.en('Draw'), Say.hi(c), const Say.en('with your magic finger!')] : [const Say.hi('जादुई उंगली से'), Say.hi(c), const Say.hi('बनाओ!')],
          c,
          [Say.hi(c)],
          devanagari: true,
        );
      }).toList();

  List<Question> _matraJoin(int index) {
    final ms = (Syllabus.hindiWords['matras'] as List).cast<Map>();
    final m = ms[index];
    const cons = ['क', 'ग', 'म', 'न', 'र', 'ल', 'स', 'प', 'ब', 'ज'];
    final cs = [...cons]..shuffle(r);
    return cs.take(rounds).map((c) {
      final others = List.generate(ms.length, (i) => i)..remove(index)..shuffle(r);
      final idx = [index, others[0], others[1]]..shuffle(r);
      final result = '$c${m['matra']}';
      return ChoiceQ(
        prompt: [Say.hi('$c में ${m['name']} की मात्रा लगाओ, बनेगा $result!'), ...p.dragAnswer()],
        stage: [Vis.text(c), const Vis.text('+'), const Vis.text('?'), const Vis.text('='), Vis.text(result)],
        options: idx.map((i) => Vis.text('◌${ms[i]['matra']}')).toList(),
        answer: idx.indexOf(index),
        optionNames: idx.map((i) => [Say.hi('${ms[i]['name']} की मात्रा')]).toList(),
        reveal: [Say.hi('$c ${m['name']} की मात्रा, $result!')],
      );
    }).toList();
  }

  List<Question> _matraWords(int from, int to) {
    final ms = (Syllabus.hindiWords['matras'] as List).cast<Map>();
    final pool = <List<String>>[];
    for (var i = from; i < min(to, ms.length); i++) {
      for (final w in (ms[i]['words'] as List)) {
        pool.add((w as List).cast<String>());
      }
    }
    pool.shuffle(r);
    return pool.take(5).map((w) {
      final others = pool.where((o) => o[0] != w[0]).toList()..shuffle(r);
      final opts = [w, others[0], others[1]]..shuffle(r);
      return ChoiceQ(
        prompt: [Say.hi('${w[0]} कहाँ है?')],
        options: opts.map((o) => Vis.emoji(o[1])).toList(),
        answer: opts.indexOf(w),
        optionNames: opts.map((o) => [Say.hi(o[0])]).toList(),
        reveal: [Say.hi(w[0])],
      );
    }).toList();
  }

  List<Question> _hindiWordBuild(int from, int to) {
    final bina = (Syllabus.hindiWords['bina_matra'] as List).cast<List>();
    const extra = ['क', 'म', 'स', 'न', 'प', 'ज', 'ह', 'द'];
    return bina.sublist(from, min(to, bina.length)).map((b) {
      final w = b[0] as String;
      final pieces = w.characters();
      final tiles = [...pieces];
      for (final e in ([...extra]..shuffle(r))) {
        if (tiles.length >= pieces.length + 2) break;
        if (!tiles.contains(e)) tiles.add(e);
      }
      tiles.shuffle(r);
      return WordQ([Say.hi(w), const Say.hi('शब्द बनाओ!')], pieces, tiles, b[1] as String, Say.hi(w), Lang.hi);
    }).toList();
  }

  // ------------------------------------------------------------ math
  List<Question> _numberPop(int from, int to) {
    return List.generate(5, (_) {
      final t = from + r.nextInt(to - from + 1);
      final set = <int>{t};
      while (set.length < 4) {
        set.add(max(0, from + r.nextInt(to - from + 1 + 3)));
      }
      final opts = set.toList()..shuffle(r);
      return ChoiceQ(
        prompt: p.popThe(_num(t)),
        options: opts.map((n) => Vis.text('$n')).toList(),
        answer: opts.indexOf(t),
        optionNames: opts.map(_num).toList(),
      );
    });
  }

  List<Question> _numberNames(int from, int to) {
    final names = (Syllabus.math['en_names'] as List).cast<String>();
    return _targets(from, to + 1).map((t) {
      final set = <int>{t};
      while (set.length < 3) {
        set.add(from + r.nextInt(to - from + 1));
      }
      final opts = set.toList()..shuffle(r);
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('$t. Find the word $t!')]
            : [Say.en('$t'), Say.hi('${Syllabus.hiNumber(t)}। इसका नाम ढूंढो!')],
        stage: [Vis.text('$t')],
        options: opts.map((n) => Vis.text(names[n])).toList(),
        answer: opts.indexOf(t),
        optionNames: opts.map((n) => [Say.en(names[n])]).toList(),
      );
    }).toList();
  }

  List<Question> _sequence(int from, int to, String kind) {
    return List.generate(rounds, (_) {
      final n = from + 1 + r.nextInt(max(1, to - from - 2));
      late List<Vis> stage;
      late List<Say> prompt;
      switch (kind) {
        case 'before':
          stage = [const Vis.text('?'), Vis.text('${n + 1}')];
          prompt = p.en ? [Say.en('What comes before ${n + 1}?')] : [Say.en('${n + 1}'), const Say.hi('से पहले क्या आता है?')];
          break;
        case 'after':
          stage = [Vis.text('${n - 1}'), const Vis.text('?')];
          prompt = p.en ? [Say.en('What comes after ${n - 1}?')] : [Say.en('${n - 1}'), const Say.hi('के बाद क्या आता है?')];
          break;
        case 'between':
          stage = [Vis.text('${n - 1}'), const Vis.text('?'), Vis.text('${n + 1}')];
          prompt = p.en
              ? [Say.en('What comes between ${n - 1} and ${n + 1}?')]
              : [Say.en('${n - 1}'), const Say.hi('और'), Say.en('${n + 1}'), const Say.hi('के बीच में कौन?')];
          break;
        default:
          stage = [Vis.text('${n - 1}'), const Vis.text('?'), Vis.text('${n + 1}'), Vis.text('${n + 2}')];
          prompt = p.en ? [const Say.en('Which number is missing from the train?')] : [const Say.hi('रेलगाड़ी में कौन सा नंबर गायब है?')];
      }
      final set = <int>{n, n + 2, max(0, n - 2)};
      final opts = set.toList()..shuffle(r);
      return ChoiceQ(
        prompt: [...prompt, ...p.dragAnswer()],
        stage: stage,
        options: opts.map((x) => Vis.text('$x')).toList(),
        answer: opts.indexOf(n),
        optionNames: opts.map(_num).toList(),
      );
    });
  }

  List<Question> _skip(int step) {
    return List.generate(rounds, (_) {
      final start = step * r.nextInt(max(1, 100 ~/ step - 4));
      final seq = List.generate(5, (i) => start + step * (i + 1));
      final gap = 1 + r.nextInt(3);
      final ans = seq[gap];
      final opts = {ans, ans + 1, max(0, ans - 1)}.toList()..shuffle(r);
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('Count by $step! Which number is hiding?')]
            : [Say.en('$step'), const Say.hi('-'), Say.en('$step'), const Say.hi('करके गिनो! कौन सा नंबर छिपा है?')],
        stage: [for (var i = 0; i < seq.length; i++) Vis.text(i == gap ? '?' : '${seq[i]}')],
        options: opts.map((x) => Vis.text('$x')).toList(),
        answer: opts.indexOf(ans),
        optionNames: opts.map(_num).toList(),
      );
    });
  }

  List<Question> _compare(int maxN, bool equal) {
    return List.generate(rounds, (i) {
      final a = 1 + r.nextInt(maxN);
      var b = 1 + r.nextInt(maxN);
      if (equal && i.isEven) b = a;
      final sym = a > b ? '>' : (a < b ? '<' : '=');
      const syms = ['>', '<', '='];
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('$a and $b. Which sign fits? The crocodile mouth eats the bigger number!')]
            : [Say.en('$a'), const Say.hi('और'), Say.en('$b'), const Say.hi('। सही निशान चुनो! मगरमच्छ का मुँह बड़ी संख्या खाता है!')],
        stage: [Vis.text('$a'), const Vis.text('?'), Vis.text('$b')],
        options: syms.map((s) => Vis.text(s)).toList(),
        answer: syms.indexOf(sym),
        optionNames: [
          p.thing('greater than', 'बड़ा'),
          p.thing('smaller than', 'छोटा'),
          p.thing('equal', 'बराबर'),
        ],
      );
    });
  }

  List<Question> _arith(int maxN, bool add) {
    final objs = (Syllabus.math['count_objects'] as List).cast<String>();
    return List.generate(rounds, (_) {
      late int a, b, ans;
      if (add) {
        a = 1 + r.nextInt(maxN - 1);
        b = 1 + r.nextInt(max(1, maxN - a));
        ans = a + b;
      } else {
        a = 2 + r.nextInt(maxN - 1);
        b = 1 + r.nextInt(a - 1);
        ans = a - b;
      }
      final e = objs[r.nextInt(objs.length)];
      final opts = {ans, ans + 1, max(0, ans - 1), ans + 2}.take(3).toList()..shuffle(r);
      final prompt = p.en
          ? [Say.en(add ? '$a plus $b makes how many?' : '$a take away $b leaves how many?')]
          : (add
              ? [..._num(a), const Say.hi('और'), ..._num(b), const Say.hi('मिलाकर कितने?')]
              : [..._num(a), const Say.hi('में से'), ..._num(b), const Say.hi('गए, कितने बचे?')]);
      return ChoiceQ(
        prompt: [...prompt],
        stage: [Vis.objects(e, a), Vis.text(add ? '+' : '−'), Vis.objects(e, b), const Vis.text('='), const Vis.text('?')],
        options: opts.map((x) => Vis.text('$x')).toList(),
        answer: opts.indexOf(ans),
        optionNames: opts.map(_num).toList(),
        reveal: p.en
            ? [Say.en('$a ${add ? 'plus' : 'minus'} $b equals $ans!')]
            : [Say.en('$a ${add ? '+' : '−'} $b = $ans!')],
      );
    });
  }

  List<Question> _tens(int from, int to) {
    return List.generate(rounds, (_) {
      final n = from + r.nextInt(to - from + 1);
      final opts = {n, n + 10 <= 100 ? n + 10 : n - 10, n + 1 <= 100 ? n + 1 : n - 2}.toList()..shuffle(r);
      return ChoiceQ(
        prompt: p.en
            ? [const Say.en('Count the tens sticks and the ones. How many?')]
            : [const Say.hi('दस-दस के बंडल और एक-एक गिनो। कितने हुए?')],
        stage: [Vis.tens(n)],
        options: opts.map((x) => Vis.text('$x')).toList(),
        answer: opts.indexOf(n),
        optionNames: opts.map(_num).toList(),
      );
    });
  }

  List<Question> _shapes(int count) {
    final s = (Syllabus.math['shapes'] as List).cast<Map>().take(count).toList();
    return _targets(0, s.length).map((t) {
      final (idx, pos) = _choices(s.length, t, 2);
      return ChoiceQ(
        prompt: p.find(p.thing(s[t]['en'] as String, s[t]['hi'] as String)),
        options: idx.map((i) => Vis.shape(s[i]['id'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => p.thing(s[i]['en'] as String, s[i]['hi'] as String)).toList(),
      );
    }).toList();
  }

  List<Question> _bigSmall(bool tall) {
    const em = ['🐘', '🍎', '⚽', '🌳', '🏠', '🐶', '🚗', '🎈'];
    return List.generate(rounds, (i) {
      final e = em[r.nextInt(em.length)];
      final wantBig = i.isEven;
      final bigFirst = r.nextBool();
      final opts = tall
          ? [Vis(VisKind.shape, 'bar', bigFirst ? 1.0 : 0.45), Vis(VisKind.shape, 'bar', bigFirst ? 0.45 : 1.0)]
          : [Vis.sized(e, bigFirst ? 1.0 : 0.45), Vis.sized(e, bigFirst ? 0.45 : 1.0)];
      final bigName = tall ? p.thing('tall', 'लंबा') : p.thing('big', 'बड़ा');
      final smallName = tall ? p.thing('short', 'छोटा') : p.thing('small', 'छोटा');
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('Which one is ${wantBig ? (tall ? 'tall' : 'big') : (tall ? 'short' : 'small')}?')]
            : [...(wantBig ? bigName : smallName), const Say.hi('वाला कौन सा है?')],
        options: opts,
        answer: (wantBig == bigFirst) ? 0 : 1,
        optionNames: bigFirst ? [bigName, smallName] : [smallName, bigName],
      );
    });
  }

  List<Question> _colors(int from, int to) {
    final c = Syllabus.evsCat('colors');
    return _targets(from, min(to, c.length)).map((t) {
      final (idx, pos) = _choices(min(to, c.length), t, 3);
      return ChoiceQ(
        prompt: p.popThe(p.thing(c[t]['en'] as String, c[t]['hi'] as String)),
        options: idx.map((i) => Vis.color(c[i]['hex'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => p.thing(c[i]['en'] as String, c[i]['hi'] as String)).toList(),
      );
    }).toList();
  }

  List<Question> _evs(String cat, {required bool pop}) {
    final items = Syllabus.evsCat(cat);
    return _targets(0, items.length, 5).take(5).map((t) {
      final (idx, pos) = _choices(items.length, t, pop ? 3 : 2);
      final name = p.thing(items[t]['en'] as String, items[t]['hi'] as String);
      return ChoiceQ(
        prompt: pop ? p.feed(name) : p.whereIs(name),
        options: idx.map((i) => Vis.emoji(items[i]['emoji'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => p.thing(items[i]['en'] as String, items[i]['hi'] as String)).toList(),
      );
    }).toList();
  }

  List<Question> _animalSounds(String cat) {
    final items = Syllabus.evsCat(cat).where((m) => m['sound_en'] != null).toList();
    final ts = List.generate(items.length, (i) => i)..shuffle(r);
    return ts.take(rounds).map((t) {
      final (idx, pos) = _choices(items.length, t, 2);
      final m = items[t];
      return ChoiceQ(
        prompt: p.en
            ? [Say.en('${m['sound_en']}! ${m['sound_en']}! Who says this?')]
            : [Say.hi('${m['sound_hi']}! ${m['sound_hi']}! ये आवाज़ किसकी है?')],
        options: idx.map((i) => Vis.emoji(items[i]['emoji'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => p.thing(items[i]['en'] as String, items[i]['hi'] as String)).toList(),
        reveal: [...p.thing(m['en'] as String, m['hi'] as String), Say.en('${m['sound_en']}!')],
      );
    }).toList();
  }

  List<Question> _habits() {
    final items = Syllabus.evsCat('habits');
    return _targets(0, items.length, 5).take(5).map((t) {
      final (idx, pos) = _choices(items.length, t, 2);
      final name = p.thing(items[t]['en'] as String, items[t]['hi'] as String);
      return ChoiceQ(
        prompt: [
          ...(p.en ? [const Say.en('Good habit!')] : [const Say.hi('अच्छी आदत!')]),
          ...name,
          ...(p.en ? [const Say.en('Tap its picture.')] : [const Say.hi('इसकी तस्वीर पर टैप करो।')]),
        ],
        options: idx.map((i) => Vis.emoji(items[i]['emoji'] as String)).toList(),
        answer: pos,
        optionNames: idx.map((i) => p.thing(items[i]['en'] as String, items[i]['hi'] as String)).toList(),
      );
    }).toList();
  }

  List<Question> _pattern(int level) {
    const sets = [
      ['🍎', '🍌', '🍇'], ['🔴', '🔵', '🟡'], ['⭐', '🌙', '☀️'], ['🐶', '🐱', '🐰'], ['🚗', '🚌', '🚲']
    ];
    return List.generate(rounds, (_) {
      final s = sets[r.nextInt(sets.length)];
      final unit = level == 1 ? [s[0], s[1]] : (r.nextBool() ? [s[0], s[1], s[2]] : [s[0], s[0], s[1]]);
      final seq = List.generate(unit.length * 2 + 1, (i) => unit[i % unit.length]);
      final ans = seq.last;
      final opts = s.toList()..shuffle(r);
      return ChoiceQ(
        prompt: p.en ? [const Say.en('What comes next in the pattern?')] : [const Say.hi('पैटर्न में आगे क्या आएगा?')],
        stage: [...seq.take(seq.length - 1).map(Vis.emoji), const Vis.text('?')],
        options: opts.map(Vis.emoji).toList(),
        answer: opts.indexOf(ans),
        optionNames: List.generate(opts.length, (_) => const <Say>[]),
      );
    });
  }

  List<Question> _clock() {
    return List.generate(rounds, (_) {
      final h = 1 + r.nextInt(12);
      final opts = {h, (h % 12) + 1, ((h + 5) % 12) + 1}.toList()..shuffle(r);
      List<Say> name(int x) => p.en ? [Say.en("$x o'clock")] : [Say.hi('${Syllabus.hiNumber(x)} बजे')];
      return ChoiceQ(
        prompt: p.en ? [const Say.en('What time is it? Look at the small hand!')] : [const Say.hi('घड़ी में कितने बजे हैं? छोटी सुई देखो!')],
        stage: [Vis.clock(h)],
        options: opts.map((x) => Vis.text('$x:00')).toList(),
        answer: opts.indexOf(h),
        optionNames: opts.map(name).toList(),
        reveal: name(h),
      );
    });
  }

  List<Question> _coins() {
    final coins = (Syllabus.math['coins'] as List).cast<int>();
    return _targets(0, coins.length).map((t) {
      final (idx, pos) = _choices(coins.length, t, 2);
      List<Say> name(int v) => p.thing('$v rupees', '${Syllabus.hiNumber(v)} रुपये');
      return ChoiceQ(
        prompt: p.find(name(coins[t])),
        options: idx.map((i) => Vis.coin(coins[i])).toList(),
        answer: pos,
        optionNames: idx.map((i) => name(coins[i])).toList(),
      );
    }).toList();
  }

  List<Question> _traffic() {
    final t = Syllabus.evsCat('traffic');
    final order = [0, 1, 2, 0]..shuffle(r);
    return order.map((i) {
      final m = t[i];
      final ids = ['red', 'yellow', 'green']..shuffle(r);
      final meaning = {'red': ['stop', 'रुको'], 'yellow': ['get ready', 'तैयार रहो'], 'green': ['go', 'चलो']}[m['id']]!;
      return ChoiceQ(
        prompt: p.en ? [Say.en('Which light means ${meaning[0]}?')] : [Say.hi('किस बत्ती का मतलब है ${meaning[1]}?')],
        options: ids.map((s) => Vis.signal(s)).toList(),
        answer: ids.indexOf(m['id'] as String),
        optionNames: ids
            .map((s) => p.thing('$s light', {'red': 'लाल बत्ती', 'yellow': 'पीली बत्ती', 'green': 'हरी बत्ती'}[s]!))
            .toList(),
        reveal: p.en ? [Say.en(m['en'] as String)] : [Say.hi(m['hi'] as String)],
      );
    }).toList();
  }
}

extension _Chars on String {
  /// Splits a matra-free Hindi word (or any simple word) into letters.
  List<String> characters() => runes.map(String.fromCharCode).toList();
}
