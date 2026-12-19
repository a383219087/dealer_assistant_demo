import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../data/watch_prefs_store.dart';
import '../models/models.dart';

enum AgentMode { chat, publish, find, buyLead, costAsk, logistics }

class AgentSession {
  AgentSession(this.mode);

  AgentMode mode;
  final List<AgentLine> lines = [];

  String modelKey = 'bmw';
  String description = '';
  String? mileage;
  String? color;
  double? quote;
  double? floor;
  bool photosReady = false;
  final Set<String> services = {};
  String pendingKind = '求购';
  int wholesalePhotos = 0;
  String? wholesaleModel;
  String? wholesaleMileage;
  String? wholesalePrice;
  String? wholesaleDesc;
  bool wholesaleMode = false;
  bool noAccident = false;
  String findSeries = 'GLE';
  int findYear = 2021;
  String? costFocusId;

  static const chatQuickActions = [
    AgentAction('ex_bmw', '发一台宝马3系'),
    AgentAction('ex_gle', '找奔驰GLE'),
    AgentAction('ex_customer', '记一位客户'),
    AgentAction('ex_wecom', '整理企微客户'),
    AgentAction('ex_wholesale', '发批发'),
    AgentAction('ex_lead', '记收购线索'),
    AgentAction('ex_cost', '问最高可收价'),
    AgentAction('ex_logistics', '查物流'),
  ];

  void start() {
    switch (mode) {
      case AgentMode.chat:
        _ai(
          '你好，我是金鱼塘二手车交易管理系统（JCTS）的 AI 助手。直接说要办的事：发车、找车、查物流、记一位客户、整理企业微信里的客户和聊天线索。',
          actions: chatQuickActions,
        );
        emitWatchDigest();
        break;
      case AgentMode.publish:
        _ai('您好，您可以说「我要发车」，或者「我要发一辆23年宝马3系，钥匙两把，结构件原版，漆面有损伤」。', actions: const [
          AgentAction('ex_publish', '我要发车'),
          AgentAction('ex_bmw', '我要发一辆23年宝马3系，钥匙两把，结构件原版，漆面有损伤'),
        ]);
        break;
      case AgentMode.find:
        _ai('您可以说「我要找一辆21年奔驰GLE，不要事故车」。也可以说「我要批发一辆20年凯美瑞，5万公里，12万」。', actions: const [
          AgentAction('ex_gle', '我要找一辆21年奔驰GLE，不要事故车'),
          AgentAction('ex_wholesale', '我要批发一辆20年凯美瑞，5万公里，12万'),
        ]);
        break;
      case AgentMode.buyLead:
        _ai('把收购线索说给我，例如「杭州，20年凯美瑞，8万公里，车主要9万，周六能看」。', actions: const [
          AgentAction('ex_lead', '杭州，20年凯美瑞，8万公里，车主要9万，周六能看'),
        ]);
        break;
      case AgentMode.costAsk:
        _ai('问最高可收价，例如「这台凯美瑞最高收到多少」。', actions: const [
          AgentAction('ex_cost', '这台凯美瑞最高收到多少'),
        ]);
        break;
      case AgentMode.logistics:
        _ai('问在途、延误或给外地车预约板车。例如「现在有哪些车在路上」「嘉兴汉为什么延误」。', actions: const [
          AgentAction('ex_logistics', '现在有哪些车在路上'),
          AgentAction('ask_delay', '嘉兴汉为什么延误'),
          AgentAction('book_remote', '给宁波GLE安排板车'),
        ]);
        break;
    }
  }

  void user(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    lines.add(AgentLine(self: true, text: text));
    if (_unrelated(text)) {
      _reject();
      return;
    }
    if (_isLogistics(text)) {
      mode = AgentMode.logistics;
      _onLogistics(text);
      return;
    }
    if (mode == AgentMode.chat) {
      _routeFromChat(text);
      return;
    }
    switch (mode) {
      case AgentMode.chat:
        break;
      case AgentMode.publish:
        _onPublish(text);
        break;
      case AgentMode.find:
        if (wholesaleMode || text.contains('批发')) {
          _onWholesale(text);
        } else {
          _onFind(text);
        }
        break;
      case AgentMode.buyLead:
        _onBuyLead(text);
        break;
      case AgentMode.costAsk:
        _onCost(text);
        break;
      case AgentMode.logistics:
        _onLogistics(text);
        break;
    }
  }

  /// 按收购关注汇总三类车源；可重复调用（进入 AI 时刷新）
  void emitWatchDigest({bool replacePrevious = false}) {
    if (!Get.isRegistered<WatchPrefsStore>()) return;
    final store = WatchPrefsStore.to;
    if (store.prefs.isEmpty) return;
    if (replacePrevious) {
      lines.removeWhere((e) => e.card == 'watch');
    }
    final text = store.digestText();
    if (text.isEmpty) return;
    _ai(
      text,
      card: 'watch',
      actions: const [
        AgentAction('watch_more:match', '匹配度最高 · 看更多'),
        AgentAction('watch_more:value', '性价比最高 · 看更多'),
        AgentAction('watch_more:near', '距离最近 · 看更多'),
        AgentAction('refresh_watch', '按关注再汇总一次'),
      ],
    );
  }

  void _routeFromChat(String text) {
    if (text.contains('企微') || text.contains('企业微信')) {
      _onWecom(text);
      return;
    }
    if (_isCustomerSentence(text)) {
      _onAddCustomer(text);
      return;
    }
    if (text.contains('最高') || text.contains('可收') || text.contains('收到多少') || text.contains('收价')) {
      mode = AgentMode.costAsk;
      _onCost(text);
      return;
    }
    if (text.contains('收购') || text.contains('车主要') || (text.contains('能看') && text.contains('万'))) {
      mode = AgentMode.buyLead;
      _onBuyLead(text);
      return;
    }
    if (text.contains('批发')) {
      mode = AgentMode.find;
      wholesaleMode = true;
      _onWholesale(text);
      return;
    }
    if (text.contains('找') || text.contains('求购') || text.contains('GLE') || text.contains('不要事故')) {
      mode = AgentMode.find;
      _onFind(text);
      return;
    }
    if (text.contains('发车') || text.contains('发一辆') || text.contains('发一台') || text.contains('宝马')) {
      mode = AgentMode.publish;
      _onPublish(text);
      return;
    }
    _ai(
      '可以说：发车、找车、查物流、记一位客户、整理企微、批发、记收购线索、问最高可收价。',
      actions: chatQuickActions,
    );
  }

  void action(String id) {
    switch (id) {
      case 'ex_publish':
        user('我要发车');
        break;
      case 'ex_bmw':
        user('我要发一辆23年宝马3系，钥匙两把，结构件原版，漆面有损伤');
        break;
      case 'ex_gle':
        user('我要找一辆21年奔驰GLE，不要事故车');
        break;
      case 'ex_wholesale':
        user('我要批发一辆20年凯美瑞，5万公里，12万');
        break;
      case 'ex_lead':
        user('杭州，20年凯美瑞，8万公里，车主要9万，周六能看');
        break;
      case 'ex_cost':
        user('这台凯美瑞最高收到多少');
        break;
      case 'ex_customer':
        user('记一位客户：陈先生，预算25万，想买汉，这周末，有置换');
        break;
      case 'ex_wecom':
        user('整理企业微信里的客户和聊天线索');
        break;
      case 'ex_logistics':
        user('现在有哪些车在路上');
        break;
      case 'ask_delay':
        user('嘉兴汉为什么延误');
        break;
      case 'book_remote':
        _bookRemote();
        break;
      case 'open_logistics':
        _ai('运单列表在「管店 · 物流追踪」。这里先给你汇总。\n${MockStore.to.logisticsDigest()}', card: 'logistics', actions: const [
          AgentAction('ex_logistics', '刷新在途'),
          AgentAction('book_remote', '给宁波GLE安排板车'),
        ]);
        break;
      case 'refresh_watch':
        emitWatchDigest(replacePrevious: true);
        break;
      case 'sample_photos':
        photosReady = true;
        lines.add(const AgentLine(self: true, text: '使用示例车辆照片和行驶证'));
        _showLicense();
        break;
      case 'confirm_ocr':
        _afterLicense();
        break;
      case 'accept_price':
        final market = _marketOf(modelKey);
        quote ??= market.$1;
        floor ??= market.$2;
        _offerServices();
        break;
      case 'toggle_detect':
      case 'toggle_s4':
      case 'toggle_claim':
        final key = id.replaceFirst('toggle_', '');
        if (!services.add(key)) services.remove(key);
        _ai(services.isEmpty ? '已取消加购，可以先发布。' : '已选服务合计 ${_money(serviceTotal)} 元。', actions: _serviceActions());
        break;
      case 'skip_services':
        services.clear();
        _ai('可以先发布，之后再补。', actions: const [AgentAction('confirm_publish', '确认发布')]);
        break;
      case 'go_pay':
        _ai('演示支付单：${_payLines()}合计 ${_money(serviceTotal)} 元。', card: 'pay', actions: const [
          AgentAction('pay_ok', '支付成功'),
          AgentAction('pay_fail', '支付未完成'),
        ]);
        break;
      case 'pay_ok':
        _finishPublish('检测已模拟支付。没有请求真实支付。');
        break;
      case 'pay_fail':
        _ai('支付未完成，草稿还在，可再次支付。');
        break;
      case 'confirm_publish':
        if (services.isNotEmpty) {
          action('go_pay');
        } else {
          _finishPublish('报价 ${quote ?? '-'} 万，底价 ${floor ?? '-'} 万。');
        }
        break;
      case 'more_near':
      case 'more_value':
      case 'more_match':
        _more(id.replaceFirst('more_', ''));
        break;
      case 'unsatisfied':
        _askPost();
        break;
      case 'post_want':
        pendingKind = '求购';
        _draftPost();
        break;
      case 'post_buy':
        pendingKind = '收购';
        _draftPost();
        break;
      case 'confirm_post':
        MockStore.to.addPublished('$pendingKind已发布（演示）');
        _ai('$pendingKind已发布（演示）。未调用真实提交。', card: 'done');
        break;
      case 'wholesale_photos':
        wholesalePhotos = 3;
        lines.add(const AgentLine(self: true, text: '使用 3 张示例图'));
        _tryFinishWholesale();
        break;
      case 'confirm_wholesale':
        MockStore.to.addPublished('批发已发布（演示）');
        _ai('批发已发布（演示）。批发帖 10 天有效，最多 6 台。', card: 'done');
        break;
      case 'save_lead':
        final now = DateTime.now();
        MockStore.to.buyLeads.insert(
          0,
          BuyLead(
            id: 'b-${now.millisecondsSinceEpoch}',
            title: description.isEmpty ? '新收购线索' : description,
            expectPrice: quote ?? 0,
            seeAt: now.add(const Duration(days: 1)),
            nextRemind: now.add(const Duration(hours: 20)),
            city: '杭州',
            note: description,
            linkedCostCarId: 'cost-camry',
          ),
        );
        _ai('收购线索已记上，周六前提醒你。可到「管店 · 收购线索」查看。', card: 'done');
        break;
      case 'open_cost':
        costFocusId = 'cost-camry';
        _showCost(MockStore.to.costById('cost-camry')!);
        break;
      default:
        if (id.startsWith('miles:')) {
          mileage = id.substring(6);
          color ??= '白色';
          _priceCard();
        } else if (id.startsWith('advance:')) {
          final sid = id.substring(8);
          MockStore.to.advanceShipment(sid);
          final s = MockStore.to.shipmentById(sid);
          if (s == null) {
            _ai('这单运单找不到了。');
          } else {
            _ai('${s.carTitle} 已推进到：${s.statusLabel}，现停 ${s.currentPlace}。演示节点，不是真实GPS。', card: 'logistics', data: {'id': s.id}, actions: [
              const AgentAction('open_logistics', '打开物流追踪'),
              if (s.isActive) AgentAction('advance:${s.id}', '再推进一站'),
            ]);
          }
        }
    }
  }

  double get serviceTotal {
    var sum = 0.0;
    if (services.contains('detect')) sum += 299;
    if (services.contains('s4')) sum += 19.9;
    if (services.contains('claim')) sum += 25;
    return sum;
  }

  List<Vehicle> recommend(String bucket) {
    final pool = MockStore.to.marketCars(noAccident: noAccident, series: findSeries);
    final list = [...pool];
    if (bucket == 'near') {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    } else if (bucket == 'value') {
      list.sort((a, b) => a.landed.compareTo(b.landed));
    } else {
      list.sort((a, b) {
        final as = (a.year == findYear ? 2 : 0) + a.tags.length;
        final bs = (b.year == findYear ? 2 : 0) + b.tags.length;
        return bs.compareTo(as);
      });
    }
    return list;
  }

  void _onPublish(String text) {
    if (text.contains('找') && text.contains('车') && !text.contains('发')) {
      _ai('找车请切到助手里的找车模式。');
      return;
    }
    if (text.contains('汉') || text.contains('比亚迪')) modelKey = 'han';
    if (text.contains('GLE') || text.contains('奔驰')) modelKey = 'gle';
    if (text.contains('宝马') || text.contains('3系')) modelKey = 'bmw';
    if (text.contains('钥匙') || text.contains('结构') || text.contains('漆面')) {
      description = text;
    }
    final mile = RegExp(r'(\d+(?:\.\d+)?)\s*万?公里').firstMatch(text);
    if (mile != null) mileage = mile.group(1);
    if (text.contains('白')) color = '白色';
    if (text.contains('黑')) color = '黑色';
    if (!photosReady) {
      _ai('先上传车辆照片和行驶证。车辆照片至少 5 张，行驶证 1 张。', actions: const [
        AgentAction('sample_photos', '使用示例照片和行驶证'),
      ]);
      return;
    }
    _showLicense();
  }

  void _showLicense() {
    final lic = _licenseOf(modelKey);
    _ai('识别到行驶证（演示），请确认。\n${lic.entries.map((e) => '${e.key}：${e.value}').join('\n')}', card: 'license', actions: const [
      AgentAction('confirm_ocr', '确认，继续'),
    ]);
  }

  void _afterLicense() {
    if (mileage == null || color == null) {
      _ai('还差表显里程和车身颜色。', actions: const [
        AgentAction('miles:3.2', '3.2万公里，白色'),
        AgentAction('miles:6.2', '6.2万公里，黑色'),
      ]);
      return;
    }
    _priceCard();
  }

  void _priceCard() {
    final market = _marketOf(modelKey);
    quote = market.$1;
    floor = market.$2;
    final desc = description.isEmpty ? '车况按你补充的内容生成。' : '车况描述已写入：$description';
    _ai('按同城同款在售行情，这辆车 3 天内能卖出的价格是 ${market.$1} 万。建议报价 ${market.$1} 万，底价 ${market.$2} 万。示例行情。$desc',
        card: 'price',
        actions: const [AgentAction('accept_price', '按这个价')]);
  }

  void _finishPublish(String extra) {
    final spec = _licenseOf(modelKey);
    final title = spec['车型'] ?? '新入库车源';
    final series = modelKey == 'han' ? '汉' : (modelKey == 'gle' ? 'GLE' : '宝马3系');
    final year = modelKey == 'han' ? 2022 : (modelKey == 'gle' ? 2021 : 2023);
    final car = Vehicle(
      id: 'pub-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      series: series,
      year: year,
      city: '杭州',
      distanceKm: 0,
      price: quote ?? 0,
      floor: floor ?? 0,
      logistics: 0,
      accident: false,
      structure: description.contains('原版') ? '原版' : '未见记录',
      mileage: double.tryParse(mileage ?? '') ?? 0,
      stockDays: 0,
      detectValid: services.contains('detect'),
      maintainValid: services.contains('s4'),
      claimValid: services.contains('claim'),
      paint: description.contains('漆面') ? '有损伤' : '正常',
      cityScope: '同城',
      market: quote ?? 0,
      inShop: true,
      tags: const ['新发'],
    );
    MockStore.to.addPublished('发车成功（演示）：$title 报价 $quote 万');
    MockStore.to.addShopCar(car);
    final matched = MockStore.to.matchesFor(car);
    final who = matched.isEmpty ? '暂无对得上的意向客户。' : '对得上的意向客户：${matched.map((c) => c.name).join('、')}。';
    _ai('车源已发布，已放入本店车源。$extra$who', card: 'done');
  }

  void _offerServices() {
    _ai('建议补检测、4S、出险。也可以先发布。', actions: _serviceActions());
  }

  List<AgentAction> _serviceActions() => const [
        AgentAction('toggle_detect', '下单检测 299元'),
        AgentAction('toggle_s4', '4S记录 19.9元'),
        AgentAction('toggle_claim', '出险记录 25元'),
        AgentAction('skip_services', '先发布，稍后补'),
        AgentAction('go_pay', '去支付已选项'),
        AgentAction('confirm_publish', '确认发布'),
      ];

  void _onFind(String text) {
    if (text.contains('不满意') || text.contains('不喜欢') || text.contains('换一批') || text.contains('太贵')) {
      _askPost();
      return;
    }
    if (text.contains('收购') || text.contains('收车')) {
      pendingKind = '收购';
      _draftPost();
      return;
    }
    noAccident = text.contains('不要事故') || text.contains('无事故');
    if (text.contains('凯美瑞')) findSeries = '凯美瑞';
    if (text.contains('GLE') || text.contains('奔驰')) {
      findSeries = 'GLE';
      findYear = 2021;
    }
    _showRecommend();
  }

  void _showRecommend() {
    final near = recommend('near');
    final value = recommend('value');
    final match = recommend('match');
    String one(String name, List<Vehicle> list) {
      if (list.isEmpty) return '$name：这类暂无符合条件的车';
      final car = list.first;
      return '$name：${car.title}，报价${car.price}万，物流${car.logistics}万，合计${car.landed.toStringAsFixed(2)}万，${car.accident ? '事故车' : '非事故'}';
    }

    _ai('${one('距离最近', near)}\n${one('物流后性价比最高', value)}\n${one('和描述最一致', match)}\n外地车谈妥后，我可以帮你预约板车并跟在途。', card: 'recommend', actions: const [
      AgentAction('more_near', '距离最近 · 更多'),
      AgentAction('more_value', '物流划算 · 更多'),
      AgentAction('more_match', '描述一致 · 更多'),
      AgentAction('book_remote', '给外地车安排板车'),
      AgentAction('unsatisfied', '不太满意'),
    ]);
  }

  void _more(String bucket) {
    final list = recommend(bucket);
    if (list.isEmpty) {
      _ai('这类暂无符合条件的车。');
      return;
    }
    _ai(list.map((car) => '${car.title} ${car.price}万 ${car.accident ? '事故' : '非事故'}').join('\n'), card: 'more');
  }

  void _askPost() {
    _ai('要不要按这些条件发一条求购？$findYear年$findSeries${noAccident ? '，不要事故车' : ''}，城市杭州。', actions: const [
      AgentAction('post_want', '发布求购'),
      AgentAction('post_buy', '改成收购'),
    ]);
  }

  void _draftPost() {
    final text = pendingKind == '收购'
        ? '收购$findSeries，优先$findYear年，${noAccident ? '不要事故，' : ''}杭州看车。'
        : '杭州收$findSeries，优先$findYear年${noAccident ? '，不要事故' : ''}，本周能看车。';
    _ai('已按历史$pendingKind写法生成文案：\n$text', card: 'draft', actions: const [
      AgentAction('confirm_post', '确认发布'),
    ]);
  }

  void _onWholesale(String text) {
    wholesaleMode = true;
    if (text.contains('凯美瑞')) wholesaleModel = '2020年凯美瑞';
    final mile = RegExp(r'(\d+(?:\.\d+)?)\s*万?公里').firstMatch(text);
    if (mile != null) wholesaleMileage = '${mile.group(1)}万公里';
    final price = RegExp(r'(\d+(?:\.\d+)?)万(?!公里)').firstMatch(text);
    if (price != null) {
      final value = double.parse(price.group(1)!);
      if (value >= 1000) {
        _ai('批发价需小于1000万。');
        return;
      }
      wholesalePrice = '${price.group(1)}万';
    }
    wholesaleDesc ??= '20年凯美瑞，5万公里，批发价12万，演示文案。';
    if (wholesaleModel == null || wholesaleMileage == null || wholesalePrice == null) {
      _ai('批发还缺品牌车型、里程或批发价。');
      return;
    }
    _tryFinishWholesale();
  }

  void _tryFinishWholesale() {
    if (wholesalePhotos < 3) {
      _ai('批发还需要至少 3 张图片。车型 $wholesaleModel，里程 $wholesaleMileage，批发价 $wholesalePrice。', actions: const [
        AgentAction('wholesale_photos', '使用 3 张示例图'),
      ]);
      return;
    }
    _ai('批发信息已齐：$wholesaleModel，$wholesaleMileage，批发价 $wholesalePrice。', actions: const [
      AgentAction('confirm_wholesale', '确认发布批发'),
    ]);
  }

  void _onBuyLead(String text) {
    description = text;
    final price = RegExp(r'要(\d+(?:\.\d+)?)万').firstMatch(text);
    quote = price != null ? double.parse(price.group(1)!) : 9.0;
    _ai('已拆出：车型与里程在句子里，心理价 $quote万，看车时间周六。确认后记入收购线索。', actions: const [
      AgentAction('save_lead', '确认记入'),
      AgentAction('open_cost', '先看最高可收价'),
    ]);
  }

  void _onCost(String text) {
    CostCard? card;
    if (text.contains('凯美瑞')) card = MockStore.to.costById('cost-camry');
    if (text.contains('汉')) card = MockStore.to.costById('cost-han');
    if (text.contains('GLE') || text.contains('奔驰')) card = MockStore.to.costById('cost-gle');
    card ??= MockStore.to.costCards.first;
    _showCost(card);
  }

  void _showCost(CostCard card) {
    _ai(
      '${card.title}\n'
      '预计零售 ${card.retail}万 − 整备 ${card.prep}万 − 资金占用 ${card.holding}万 − 目标毛利 ${card.targetMargin}万 − 风险 ${card.risk}万\n'
      '= 最高可收价 ${card.maxBuy.toStringAsFixed(2)}万\n'
      '批发退路 ${card.wholesaleExit}万。\n'
      '人来改假设；签字打款仍由人完成。',
      card: 'cost',
      data: {'id': card.id},
    );
  }

  bool _unrelated(String text) {
    const keys = ['天气', '贷款', '晚饭', '股票', '你好吗'];
    if (keys.any(text.contains)) return true;
    const known = [
      '发', '车', '宝马', '奔驰', 'GLE', '凯美瑞', '汉', '公里', '批发', '求购', '收购', '事故',
      '照片', '图片', '白', '黑', '不满意', '钥匙', '收', '最高', '可收', '杭州', '万',
      '客户', '企微', '企业微信', '先生', '女士', '预算', '跟进', '置换',
      '物流', '板车', '运单', '在途', '路上', '托运', '延误', '运到', '到哪',
    ];
    return !known.any(text.contains);
  }

  void _reject() {
    if (mode == AgentMode.chat) {
      _ai('这事我暂不能办。可以说发车、找车、查物流、记一位客户、整理企微或问最高可收价。', actions: chatQuickActions);
      return;
    }
    if (mode == AgentMode.publish) {
      _ai('我现在只能帮你发车。你可以说：我要发一辆23年宝马3系，钥匙两把，结构件原版，漆面有损伤。');
      return;
    }
    if (mode == AgentMode.find) {
      _ai('我现在可以帮你找车，或按条件发求购、收购、批发。外地车也可以说「安排板车」。');
      return;
    }
    if (mode == AgentMode.logistics) {
      _ai('可以说在途汇总、某台车到哪了，或给外地车安排板车。', actions: const [
        AgentAction('ex_logistics', '现在有哪些车在路上'),
        AgentAction('ask_delay', '嘉兴汉为什么延误'),
        AgentAction('book_remote', '给宁波GLE安排板车'),
      ]);
      return;
    }
    _ai('请说和收购或收车价格相关的话。');
  }

  bool _isCustomerSentence(String text) {
    const keys = ['记一位客户', '新增客户', '记客户', '加一位客户', '客户跟进'];
    if (keys.any(text.contains)) return true;
    final hasPerson = text.contains('先生') || text.contains('女士') || text.contains('老板');
    return text.contains('客户') && (text.contains('预算') || text.contains('想买') || hasPerson);
  }

  void _onAddCustomer(String text) {
    final store = MockStore.to;
    final draftName = store.customerNameOf(text);
    final thin = draftName == '新客户' && !RegExp(r'\d+\s*万').hasMatch(text) && !text.contains('想买');
    if (thin) {
      _ai('说完整一点，例如：记一位客户，陈先生，预算25万，想买汉，这周末，有置换。', actions: const [
        AgentAction('ex_customer', '用这句示例'),
      ]);
      return;
    }
    final customer = store.addCustomerFromSentence(text);
    _ai(
      '已记下客户 ${customer.name}。意向 ${customer.intentCar}，预算 ${customer.budget}万，${customer.buyTime}，${customer.tradeIn ? '有置换' : '无置换'}。已放进客户跟进。',
      card: 'done',
    );
  }

  void _onWecom(String text) {
    final added = MockStore.to.importWecom();
    if (added.isEmpty) {
      _ai('企业微信里的客户和聊天线索都已经整理进客户跟进了。');
      return;
    }
    final lines = added.map((c) => '${c.source} · ${c.name} · ${c.intentCar} · ${c.budget}万 · ${c.note}').join('\n');
    _ai('从企业微信整理出 ${added.length} 条，已放进客户跟进：\n$lines', card: 'done');
  }

  bool _isLogistics(String text) {
    const keys = ['物流', '板车', '运单', '在途', '在路上', '托运', '运到哪', '到哪了', '延误'];
    return keys.any(text.contains);
  }

  void _onLogistics(String text) {
    final store = MockStore.to;
    if (text.contains('安排') || text.contains('预约') || text.contains('叫板车') || text.contains('发运')) {
      _bookRemote(hint: text);
      return;
    }
    final hits = store.searchShipments(text);
    if (hits.length == 1 || (hits.isNotEmpty && (text.contains('哪') || text.contains('延误') || text.contains('到了')))) {
      final s = hits.first;
      final delay = s.status == LogisticsStatus.delayed
          ? '延误原因（演示）：${s.events.isEmpty ? '承运未更新' : s.events.last.note}。人去打电话确认，我只根据运单说话。'
          : '按运单节点说明，不是实时 GPS。';
      _ai(
        '${s.carTitle} ${s.kindLabel}\n'
        '${s.fromCity} → ${s.toCity} · ${s.statusLabel}\n'
        '现停 ${s.currentPlace} · 承运 ${s.carrier} · 运单 ${s.waybill}\n'
        '预计 ${s.eta.month}-${s.eta.day} ${s.eta.hour}:00 到 · 运费 ${s.fee}万\n'
        '$delay',
        card: 'logistics',
        data: {'id': s.id},
        actions: [
          const AgentAction('open_logistics', '看全部运单'),
          if (s.isActive) AgentAction('advance:${s.id}', '演示推进一站'),
          const AgentAction('ex_logistics', '汇总在途'),
        ],
      );
      return;
    }
    _ai(store.logisticsDigest(), card: 'logistics', actions: const [
      AgentAction('open_logistics', '打开物流追踪'),
      AgentAction('ask_delay', '嘉兴汉为什么延误'),
      AgentAction('book_remote', '给宁波GLE安排板车'),
    ]);
  }

  void _bookRemote({String hint = ''}) {
    final store = MockStore.to;
    Vehicle? car;
    if (hint.contains('宁波') || hint.contains('GLE')) car = store.carById('g2');
    if (hint.contains('上海')) car = store.carById('g3');
    if (hint.contains('嘉兴')) car = store.carById('g5');
    if (car == null) {
      final remotes = recommend('value').where((c) => c.city != '杭州').toList();
      for (final c in remotes) {
        final live = store.shipmentForCar(c.id);
        if (live == null || !live.isActive) {
          car = c;
          break;
        }
      }
      car ??= remotes.isEmpty ? store.carById('g2') : remotes.first;
    }
    car ??= store.carById('g2');
    if (car == null) {
      _ai('没找到可预约板车的外地车。');
      return;
    }
    final existed = store.shipmentForCar(car.id);
    final s = store.bookFromVehicle(car);
    if (existed != null && existed.isActive && existed.id == s.id && existed.status != LogisticsStatus.pending) {
      _ai('${car.title} 已经在运：${s.statusLabel}，现停${s.currentPlace}。运单 ${s.waybill}。', card: 'logistics', data: {'id': s.id}, actions: const [
        AgentAction('open_logistics', '打开物流追踪'),
        AgentAction('ex_logistics', '汇总在途'),
      ]);
      return;
    }
    _ai(
      '已给 ${car.title} 预约板车（演示）。${s.fromCity} → ${s.toCity}，运费约 ${s.fee}万，运单 ${s.waybill}。'
      '板车公司确认和付款仍由人完成。可到「管店 · 物流追踪」看节点。',
      card: 'done',
      data: {'id': s.id},
      actions: [
        const AgentAction('open_logistics', '打开物流追踪'),
        AgentAction('advance:${s.id}', '演示推进一站'),
      ],
    );
  }

  void _ai(String text, {String? card, Map<String, Object?> data = const {}, List<AgentAction> actions = const []}) {
    lines.add(AgentLine(self: false, text: text, card: card, data: data, actions: actions));
  }

  String _payLines() {
    final parts = <String>[];
    if (services.contains('detect')) parts.add('检测299元');
    if (services.contains('s4')) parts.add('4S 19.9元');
    if (services.contains('claim')) parts.add('出险25元');
    if (parts.isEmpty) return '未选择付费项。';
    return '${parts.join('，')}。';
  }

  String _money(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(1);
  }

  Map<String, String> _licenseOf(String key) {
    switch (key) {
      case 'han':
        return {'车架号': 'LGXCE4CB3N0123456', '车型': '2022款 比亚迪汉 EV', '上牌': '2022-06'};
      case 'gle':
        return {'车架号': 'WDC1671234A123456', '车型': '2021款 奔驰GLE', '上牌': '2021-04'};
      default:
        return {'车架号': 'LBV12345678901234', '车型': '2023款 宝马3系', '上牌': '2023-03'};
    }
  }

  (double, double) _marketOf(String key) {
    if (key == 'han') return (14.2, 13.4);
    if (key == 'gle') return (33.4, 31.8);
    return (18.6, 17.6);
  }
}
