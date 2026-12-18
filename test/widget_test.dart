import 'package:dealer_assistant_demo/data/mock_store.dart';
import 'package:dealer_assistant_demo/data/watch_prefs_store.dart';
import 'package:dealer_assistant_demo/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('壳页四个 Tab 可进入', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put(MockStore());
    final w = Get.put(WatchPrefsStore());
    await w.load();
    await tester.pumpWidget(const DealerAssistantApp());
    await tester.pumpAndSettle();

    expect(find.text('今日'), findsWidgets);
    expect(find.text('车源'), findsWidgets);
    expect(find.text('AI 聊天'), findsWidgets);
    expect(find.text('管店'), findsWidgets);

    expect(find.text('跟 AI 聊'), findsOneWidget);

    await tester.tap(find.text('AI 聊天').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('AI 助手'), findsWidgets);
    expect(find.textContaining('直接说'), findsWidgets);

    await tester.tap(find.text('管店').last);
    await tester.pumpAndSettle();
    expect(find.text('客户跟进'), findsOneWidget);
  });
}
