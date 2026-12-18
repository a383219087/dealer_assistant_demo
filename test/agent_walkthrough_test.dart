import 'package:dealer_assistant_demo/data/mock_store.dart';
import 'package:dealer_assistant_demo/data/watch_prefs_store.dart';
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

  test('发车：无关拒绝，无照片无行情，齐了给 18.6 并演示支付', () {
    final session = AgentSession(AgentMode.publish)..start();
    session.user('今天天气怎么样');
    expect(session.lines.last.text, contains('宝马3系'));

    session.user('我要发车');
    expect(session.lines.last.text, contains('行驶证'));
    expect(session.lines.any((e) => e.card == 'price'), isFalse);

    session.action('sample_photos');
    session.action('confirm_ocr');
    session.action('miles:3.2');
    expect(session.quote, 18.6);
    expect(session.floor! <= session.quote!, isTrue);

    session.action('accept_price');
    session.action('toggle_detect');
    session.action('go_pay');
    expect(session.serviceTotal, 299);
    session.action('pay_ok');
    expect(session.lines.last.text, contains('本店车源'));
    final published = MockStore.to.shopCars.where((c) => c.id.startsWith('pub-'));
    expect(published, isNotEmpty);
    expect(published.first.title, contains('宝马3系'));
    expect(MockStore.to.focusTab.value, 1);
  });

  test('车源按意向车和预算匹配客户', () {
    final store = MockStore.to;
    final gle = store.carById('shop-gle')!;
    expect(store.matchesFor(gle).map((c) => c.name), contains('张先生'));
    final camry = store.carById('shop-camry')!;
    expect(store.matchesFor(camry).map((c) => c.name), contains('李女士'));
    expect(store.matchesFor(camry).map((c) => c.name), isNot(contains('张先生')));
  });

  test('找车排除事故，不满意后发求购', () {
    final session = AgentSession(AgentMode.find)..start();
    session.user('我要找一辆21年奔驰GLE，不要事故车');
    for (final bucket in ['near', 'value', 'match']) {
      final cars = session.recommend(bucket);
      expect(cars, isNotEmpty);
      expect(cars.every((c) => c.accident == false), isTrue);
    }
    session.action('unsatisfied');
    session.action('post_want');
    session.action('confirm_post');
    expect(session.lines.last.text, contains('求购已发布'));
  });

  test('批发不满三图不能完成', () {
    final session = AgentSession(AgentMode.find)..start();
    session.user('我要批发一辆20年凯美瑞，5万公里，12万');
    expect(session.lines.last.text, contains('3 张'));
    session.action('wholesale_photos');
    session.action('confirm_wholesale');
    expect(session.lines.last.text, contains('批发已发布'));
  });

  test('成本卡公式与分享无底价', () {
    final card = MockStore.to.costById('cost-camry')!;
    expect(card.maxBuy, closeTo(12.8 - 0.35 - 0.18 - 0.45 - 0.2, 0.001));
    final car = MockStore.to.carById('shop-gle')!;
    expect(car.shareCopy, isNot(contains('底价')));
    expect(car.index, greaterThan(0));
  });

  test('客户标记已联系会改下次时间', () {
    final store = MockStore.to;
    final before = store.customers.first.nextContact;
    store.markCustomerContacted(store.customers.first.id);
    expect(store.customers.first.nextContact.isAfter(before), isTrue);
  });

  test('一句话记下客户，企微线索只整理一次', () {
    final store = MockStore.to;
    final before = store.customers.length;
    final customer = store.addCustomerFromSentence('记一位客户：陈先生，预算25万，想买汉，这周末，有置换');
    expect(store.customers.length, before + 1);
    expect(customer.name, '陈先生');
    expect(customer.budget, 25);
    expect(customer.intentCar, '汉');
    expect(customer.tradeIn, isTrue);
    expect(customer.source, '一句话');

    final session = AgentSession(AgentMode.chat)..start();
    session.user('整理企业微信里的客户和聊天线索');
    expect(session.lines.last.text, contains('周女士'));
    expect(store.wecomPending, 0);
    session.user('再整理一次企业微信');
    expect(session.lines.last.text, contains('已经整理'));
  });

  test('统一聊天入口可按意图切到发车', () {
    final session = AgentSession(AgentMode.chat)..start();
    expect(session.lines.last.actions, isNotEmpty);
    session.user('我要发一辆23年宝马3系，钥匙两把，结构件原版，漆面有损伤');
    expect(session.mode, AgentMode.publish);
    expect(session.lines.last.text, contains('行驶证'));
  });
}
