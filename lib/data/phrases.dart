import 'dart:math';

import '../models/question.dart';

/// Everything Chiku says, in the three parent-selectable voice modes.
/// Hindi lines are written in Devanagari so the hi-IN voice reads them
/// naturally; English letters/words keep the en-IN voice.
class Phrases {
  final LangMode mode;
  Phrases(this.mode);
  static final _r = Random();

  bool get en => mode == LangMode.english;
  bool get hiOnly => mode == LangMode.hindi;

  T _pick<T>(List<T> l) => l[_r.nextInt(l.length)];

  /// Name of a thing that has both an English and a Hindi word.
  List<Say> thing(String enWord, String hiWord) {
    switch (mode) {
      case LangMode.english:
        return [Say.en(enWord)];
      case LangMode.hindi:
        return [Say.hi(hiWord)];
      case LangMode.bilingual:
        return enWord.toLowerCase() == hiWord.toLowerCase()
            ? [Say.en(enWord)]
            : [Say.en(enWord), Say.hi(hiWord)];
    }
  }

  List<Say> number(int n, String hiName) =>
      en ? [Say.en('$n')] : (hiOnly ? [Say.hi(hiName)] : [Say.en('$n')]);

  List<Say> find(List<Say> item) => en
      ? [const Say.en('Find'), ...item]
      : [...item, const Say.hi('ढूंढो!')];

  List<Say> popThe(List<Say> item) => en
      ? [const Say.en('Pop the bubble with'), ...item]
      : [...item, const Say.hi('वाला गुब्बारा फोड़ो!')];

  List<Say> feed(List<Say> item) => en
      ? [const Say.en('Feed me'), ...item, const Say.en('please!')]
      : [const Say.hi('मुझे'), ...item, const Say.hi('खिलाओ ना!')];

  List<Say> whereIs(List<Say> item) => en
      ? [const Say.en('Where is'), ...item, const Say.en('?')]
      : [...item, const Say.hi('कहाँ है?')];

  List<Say> wrongHint(List<Say> tapped, List<Say> target) => en
      ? [const Say.en('This is'), ...tapped, const Say.en('. Let us find'), ...target, const Say.en('!')]
      : [const Say.hi('ये'), ...tapped, const Say.hi('है, चलो'), ...target, const Say.hi('ढूंढते हैं!')];

  List<Say> tryAgainSoft() => en
      ? [Say.en(_pick(['Almost! Try once more.', 'Good try! Look again.', 'Oops, so close!']))]
      : [Say.hi(_pick(['अरे वाह, कोशिश अच्छी थी! फिर से देखो।', 'लगभग सही! एक बार और।', 'कोई बात नहीं, फिर से करो!']))];

  List<Say> praise() => en
      ? [Say.en(_pick(['Wow! Super!', 'Very good!', 'Yay! You did it!', 'Clever you!', 'Fantastic!']))]
      : [Say.hi(_pick(['शाबाश!', 'वाह! बहुत बढ़िया!', 'अरे वाह, कमाल कर दिया!', 'बहुत अच्छे!', 'तुम तो छोटे जीनियस हो!']))];

  List<Say> levelStart(String topic) => en
      ? [Say.en(_pick(["Hi friend! I am Chiku. Let's play!", "Chiku is ready! Let's go!", 'Yay, a new game!']))]
      : [Say.hi(_pick(['नमस्ते दोस्त! मैं चीकू हूँ। चलो खेलें!', 'चलो, नया खेल खेलते हैं!', 'चीकू तैयार है! चलो!']))];

  List<Say> levelDone() => en
      ? [const Say.en('Hooray! You won a shining star! Shabaash!')]
      : [const Say.hi('हुर्रे! तुमने चमकता तारा जीता! शाबाश!')];

  List<Say> tapGlowingStone() => en
      ? [const Say.en('Tap the shining stone!')]
      : [const Say.hi('चमकते पत्थर पर टैप करो!')];

  List<Say> mapWelcome() => en
      ? [const Say.en('Hello! I am Chiku the elephant. Tap the shining stone to play!')]
      : [const Say.hi('नमस्ते! मैं चीकू हाथी हूँ। चमकते पत्थर पर टैप करो और खेलो!')];

  List<Say> sleepy() => [const Say.hi('ऊँऊँ... अब मैं थक गया, कल सुबह मिलते हैं! शुभ रात्रि!')];

  List<Say> traceThis(List<Say> item) => en
      ? [const Say.en('Draw'), ...item, const Say.en('with your magic finger!')]
      : [const Say.hi('जादुई उंगली से'), ...item, const Say.hi('बनाओ!')];

  List<Say> traceMore() => en
      ? [const Say.en('Follow the light line, a little more!')]
      : [const Say.hi('हल्की लाइन के ऊपर चलो, थोड़ा और!')];

  List<Say> countInto(int n, List<Say> nName, String thingHint) => en
      ? [const Say.en('Put'), ...nName, Say.en('$thingHint in the basket!')]
      : [...nName, const Say.hi('चीज़ें टोकरी में डालो!')];

  List<Say> buildWord(Say word) => en
      ? [const Say.en('Make the word'), word]
      : [word, const Say.hi('शब्द बनाओ!')];

  List<Say> dragAnswer() => en
      ? [const Say.en('Drag the right one into the box!')]
      : [const Say.hi('सही वाला डिब्बे में खींचो!')];

  List<Say> rhymeIntro(String title) => en
      ? [Say.en("Rhyme time! Let's sing $title. Tap each picture!")]
      : [const Say.hi('कविता का समय! हर तस्वीर पर टैप करो और गाओ!')];

  List<Say> locked() => en
      ? [const Say.en('First the shining stone, my friend!')]
      : [const Say.hi('पहले चमकता पत्थर, दोस्त!')];
}
