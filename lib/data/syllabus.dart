import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/question.dart';

/// Loads every modular JSON syllabus pack bundled under lib/data/syllabus/.
/// Add or edit content in those JSON files (or regenerate them with
/// tool/gen_syllabus.py) — no Dart changes needed.
class Syllabus {
  Syllabus._();

  static late List<Map<String, dynamic>> englishLetters;
  static late Map<String, dynamic> englishWords;
  static late List<Map<String, dynamic>> swar;
  static late List<Map<String, dynamic>> vyanjan;
  static late Map<String, dynamic> hindiWords;
  static late Map<String, dynamic> math;
  static late Map<String, dynamic> evs;
  static late List<Map<String, dynamic>> rhymes;
  static late List<Level> levels;

  static const _base = 'lib/data/syllabus/';

  static Future<dynamic> _load(String f) async =>
      jsonDecode(await rootBundle.loadString('$_base$f'));

  static List<Map<String, dynamic>> _list(dynamic v) =>
      (v as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  static Future<void> load() async {
    englishLetters = _list(await _load('english_letters.json'));
    englishWords = Map<String, dynamic>.from(await _load('english_words.json') as Map);
    swar = _list(await _load('hindi_swar.json'));
    vyanjan = _list(await _load('hindi_vyanjan.json'));
    hindiWords = Map<String, dynamic>.from(await _load('hindi_words.json') as Map);
    math = Map<String, dynamic>.from(await _load('math.json') as Map);
    evs = Map<String, dynamic>.from(await _load('evs.json') as Map);
    rhymes = _list(await _load('rhymes.json'));
    levels = _list(await _load('curriculum.json')).map(Level.fromJson).toList();
  }

  static List<Map<String, dynamic>> evsCat(String cat) => _list(evs[cat]);

  static int firstLevelOf(String stage) =>
      levels.firstWhere((l) => l.stage == stage, orElse: () => levels.first).id;

  static String hiNumber(int n) => (math['hi_names'] as List)[n] as String;
  static String enNumber(int n) => n <= 20 ? (math['en_names'] as List)[n] as String : '$n';
}
