import 'package:chhota_genius/data/phrases.dart';
import 'package:chhota_genius/data/question_factory.dart';
import 'package:chhota_genius/data/syllabus.dart';
import 'package:chhota_genius/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every one of the curriculum levels builds playable rounds in every language mode', () async {
    await Syllabus.load();
    expect(Syllabus.levels.length, greaterThanOrEqualTo(100));
    expect(Syllabus.englishLetters.length, 26);
    expect(Syllabus.swar.length, 13);
    expect(Syllabus.vyanjan.length, 36);
    for (final mode in LangMode.values) {
      for (var seed = 0; seed < 5; seed++) {
        final f = QuestionFactory(Phrases(mode), seed: seed);
        for (final lv in Syllabus.levels) {
          final qs = f.build(lv);
          expect(qs, isNotEmpty, reason: 'level ${lv.id} ${lv.gen}');
          for (final q in qs) {
            expect(q.prompt, isNotEmpty, reason: 'prompt level ${lv.id}');
            if (q is ChoiceQ) {
              expect(q.answer, inInclusiveRange(0, q.options.length - 1), reason: 'answer level ${lv.id}');
              expect(q.optionNames.length, q.options.length, reason: 'names level ${lv.id}');
              expect(q.options.length, greaterThanOrEqualTo(2), reason: 'options level ${lv.id}');
            }
            if (q is WordQ) {
              for (final p in q.pieces) {
                expect(q.tiles.contains(p), isTrue, reason: 'tiles level ${lv.id}');
              }
            }
          }
        }
      }
    }
  });
}
