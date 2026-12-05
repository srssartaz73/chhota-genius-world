import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/question.dart';

/// All child progress + parent settings, stored on-device with Hive.
/// Nothing ever leaves the phone.
class ProgressService {
  ProgressService._();
  static final ProgressService I = ProgressService._();

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox('chhota_genius');
  }

  /// Used by tests (Hive.init already called with a temp directory).
  @visibleForTesting
  Future<void> initForTest() async => _box = await Hive.openBox('chhota_genius_test');

  // ---------------------------------------------------------------- levels
  /// Highest level the child may play (the glowing stone).
  int get currentLevel => _box.get('current', defaultValue: 1) as int;
  set currentLevel(int v) => _box.put('current', v);

  Map<int, int> get stars =>
      Map<int, int>.from((_box.get('stars', defaultValue: <dynamic, dynamic>{}) as Map).map((k, v) => MapEntry(int.parse('$k'), v as int)));

  void completeLevel(int id, int starCount, int totalLevels) {
    final s = stars;
    s[id] = (s[id] ?? 0) > starCount ? s[id]! : starCount;
    _box.put('stars', s.map((k, v) => MapEntry('$k', v)));
    if (id >= currentLevel && id < totalLevels) currentLevel = id + 1;
  }

  // ---------------------------------------------------------------- settings
  LangMode get langMode => LangMode.values[_box.get('lang', defaultValue: 0) as int];
  set langMode(LangMode m) => _box.put('lang', m.index);

  int get dailyLimitMinutes => _box.get('limit', defaultValue: 20) as int;
  set dailyLimitMinutes(int m) => _box.put('limit', m);

  // ---------------------------------------------------------------- screen time
  String get _today {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  int get secondsToday =>
      _box.get('day', defaultValue: '') == _today ? _box.get('secs', defaultValue: 0) as int : 0;

  void addSeconds(int s) {
    if (_box.get('day', defaultValue: '') != _today) {
      _box.put('day', _today);
      _box.put('secs', 0);
      _box.put('bonus', 0);
    }
    _box.put('secs', secondsToday + s);
  }

  int get bonusMinutesToday =>
      _box.get('day', defaultValue: '') == _today ? _box.get('bonus', defaultValue: 0) as int : 0;

  /// Parent grants extra minutes for today only.
  void grantBonus(int minutes) {
    addSeconds(0);
    _box.put('bonus', bonusMinutesToday + minutes);
  }

  bool get timeUp =>
      dailyLimitMinutes > 0 && secondsToday >= (dailyLimitMinutes + bonusMinutesToday) * 60;

  // ---------------------------------------------------------------- report
  Map<String, List<int>> get topicStats {
    final raw = _box.get('topics', defaultValue: <dynamic, dynamic>{}) as Map;
    return raw.map((k, v) => MapEntry('$k', List<int>.from(v as List)));
  }

  void recordAnswer(String topic, bool correct) {
    final t = topicStats;
    final v = t[topic] ?? [0, 0];
    if (correct) {
      v[0]++;
    } else {
      v[1]++;
    }
    t[topic] = v;
    _box.put('topics', t);
  }

  Future<void> resetProgress() async {
    await _box.delete('current');
    await _box.delete('stars');
    await _box.delete('topics');
  }
}
