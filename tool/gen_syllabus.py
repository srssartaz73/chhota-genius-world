# -*- coding: utf-8 -*-
"""Generates the complete Nursery-LKG-UKG syllabus JSON packs and the
150+ level curriculum used by Chhota Genius World.

Run:  python3 tool/gen_syllabus.py
"""
import json, os

ROOT = os.path.join(os.path.dirname(__file__), '..', 'lib', 'data', 'syllabus')
os.makedirs(ROOT, exist_ok=True)


def dump(name, obj):
    with open(os.path.join(ROOT, name), 'w', encoding='utf-8') as f:
        json.dump(obj, f, ensure_ascii=False, indent=1)


# ---------------------------------------------------------------- ENGLISH
letters = [
    ("A", "Apple", "🍎", "ah"), ("B", "Ball", "⚽", "buh"), ("C", "Cat", "🐱", "kuh"),
    ("D", "Dog", "🐶", "duh"), ("E", "Elephant", "🐘", "eh"), ("F", "Fish", "🐟", "fff"),
    ("G", "Goat", "🐐", "guh"), ("H", "Hat", "🎩", "huh"), ("I", "Ice cream", "🍦", "ih"),
    ("J", "Juice", "🧃", "juh"), ("K", "Kite", "🪁", "kuh"), ("L", "Lion", "🦁", "lll"),
    ("M", "Mango", "🥭", "mmm"), ("N", "Nose", "👃", "nnn"), ("O", "Orange", "🍊", "aw"),
    ("P", "Parrot", "🦜", "puh"), ("Q", "Queen", "👸", "kwuh"), ("R", "Rabbit", "🐰", "rrr"),
    ("S", "Sun", "☀️", "sss"), ("T", "Tiger", "🐯", "tuh"), ("U", "Umbrella", "☂️", "uh"),
    ("V", "Van", "🚐", "vvv"), ("W", "Watch", "⌚", "wuh"), ("X", "Xylophone", "🎹", "ks"),
    ("Y", "Yo-yo", "🪀", "yuh"), ("Z", "Zebra", "🦓", "zzz"),
]
dump('english_letters.json', [
    {"upper": u, "lower": u.lower(), "word": w, "emoji": e, "sound": s}
    for (u, w, e, s) in letters])

sight = ["is", "it", "in", "on", "at", "up", "me", "we", "go", "no", "so", "to",
         "am", "an", "he", "my", "by", "do", "be", "of"]
cvc = [("cat", "🐱"), ("bat", "🦇"), ("rat", "🐀"), ("hat", "🎩"), ("van", "🚐"),
       ("fan", "🪭"), ("man", "👨"), ("can", "🥫"), ("pen", "🖊️"), ("hen", "🐔"),
       ("ten", "🔟"), ("bed", "🛏️"), ("red", "🔴"), ("pig", "🐷"), ("lip", "👄"),
       ("pin", "📌"), ("bin", "🗑️"), ("dog", "🐶"), ("log", "🪵"), ("box", "📦"),
       ("fox", "🦊"), ("sun", "☀️"), ("bus", "🚌"), ("cup", "🥤"), ("bug", "🐛"),
       ("mug", "☕"), ("nut", "🥜"), ("web", "🕸️"), ("jam", "🍯"), ("map", "🗺️")]
four = [("fish", "🐟"), ("frog", "🐸"), ("duck", "🦆"), ("ship", "🚢"), ("star", "⭐"),
        ("tree", "🌳"), ("cake", "🎂"), ("kite", "🪁"), ("bell", "🔔"), ("drum", "🥁"),
        ("milk", "🥛"), ("ball", "⚽"), ("book", "📖"), ("lamp", "🪔"), ("hand", "✋"),
        ("moon", "🌙"), ("rose", "🌹"), ("bird", "🐦"), ("boat", "⛵"), ("shoe", "👟")]
sentences = [
    ("The cat is on the mat.", "🐱"), ("The sun is hot.", "☀️"), ("I see a red ball.", "🔴"),
    ("The dog can run.", "🐶"), ("A fish can swim.", "🐟"), ("The bird can fly.", "🐦"),
    ("I have a big cake.", "🎂"), ("The bus is yellow.", "🚌"), ("I like to eat mango.", "🥭"),
    ("The moon is in the sky.", "🌙"), ("I can see a star.", "⭐"), ("The frog can jump.", "🐸"),
    ("Mom gives me milk.", "🥛"), ("The tree is green.", "🌳"), ("I read a book.", "📖"),
    ("The duck is in the pond.", "🦆")]
dump('english_words.json', {
    "sight": sight,
    "cvc": [{"word": w, "emoji": e} for w, e in cvc],
    "four": [{"word": w, "emoji": e} for w, e in four],
    "sentences": [{"text": t, "emoji": e} for t, e in sentences]})

# ---------------------------------------------------------------- HINDI
swar = [("अ", "अनानास", "🍍"), ("आ", "आम", "🥭"), ("इ", "इंजन", "🚂"), ("ई", "ईख", "🎋"),
        ("उ", "उल्लू", "🦉"), ("ऊ", "ऊन", "🧶"), ("ऋ", "ऋषि", "🧘"), ("ए", "एड़ी", "🦶"),
        ("ऐ", "ऐनक", "👓"), ("ओ", "ओस", "💧"), ("औ", "औरत", "👩"), ("अं", "अंगूर", "🍇"),
        ("अः", "अः", "😮")]
vyanjan = [("क", "कबूतर", "🕊️"), ("ख", "खरगोश", "🐰"), ("ग", "गमला", "🪴"), ("घ", "घड़ी", "⏰"),
           ("ङ", "ङ", "🔔"), ("च", "चम्मच", "🥄"), ("छ", "छतरी", "☂️"), ("ज", "जहाज़", "🚢"),
           ("झ", "झंडा", "🚩"), ("ञ", "ञ", "🌟"), ("ट", "टमाटर", "🍅"), ("ठ", "ठेला", "🛒"),
           ("ड", "डमरू", "🥁"), ("ढ", "ढोल", "🪘"), ("ण", "बाण", "🏹"), ("त", "तरबूज़", "🍉"),
           ("थ", "थाली", "🍽️"), ("द", "दरवाज़ा", "🚪"), ("ध", "धनुष", "🏹"), ("न", "नल", "🚰"),
           ("प", "पतंग", "🪁"), ("फ", "फूल", "🌸"), ("ब", "बतख़", "🦆"), ("भ", "भालू", "🐻"),
           ("म", "मछली", "🐟"), ("य", "यान", "🚀"), ("र", "रस्सी", "🪢"), ("ल", "लट्टू", "🪀"),
           ("व", "वन", "🌳"), ("श", "शेर", "🦁"), ("ष", "षट्कोण", "⬡"), ("स", "सेब", "🍎"),
           ("ह", "हाथी", "🐘"), ("क्ष", "क्षत्रिय", "⚔️"), ("त्र", "त्रिशूल", "🔱"), ("ज्ञ", "ज्ञानी", "🧙")]
dump('hindi_swar.json', [{"char": c, "word": w, "emoji": e} for c, w, e in swar])
dump('hindi_vyanjan.json', [{"char": c, "word": w, "emoji": e} for c, w, e in vyanjan])

matras = [
    {"matra": "ा", "name": "आ", "sample": "का", "base": "क",
     "words": [["आम", "🥭"], ["नाक", "👃"], ["कान", "👂"], ["गाय", "🐄"]]},
    {"matra": "ि", "name": "इ", "sample": "कि", "base": "क",
     "words": [["किताब", "📖"], ["दिल", "❤️"], ["बिल्ली", "🐈"], ["चिड़िया", "🐦"]]},
    {"matra": "ी", "name": "ई", "sample": "की", "base": "क",
     "words": [["मछली", "🐟"], ["तितली", "🦋"], ["घड़ी", "⏰"], ["चाबी", "🔑"]]},
    {"matra": "ु", "name": "उ", "sample": "कु", "base": "क",
     "words": [["कुत्ता", "🐕"], ["गुड़िया", "🪆"], ["मुर्गा", "🐓"], ["मुकुट", "👑"]]},
    {"matra": "ू", "name": "ऊ", "sample": "कू", "base": "क",
     "words": [["फूल", "🌸"], ["सूरज", "☀️"], ["भालू", "🐻"], ["आलू", "🥔"]]},
    {"matra": "े", "name": "ए", "sample": "के", "base": "क",
     "words": [["केला", "🍌"], ["सेब", "🍎"], ["पेड़", "🌳"], ["रेल", "🚆"]]},
    {"matra": "ै", "name": "ऐ", "sample": "कै", "base": "क",
     "words": [["बैल", "🐂"], ["पैसा", "🪙"], ["थैला", "👜"], ["पैर", "🦶"]]},
    {"matra": "ो", "name": "ओ", "sample": "को", "base": "क",
     "words": [["मोर", "🦚"], ["तोता", "🦜"], ["गोल", "⚪"], ["मोमबत्ती", "🕯️"]]},
    {"matra": "ौ", "name": "औ", "sample": "कौ", "base": "क",
     "words": [["नौका", "⛵"], ["फौजी", "💂"], ["चौकी", "🪑"], ["कौआ", "🐦"]]},
]
bina = [["कमल", "🪷"], ["घर", "🏠"], ["नल", "🚰"], ["बस", "🚌"], ["फल", "🍎"],
        ["मटर", "🫛"], ["कलम", "🖊️"], ["बतख", "🦆"], ["जग", "🫖"], ["महल", "🏰"],
        ["रथ", "🛕"], ["हल", "🌾"]]
dump('hindi_words.json', {"matras": matras, "bina_matra": bina})

# ---------------------------------------------------------------- MATH
en_names = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
            "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen",
            "eighteen", "nineteen", "twenty"]
hi_names = ("शून्य एक दो तीन चार पाँच छह सात आठ नौ दस ग्यारह बारह तेरह चौदह पंद्रह सोलह सत्रह "
            "अठारह उन्नीस बीस इक्कीस बाईस तेईस चौबीस पच्चीस छब्बीस सत्ताईस अट्ठाईस उनतीस तीस "
            "इकतीस बत्तीस तैंतीस चौंतीस पैंतीस छत्तीस सैंतीस अड़तीस उनतालीस चालीस इकतालीस "
            "बयालीस तैंतालीस चवालीस पैंतालीस छियालीस सैंतालीस अड़तालीस उनचास पचास इक्यावन बावन "
            "तिरपन चौवन पचपन छप्पन सत्तावन अट्ठावन उनसठ साठ इकसठ बासठ तिरसठ चौंसठ पैंसठ "
            "छियासठ सड़सठ अड़सठ उनहत्तर सत्तर इकहत्तर बहत्तर तिहत्तर चौहत्तर पचहत्तर छिहत्तर "
            "सतहत्तर अठहत्तर उन्यासी अस्सी इक्यासी बयासी तिरासी चौरासी पचासी छियासी सत्तासी "
            "अट्ठासी नवासी नब्बे इक्यानबे बानबे तिरानबे चौरानबे पचानबे छियानबे सत्तानबे "
            "अट्ठानबे निन्यानबे सौ").split()
assert len(hi_names) == 101, len(hi_names)
dump('math.json', {
    "en_names": en_names, "hi_names": hi_names,
    "count_objects": ["🍎", "🍌", "🍊", "🍇", "🍓", "⚽", "🧸", "🚗", "🎈", "⭐", "🐟", "🌸", "🍪", "🦆"],
    "shapes": [
        {"id": "circle", "en": "circle", "hi": "गोला"}, {"id": "square", "en": "square", "hi": "वर्ग"},
        {"id": "triangle", "en": "triangle", "hi": "त्रिभुज"}, {"id": "rectangle", "en": "rectangle", "hi": "आयत"},
        {"id": "star", "en": "star", "hi": "तारा"}, {"id": "oval", "en": "oval", "hi": "अंडाकार"},
        {"id": "heart", "en": "heart", "hi": "दिल"}, {"id": "diamond", "en": "diamond", "hi": "हीरा"}],
    "coins": [1, 2, 5, 10, 20],
    "clock_hours": list(range(1, 13))})

# ---------------------------------------------------------------- EVS
def it(en, hi, emoji, sen=None, shi=None):
    d = {"en": en, "hi": hi, "emoji": emoji}
    if sen:
        d["sound_en"] = sen
        d["sound_hi"] = shi or sen
    return d

evs = {
    "colors": [
        {"en": "red", "hi": "लाल", "hex": "#E53935"}, {"en": "blue", "hi": "नीला", "hex": "#1E88E5"},
        {"en": "yellow", "hi": "पीला", "hex": "#FDD835"}, {"en": "green", "hi": "हरा", "hex": "#43A047"},
        {"en": "orange", "hi": "नारंगी", "hex": "#FB8C00"}, {"en": "pink", "hi": "गुलाबी", "hex": "#EC407A"},
        {"en": "purple", "hi": "बैंगनी", "hex": "#8E24AA"}, {"en": "black", "hi": "काला", "hex": "#212121"},
        {"en": "white", "hi": "सफ़ेद", "hex": "#FAFAFA"}, {"en": "brown", "hi": "भूरा", "hex": "#6D4C41"}],
    "fruits": [it("apple", "सेब", "🍎"), it("banana", "केला", "🍌"), it("mango", "आम", "🥭"),
               it("grapes", "अंगूर", "🍇"), it("orange", "संतरा", "🍊"), it("watermelon", "तरबूज़", "🍉"),
               it("pineapple", "अनानास", "🍍"), it("strawberry", "स्ट्रॉबेरी", "🍓"),
               it("cherry", "चेरी", "🍒"), it("pear", "नाशपाती", "🍐")],
    "vegetables": [it("potato", "आलू", "🥔"), it("tomato", "टमाटर", "🍅"), it("carrot", "गाजर", "🥕"),
                   it("onion", "प्याज़", "🧅"), it("brinjal", "बैंगन", "🍆"), it("corn", "भुट्टा", "🌽"),
                   it("chilli", "मिर्च", "🌶️"), it("cucumber", "खीरा", "🥒"), it("peas", "मटर", "🫛"),
                   it("garlic", "लहसुन", "🧄")],
    "domestic_animals": [it("cow", "गाय", "🐄", "moo moo", "बाँ बाँ"), it("dog", "कुत्ता", "🐕", "bow wow", "भौं भौं"),
                         it("cat", "बिल्ली", "🐈", "meow meow", "म्याऊँ म्याऊँ"), it("goat", "बकरी", "🐐", "maa maa", "में में"),
                         it("horse", "घोड़ा", "🐎", "neigh", "हिनहिन"), it("sheep", "भेड़", "🐑", "baa baa", "बें बें"),
                         it("donkey", "गधा", "🫏", "hee haw", "ढेंचू ढेंचू"), it("pig", "सूअर", "🐖", "oink oink", "ओइंक")],
    "wild_animals": [it("lion", "शेर", "🦁", "roar", "दहाड़"), it("tiger", "बाघ", "🐅", "roar", "गुर्र"),
                     it("elephant", "हाथी", "🐘", "trumpet", "चिंघाड़"), it("monkey", "बंदर", "🐒", "ooh ooh aah aah", "हू हू"),
                     it("bear", "भालू", "🐻", "grr", "गुर्र"), it("deer", "हिरण", "🦌"), it("giraffe", "जिराफ़", "🦒"),
                     it("zebra", "ज़ेबरा", "🦓"), it("fox", "लोमड़ी", "🦊"), it("rhino", "गैंडा", "🦏")],
    "water_animals": [it("fish", "मछली", "🐟"), it("whale", "व्हेल", "🐳"), it("dolphin", "डॉल्फ़िन", "🐬"),
                      it("octopus", "ऑक्टोपस", "🐙"), it("crab", "केकड़ा", "🦀"), it("turtle", "कछुआ", "🐢"),
                      it("frog", "मेंढक", "🐸", "croak croak", "टर्र टर्र"), it("shark", "शार्क", "🦈")],
    "birds": [it("parrot", "तोता", "🦜", "mithu mithu", "मिट्ठू मिट्ठू"), it("peacock", "मोर", "🦚", "may-awe", "पीहू पीहू"),
              it("hen", "मुर्गी", "🐔", "cluck cluck", "कुट कुट"), it("duck", "बतख", "🦆", "quack quack", "क्वैक क्वैक"),
              it("owl", "उल्लू", "🦉", "hoot hoot", "हू हू"), it("eagle", "बाज़", "🦅"),
              it("rooster", "मुर्गा", "🐓", "cock-a-doodle-doo", "कुकड़ूँ कूँ"), it("dove", "कबूतर", "🕊️", "coo coo", "गुटर गूँ")],
    "body_parts": [it("eye", "आँख", "👁️"), it("ear", "कान", "👂"), it("nose", "नाक", "👃"), it("mouth", "मुँह", "👄"),
                   it("hand", "हाथ", "✋"), it("foot", "पैर", "🦶"), it("tooth", "दाँत", "🦷"), it("leg", "टाँग", "🦵"),
                   it("tongue", "जीभ", "👅"), it("brain", "दिमाग", "🧠")],
    "family": [it("father", "पापा", "👨"), it("mother", "मम्मी", "👩"), it("baby", "बच्चा", "👶"),
               it("grandfather", "दादाजी", "👴"), it("grandmother", "दादीजी", "👵"), it("brother", "भाई", "👦"),
               it("sister", "बहन", "👧"), it("family", "परिवार", "👨‍👩‍👧‍👦")],
    "vehicles": [it("car", "कार", "🚗", "pom pom", "पों पों"), it("bus", "बस", "🚌"), it("train", "रेलगाड़ी", "🚆", "chhuk chhuk", "छुक छुक"),
                 it("aeroplane", "हवाई जहाज़", "✈️"), it("ship", "पानी का जहाज़", "🚢"), it("bicycle", "साइकिल", "🚲", "tring tring", "ट्रिंग ट्रिंग"),
                 it("auto rickshaw", "ऑटो रिक्शा", "🛺"), it("tractor", "ट्रैक्टर", "🚜"), it("ambulance", "एम्बुलेंस", "🚑"),
                 it("fire engine", "दमकल", "🚒")],
    "seasons": [it("summer", "गर्मी", "☀️"), it("rainy season", "बरसात", "🌧️"), it("winter", "सर्दी", "❄️"),
                it("spring", "बसंत", "🌸")],
    "helpers": [it("doctor", "डॉक्टर", "🧑‍⚕️"), it("police", "पुलिस", "👮"), it("farmer", "किसान", "🧑‍🌾"),
                it("teacher", "शिक्षक", "🧑‍🏫"), it("cook", "रसोइया", "🧑‍🍳"), it("firefighter", "फायरमैन", "🧑‍🚒"),
                it("postman", "डाकिया", "📮"), it("pilot", "पायलट", "🧑‍✈️"), it("mechanic", "मिस्त्री", "🧑‍🔧")],
    "habits": [it("brush your teeth", "दाँत साफ़ करो", "🪥"), it("wash your hands", "हाथ धोओ", "🧼"),
               it("use the dustbin", "कूड़ा डस्टबिन में डालो", "🗑️"), it("take a bath", "रोज़ नहाओ", "🛁"),
               it("drink water", "पानी पियो", "💧"), it("sleep on time", "समय पर सो जाओ", "😴"),
               it("eat fruits", "फल खाओ", "🍎"), it("say thank you", "धन्यवाद बोलो", "🙏")],
    "traffic": [{"id": "red", "en": "Red light means stop", "hi": "लाल बत्ती मतलब रुको"},
                {"id": "yellow", "en": "Yellow light means get ready", "hi": "पीली बत्ती मतलब तैयार रहो"},
                {"id": "green", "en": "Green light means go", "hi": "हरी बत्ती मतलब चलो"}],
}
dump('evs.json', evs)

# ---------------------------------------------------------------- RHYMES
rhymes = [
    {"id": "twinkle", "lang": "en", "title": "Twinkle Twinkle", "lines": [
        ["Twinkle, twinkle, little star,", "⭐"], ["How I wonder what you are!", "🤔"],
        ["Up above the world so high,", "🌍"], ["Like a diamond in the sky.", "💎"]]},
    {"id": "machhli", "lang": "hi", "title": "मछली जल की रानी", "lines": [
        ["मछली जल की रानी है,", "🐟"], ["जीवन उसका पानी है।", "💧"],
        ["हाथ लगाओ डर जाएगी,", "✋"], ["बाहर निकालो मर जाएगी।", "😢"]]},
    {"id": "johny", "lang": "en", "title": "Johny Johny", "lines": [
        ["Johny Johny, yes papa?", "👦"], ["Eating sugar? No papa!", "🍬"],
        ["Telling lies? No papa!", "🙅"], ["Open your mouth, ha ha ha!", "😄"]]},
    {"id": "chanda", "lang": "hi", "title": "चंदा मामा", "lines": [
        ["चंदा मामा दूर के,", "🌙"], ["पुए पकाएँ बूर के।", "🥞"],
        ["आप खाएँ थाली में,", "🍽️"], ["मुन्ने को दें प्याली में।", "🥣"]]},
    {"id": "baa", "lang": "en", "title": "Baa Baa Black Sheep", "lines": [
        ["Baa, baa, black sheep, have you any wool?", "🐑"], ["Yes sir, yes sir, three bags full!", "👜"],
        ["One for the master, one for the dame,", "👨"], ["And one for the little boy who lives down the lane.", "👦"]]},
    {"id": "aloo", "lang": "hi", "title": "आलू कचालू", "lines": [
        ["आलू कचालू बेटा कहाँ गए थे?", "🥔"], ["बैंगन की टोकरी में सो रहे थे।", "🍆"],
        ["बैंगन ने लात मारी, रो रहे थे,", "😭"], ["मम्मी ने प्यार किया, हँस रहे थे।", "😄"]]},
    {"id": "humpty", "lang": "en", "title": "Humpty Dumpty", "lines": [
        ["Humpty Dumpty sat on a wall,", "🥚"], ["Humpty Dumpty had a great fall.", "💥"],
        ["All the king's horses and all the king's men", "🐎"], ["Couldn't put Humpty together again.", "🤷"]]},
    {"id": "hathi", "lang": "hi", "title": "हाथी राजा", "lines": [
        ["हाथी राजा कहाँ चले?", "🐘"], ["सूँड हिलाकर कहाँ चले?", "👋"],
        ["मेरे घर भी आओ ना,", "🏠"], ["हलवा पूरी खाओ ना।", "🍮"]]},
    {"id": "rain", "lang": "en", "title": "Rain Rain Go Away", "lines": [
        ["Rain, rain, go away,", "🌧️"], ["Come again another day.", "📅"],
        ["Little children want to play,", "🧒"], ["Rain, rain, go away!", "☀️"]]},
    {"id": "chidiya", "lang": "hi", "title": "चूँ चूँ करती आई चिड़िया", "lines": [
        ["चूँ चूँ करती आई चिड़िया,", "🐦"], ["दाल का दाना लाई चिड़िया।", "🌾"],
        ["मोर भी आया, कौआ भी आया,", "🦚"], ["सबने मिलकर गाना गाया।", "🎶"]]},
    {"id": "jack", "lang": "en", "title": "Jack and Jill", "lines": [
        ["Jack and Jill went up the hill", "⛰️"], ["To fetch a pail of water.", "🪣"],
        ["Jack fell down and broke his crown,", "👑"], ["And Jill came tumbling after.", "👧"]]},
    {"id": "chiku", "lang": "hi", "title": "छोटा चीकू", "lines": [
        ["छोटा चीकू हाथी आया,", "🐘"], ["ढेर सारे खेल लाया।", "🎈"],
        ["ए बी सी और क ख ग,", "🔤"], ["सीखो खेलो सब संग संग।", "🤗"]]},
]
dump('rhymes.json', rhymes)

# ---------------------------------------------------------------- CURRICULUM
def groups(n, size):
    return [(i, min(i + size, n)) for i in range(0, n, size)]


def L(topic, mech, gen, **args):
    return {"topic": topic, "mechanic": mech, "gen": gen, "args": args}


nursery = {
    "E": [L("English Letters", "pop", "letter_pop", case="upper", **{"from": a, "to": b}) for a, b in groups(26, 3)]
       + [L("English Phonics", "listen", "letter_phonics", **{"from": a, "to": b}) for a, b in groups(26, 4)]
       + [L("English Tracing", "trace", "trace_letters", case="upper", **{"from": a, "to": b}) for a, b in groups(26, 4)],
    "H": [L("Hindi Swar", "pop", "swar_pop", **{"from": a, "to": b}) for a, b in groups(13, 4)]
       + [L("Hindi Swar", "listen", "swar_words", **{"from": a, "to": b}) for a, b in groups(13, 4)]
       + [L("Hindi Tracing", "trace", "trace_swar", **{"from": a, "to": b}) for a, b in groups(13, 4)],
    "M": [L("Numbers 1-10", "pop", "number_pop", **{"from": 1, "to": 5}),
          L("Counting", "drag", "count_basket", **{"from": 1, "to": 5}),
          L("Numbers 1-10", "pop", "number_pop", **{"from": 1, "to": 10}),
          L("Counting", "drag", "count_basket", **{"from": 3, "to": 8}),
          L("Number Tracing", "trace", "trace_numbers", **{"from": 1, "to": 4}),
          L("Shapes", "listen", "shapes", count=4),
          L("Counting", "drag", "count_basket", **{"from": 5, "to": 10}),
          L("Number Tracing", "trace", "trace_numbers", **{"from": 5, "to": 7}),
          L("Big & Small", "listen", "big_small"),
          L("Number Tracing", "trace", "trace_numbers", **{"from": 8, "to": 10}),
          L("Tall & Short", "listen", "tall_short"),
          L("Shapes", "listen", "shapes", count=8)],
    "V": [L("Colors", "pop", "color_pop", **{"from": 0, "to": 5}),
          L("Fruits", "listen", "evs_listen", cat="fruits"),
          L("Domestic Animals", "listen", "evs_listen", cat="domestic_animals"),
          L("Colors", "pop", "color_pop", **{"from": 0, "to": 10}),
          L("Animal Sounds", "listen", "animal_sounds", cat="domestic_animals"),
          L("Body Parts", "listen", "evs_listen", cat="body_parts"),
          L("Vegetables", "pop", "evs_pop", cat="vegetables"),
          L("Birds", "listen", "evs_listen", cat="birds"),
          L("Good Habits", "listen", "habits")],
}
lkg = {
    "E": [L("Small Letters", "pop", "letter_pop", case="lower", **{"from": a, "to": b}) for a, b in groups(26, 3)]
       + [L("Capital-Small Match", "drag", "case_match", **{"from": a, "to": b}) for a, b in groups(26, 6)]
       + [L("Small Tracing", "trace", "trace_letters", case="lower", **{"from": a, "to": b}) for a, b in groups(26, 4)]
       + [L("Sight Words", "listen", "sight_words", **{"from": a, "to": b}) for a, b in groups(20, 7)]
       + [L("CVC Words", "drag", "word_build", list="cvc", **{"from": a, "to": b}) for a, b in groups(15, 5)],
    "H": [L("Hindi Vyanjan", "pop", "vyanjan_pop", **{"from": a, "to": b}) for a, b in groups(36, 4)]
       + [L("Hindi Vyanjan", "listen", "vyanjan_words", **{"from": a, "to": b}) for a, b in groups(36, 4)]
       + [L("Hindi Tracing", "trace", "trace_vyanjan", **{"from": a, "to": b}) for a, b in groups(36, 4)],
    "M": [L("Numbers 11-50", "pop", "number_pop", **{"from": 11, "to": 20}),
          L("Counting", "drag", "count_basket", **{"from": 10, "to": 15}),
          L("Number Names", "listen", "number_names", **{"from": 1, "to": 10}),
          L("Missing Numbers", "drag", "missing", **{"from": 1, "to": 20}),
          L("Numbers 11-50", "pop", "number_pop", **{"from": 21, "to": 35}),
          L("Before", "drag", "before", **{"from": 2, "to": 20}),
          L("Counting", "drag", "count_basket", **{"from": 12, "to": 20}),
          L("After", "drag", "after", **{"from": 1, "to": 20}),
          L("Number Names", "listen", "number_names", **{"from": 11, "to": 20}),
          L("Numbers 11-50", "pop", "number_pop", **{"from": 36, "to": 50}),
          L("Between", "drag", "between", **{"from": 2, "to": 30}),
          L("Greater & Smaller", "listen", "greater_smaller", max=10),
          L("Missing Numbers", "drag", "missing", **{"from": 20, "to": 50}),
          L("Patterns", "listen", "pattern", level=1),
          L("Addition", "drag", "addition", max=5),
          L("Number Tracing", "trace", "trace_numbers", **{"from": 11, "to": 20}),
          L("Greater & Smaller", "listen", "greater_smaller", max=20),
          L("Addition", "drag", "addition", max=6),
          L("Patterns", "listen", "pattern", level=2),
          L("Before", "drag", "before", **{"from": 20, "to": 50}),
          L("After", "drag", "after", **{"from": 20, "to": 50})],
    "V": [L("Wild Animals", "listen", "evs_listen", cat="wild_animals"),
          L("Water Animals", "pop", "evs_pop", cat="water_animals"),
          L("Vehicles", "listen", "evs_listen", cat="vehicles"),
          L("Family", "listen", "evs_listen", cat="family"),
          L("Animal Sounds", "listen", "animal_sounds", cat="wild_animals"),
          L("Seasons", "listen", "evs_listen", cat="seasons"),
          L("Traffic Signals", "listen", "traffic"),
          L("Fruits", "pop", "evs_pop", cat="fruits")],
}
ukg = {
    "E": [L("CVC Words", "drag", "word_build", list="cvc", **{"from": a, "to": b}) for a, b in groups(30, 5)][3:]
       + [L("Four-Letter Words", "drag", "word_build", list="four", **{"from": a, "to": b}) for a, b in groups(20, 5)]
       + [L("Sight Words", "listen", "sight_words", **{"from": 0, "to": 20})]
       + [L("Picture Sentences", "listen", "sentences", **{"from": a, "to": b}) for a, b in groups(16, 4)],
    "H": [L("Matra " + m, "drag", "matra_join", index=i) for i, m in enumerate("ा ि ी ु ू े ै ो ौ".split())]
       + [L("Matra Words", "listen", "matra_words", **{"from": a, "to": b}) for a, b in groups(9, 3)]
       + [L("Bina Matra Words", "drag", "hindi_word_build", **{"from": a, "to": b}) for a, b in groups(12, 4)]
       + [L("Hindi Tracing", "trace", "trace_vyanjan", **{"from": 33, "to": 36})],
    "M": [L("Counting to 100", "listen", "tens_count", **{"from": 21, "to": 40}),
          L("Numbers 51-100", "pop", "number_pop", **{"from": 51, "to": 70}),
          L("Missing Numbers", "drag", "missing", **{"from": 50, "to": 100}),
          L("Skip Counting by 2", "drag", "skip", step=2),
          L("Addition", "drag", "addition", max=10),
          L("Subtraction", "drag", "subtraction", max=5),
          L("Clock", "listen", "clock"),
          L("Indian Coins", "listen", "coins"),
          L("Counting to 100", "listen", "tens_count", **{"from": 41, "to": 70}),
          L("Numbers 51-100", "pop", "number_pop", **{"from": 71, "to": 100}),
          L("Skip Counting by 5", "drag", "skip", step=5),
          L("Subtraction", "drag", "subtraction", max=8),
          L("Equal", "listen", "greater_smaller", max=50, equal=True),
          L("Between", "drag", "between", **{"from": 30, "to": 99}),
          L("Skip Counting by 10", "drag", "skip", step=10),
          L("Clock", "listen", "clock"),
          L("Addition", "drag", "addition", max=10),
          L("Counting to 100", "listen", "tens_count", **{"from": 71, "to": 100}),
          L("Indian Coins", "listen", "coins"),
          L("Subtraction", "drag", "subtraction", max=10),
          L("Number Tracing", "trace", "trace_numbers", **{"from": 21, "to": 30})],
    "V": [L("Community Helpers", "listen", "evs_listen", cat="helpers"),
          L("Good Habits", "listen", "habits"),
          L("Birds", "pop", "evs_pop", cat="birds"),
          L("Body Parts", "pop", "evs_pop", cat="body_parts"),
          L("Community Helpers", "pop", "evs_pop", cat="helpers"),
          L("Seasons", "listen", "evs_listen", cat="seasons"),
          L("Traffic Signals", "listen", "traffic"),
          L("Vehicles", "pop", "evs_pop", cat="vehicles"),
          L("Animal Sounds", "listen", "animal_sounds", cat="birds")],
}


def interleave(queues):
    out, keys = [], ["E", "M", "H", "V"]
    q = {k: list(v) for k, v in queues.items()}
    while any(q.values()):
        for k in keys:
            if q[k]:
                out.append(q[k].pop(0))
    return out


levels, rhyme_i = [], 0
for stage, queues in (("nursery", nursery), ("lkg", lkg), ("ukg", ukg)):
    for lv in interleave(queues):
        if (len(levels) + 1) % 5 == 0:
            levels.append(dict(L("Rhymes", "rhyme", "rhyme", index=rhyme_i % len(rhymes)), stage=stage))
            rhyme_i += 1
        lv = dict(lv, stage=stage)
        levels.append(lv)
for i, lv in enumerate(levels):
    lv["id"] = i + 1
dump('curriculum.json', levels)
counts = {}
for lv in levels:
    counts[lv["stage"]] = counts.get(lv["stage"], 0) + 1
print("levels:", len(levels), counts)
