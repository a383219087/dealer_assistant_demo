import 'package:dealer_assistant_demo/data/mock_store.dart';
import 'package:dealer_assistant_demo/data/watch_prefs_store.dart';
import 'package:dealer_assistant_demo/models/models.dart';
import 'package:dealer_assistant_demo/services/agent_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put(MockStore());
    final w = Get.put(WatchPrefsStore());
    await w.load();
  });

  test('关注条件匹配并排出三类列表', () {
    final store = WatchPrefsStore.to;
    expect(store.prefs, isNotEmpty);
    final match = store.ranked('match');
    final value = store.ranked('value');
    final near = store.ranked('near');
    expect(match, isNotEmpty);
    expect(value, isNotEmpty);
    expect(near, isNotEmpty);
    expect(store.digestText(), contains('匹配度最高'));
  });

  test('增删改关注并持久化', () async {
    final store = WatchPrefsStore.to;
    final id = 'w-test';
    await store.upsert(WatchPreference(id: id, series: '帕萨特', year: 2019, maxPrice: 10));
    expect(store.prefs.any((e) => e.id == id), isTrue);

    await store.upsert(WatchPreference(id: id, series: '帕萨特', year: 2018, maxPrice: 9.5));
    expect(store.prefs.firstWhere((e) => e.id == id).year, 2018);

    await store.remove(id);
    expect(store.prefs.any((e) => e.id == id), isFalse);

    Get.reset();
    Get.put(MockStore());
    final again = Get.put(WatchPrefsStore());
    await again.load();
    expect(again.prefs.any((e) => e.id == id), isFalse);
  });

  test('进入聊天会带出关注汇总', () {
    final session = AgentSession(AgentMode.chat)..start();
    expect(session.lines.any((e) => e.card == 'watch'), isTrue);
    expect(session.lines.last.actions.any((a) => a.id.startsWith('watch_more:')), isTrue);
  });
}
