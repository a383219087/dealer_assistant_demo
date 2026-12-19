import 'package:get/get.dart';

import '../models/models.dart';

class MockStore extends GetxController {
  static MockStore get to => Get.find();

  final vehicles = <Vehicle>[].obs;
  final customers = <Customer>[].obs;
  final wecomLeads = <WecomLead>[].obs;
  final buyLeads = <BuyLead>[].obs;
  final costCards = <CostCard>[].obs;
  final approvals = <PriceApproval>[].obs;
  final deliveries = <DeliveryOrder>[].obs;
  final shipments = <LogisticsShipment>[].obs;
  final publishedNotes = <String>[].obs;
  final roleFilter = '全部'.obs; // 全部 / 销售 / 收购 / 店长
  final focusTab = (-1).obs;

  @override
  void onInit() {
    super.onInit();
    _seed();
  }

  void _seed() {
    vehicles.assignAll([
      const Vehicle(
        id: 'shop-gle',
        title: '2021款 奔驰GLE',
        series: 'GLE',
        year: 2021,
        city: '杭州',
        distanceKm: 0,
        price: 32.8,
        floor: 31.5,
        logistics: 0,
        accident: false,
        structure: '原版',
        mileage: 6.2,
        stockDays: 12,
        detectValid: true,
        maintainValid: true,
        claimValid: false,
        paint: '局部修补',
        cityScope: '省内',
        market: 33.4,
        claimText: '出险1次，明细超过60天需重新查询',
        maintainText: '4S最近进店里程6.1万',
        inShop: true,
        tags: ['年款', '车系', '非事故'],
      ),
      const Vehicle(
        id: 'shop-passat',
        title: '2019款 大众帕萨特',
        series: '帕萨特',
        year: 2019,
        city: '杭州',
        distanceKm: 0,
        price: 9.8,
        floor: 9.2,
        logistics: 0,
        accident: false,
        structure: '原版',
        mileage: 8.5,
        stockDays: 46,
        followedUp: false,
        detectValid: true,
        maintainValid: false,
        claimValid: false,
        paint: '多处修补',
        cityScope: '跨省',
        market: 8.6,
        claimText: '出险记录缺失',
        maintainText: '4S记录已超过60天',
        inShop: true,
      ),
      const Vehicle(
        id: 'shop-camry',
        title: '2020款 丰田凯美瑞',
        series: '凯美瑞',
        year: 2020,
        city: '杭州',
        distanceKm: 0,
        price: 12.5,
        floor: 11.8,
        logistics: 0,
        accident: false,
        structure: '原版',
        mileage: 5.0,
        stockDays: 46,
        inShop: true,
        market: 12.8,
      ),
      const Vehicle(
        id: 'g1',
        title: '2021款 奔驰GLE 杭州',
        series: 'GLE',
        year: 2021,
        city: '杭州',
        distanceKm: 8,
        price: 32.8,
        floor: 31.5,
        logistics: 0.05,
        accident: false,
        structure: '原版',
        mileage: 6.2,
        tags: ['年款', '车系', '非事故'],
        market: 33.4,
      ),
      const Vehicle(
        id: 'g2',
        title: '2021款 奔驰GLE 宁波',
        series: 'GLE',
        year: 2021,
        city: '宁波',
        distanceKm: 150,
        price: 30.2,
        floor: 29.0,
        logistics: 0.18,
        accident: false,
        structure: '原版',
        mileage: 7.1,
        tags: ['年款', '车系', '非事故'],
        market: 33.0,
      ),
      const Vehicle(
        id: 'g3',
        title: '2021款 奔驰GLE 上海',
        series: 'GLE',
        year: 2021,
        city: '上海',
        distanceKm: 180,
        price: 33.6,
        floor: 32.0,
        logistics: 0.22,
        accident: false,
        structure: '原版',
        mileage: 4.4,
        tags: ['年款', '车系', '非事故', '低里程'],
        market: 33.8,
      ),
      const Vehicle(
        id: 'g4',
        title: '2020款 奔驰GLE 杭州 事故',
        series: 'GLE',
        year: 2020,
        city: '杭州',
        distanceKm: 3,
        price: 26.0,
        floor: 24.0,
        logistics: 0.02,
        accident: true,
        structure: '切割',
        mileage: 9.0,
        tags: ['事故'],
        market: 28.0,
      ),
      const Vehicle(
        id: 'g5',
        title: '2021款 奔驰GLE 嘉兴',
        series: 'GLE',
        year: 2021,
        city: '嘉兴',
        distanceKm: 90,
        price: 31.4,
        floor: 30.0,
        logistics: 0.12,
        accident: false,
        structure: '原版',
        mileage: 8.0,
        tags: ['年款', '车系', '非事故'],
        market: 32.5,
      ),
      const Vehicle(
        id: 'g6',
        title: '2019款 奔驰GLE 苏州',
        series: 'GLE',
        year: 2019,
        city: '苏州',
        distanceKm: 160,
        price: 24.5,
        floor: 23.0,
        logistics: 0.2,
        accident: false,
        structure: '原版',
        mileage: 11,
        tags: ['车系', '非事故'],
        market: 25.0,
      ),
    ]);

    final now = DateTime.now();
    customers.assignAll([
      Customer(
        id: 'c1',
        name: '张先生',
        budget: 33,
        buyTime: '本周',
        tradeIn: true,
        intentCar: '奔驰GLE',
        lastContact: now.subtract(const Duration(days: 2)),
        nextContact: now.subtract(const Duration(hours: 3)),
        urgency: CustomerUrgency.urgent,
        note: '急着买，不要事故车',
      ),
      Customer(
        id: 'c2',
        name: '李女士',
        budget: 12,
        buyTime: '半个月',
        tradeIn: false,
        intentCar: '凯美瑞',
        lastContact: now.subtract(const Duration(days: 4)),
        nextContact: now.subtract(const Duration(days: 1)),
        urgency: CustomerUrgency.searching,
        note: '还在比价',
      ),
      Customer(
        id: 'c3',
        name: '王老板',
        budget: 10,
        buyTime: '不急',
        tradeIn: false,
        intentCar: '帕萨特',
        lastContact: now.subtract(const Duration(days: 1)),
        nextContact: now.add(const Duration(days: 2)),
        urgency: CustomerUrgency.searching,
      ),
    ]);

    wecomLeads.assignAll([
      WecomLead(
        id: 'w1',
        name: '周女士',
        kind: '企微客户',
        lastMessage: '这台汉还有吗，预算20万左右',
        intentCar: '汉',
        budget: 20,
      ),
      WecomLead(
        id: 'w2',
        name: '孙先生',
        kind: '企微客户',
        lastMessage: '周末过来看GLE，比较急',
        intentCar: '奔驰GLE',
        budget: 35,
        urgent: true,
      ),
      WecomLead(
        id: 'w3',
        name: '群聊·置换咨询',
        kind: '聊天线索',
        lastMessage: '旧车帕萨特想置换凯美瑞，问差价',
        intentCar: '凯美瑞',
        budget: 12,
        tradeIn: true,
      ),
      WecomLead(
        id: 'w4',
        name: '私聊·未留名',
        kind: '聊天线索',
        lastMessage: '有没有8万左右的代步车，先看看',
        intentCar: '代步车',
        budget: 8,
      ),
    ]);

    buyLeads.assignAll([
      BuyLead(
        id: 'b1',
        title: '2020年凯美瑞 8万公里',
        expectPrice: 9.0,
        seeAt: now.add(const Duration(hours: 5)),
        nextRemind: now.add(const Duration(hours: 4)),
        city: '杭州',
        note: '车主要9万，周六能看',
        linkedCostCarId: 'cost-camry',
      ),
      BuyLead(
        id: 'b2',
        title: '2021年汉EV',
        expectPrice: 13.5,
        seeAt: now.add(const Duration(days: 1)),
        nextRemind: now.add(const Duration(days: 1)),
        city: '杭州',
        linkedCostCarId: 'cost-han',
      ),
    ]);

    costCards.assignAll([
      CostCard(
        id: 'cost-camry',
        title: '2020款凯美瑞',
        retail: 12.8,
        prep: 0.35,
        holding: 0.18,
        targetMargin: 0.45,
        risk: 0.2,
        wholesaleExit: 10.8,
      ),
      CostCard(
        id: 'cost-han',
        title: '2022款汉EV',
        retail: 14.2,
        prep: 0.4,
        holding: 0.15,
        targetMargin: 0.5,
        risk: 0.35,
        wholesaleExit: 12.0,
      ),
      CostCard(
        id: 'cost-gle',
        title: '2021款奔驰GLE',
        retail: 33.4,
        prep: 0.6,
        holding: 0.4,
        targetMargin: 0.8,
        risk: 0.3,
        wholesaleExit: 29.5,
      ),
    ]);

    approvals.assignAll([
      PriceApproval(
        id: 'a1',
        carId: 'shop-passat',
        carTitle: '2019款大众帕萨特',
        askPrice: 9.0,
        floor: 9.2,
        reason: '客户嫌贵，库龄46天想出掉',
      ),
      PriceApproval(
        id: 'a2',
        carId: 'shop-gle',
        carTitle: '2021款奔驰GLE',
        askPrice: 31.2,
        floor: 31.5,
        reason: '置换客户，差三千谈不拢',
      ),
    ]);

    deliveries.assignAll([
      DeliveryOrder(
        id: 'd1',
        carTitle: '2021款奔驰GLE',
        customerName: '张先生',
        deliverAt: now.add(const Duration(days: 1)),
        items: [
          DeliveryItem(key: 'key', label: '钥匙', done: true),
          DeliveryItem(key: 'license', label: '行驶证', done: true),
          DeliveryItem(key: 'reg', label: '登记证', done: false),
          DeliveryItem(key: 'force', label: '交强险', done: true),
          DeliveryItem(key: 'inspect', label: '年检', done: true),
          DeliveryItem(key: 'ticket', label: '违章', done: false),
          DeliveryItem(key: 'pay', label: '车款到账', done: true),
          DeliveryItem(key: 'day', label: '交车日确认', done: false),
        ],
      ),
    ]);

    shipments.assignAll([
      LogisticsShipment(
        id: 'lg1',
        carTitle: '2021款 奔驰GLE',
        carId: 'g2',
        kind: LogisticsKind.inbound,
        fromCity: '宁波',
        toCity: '杭州',
        carrier: '金鱼塘板车',
        waybill: 'JCTS-LG-1021',
        status: LogisticsStatus.inTransit,
        currentPlace: '绍兴服务区',
        eta: now.add(const Duration(hours: 5)),
        fee: 0.18,
        events: [
          LogisticsEvent(at: now.subtract(const Duration(hours: 8)), place: '宁波车场', note: '检测确认，板车揽收'),
          LogisticsEvent(at: now.subtract(const Duration(hours: 4)), place: '宁波绕城', note: '已装车发运'),
          LogisticsEvent(at: now.subtract(const Duration(hours: 1)), place: '绍兴服务区', note: '在途，司机报平安'),
        ],
      ),
      LogisticsShipment(
        id: 'lg2',
        carTitle: '2022款 比亚迪汉 EV',
        carId: 'cost-han',
        kind: LogisticsKind.inbound,
        fromCity: '嘉兴',
        toCity: '杭州',
        carrier: '杭嘉物流',
        waybill: 'JCTS-LG-1022',
        status: LogisticsStatus.delayed,
        currentPlace: '嘉兴南湖装车点',
        eta: now.subtract(const Duration(hours: 6)),
        fee: 0.12,
        events: [
          LogisticsEvent(at: now.subtract(const Duration(days: 1, hours: 4)), place: '嘉兴看车点', note: '收购成交，预约板车'),
          LogisticsEvent(at: now.subtract(const Duration(hours: 10)), place: '嘉兴南湖装车点', note: '暴雨封路，发车推迟'),
        ],
      ),
      LogisticsShipment(
        id: 'lg3',
        carTitle: '2020款 丰田凯美瑞',
        carId: 'shop-camry',
        kind: LogisticsKind.outbound,
        fromCity: '杭州',
        toCity: '苏州',
        carrier: '金鱼塘板车',
        waybill: 'JCTS-LG-1023',
        status: LogisticsStatus.picked,
        currentPlace: '杭州余杭装车点',
        eta: now.add(const Duration(days: 1)),
        fee: 0.2,
        events: [
          LogisticsEvent(at: now.subtract(const Duration(hours: 3)), place: '杭州店', note: '客户确认苏州交车，预约板车'),
          LogisticsEvent(at: now.subtract(const Duration(minutes: 40)), place: '杭州余杭装车点', note: '已装车，待出城'),
        ],
      ),
    ]);
  }

  List<Vehicle> get shopCars => vehicles.where((v) => v.inShop).toList();

  List<Vehicle> marketCars({required bool noAccident, String series = 'GLE'}) {
    return vehicles.where((v) {
      if (v.inShop) return false;
      if (series.isNotEmpty && v.series != series) return false;
      if (noAccident && v.accident) return false;
      return true;
    }).toList();
  }

  List<TodayTask> todayTasks() {
    final now = DateTime.now();
    final tasks = <TodayTask>[];
    final role = roleFilter.value;

    if (role == '全部' || role == '销售') {
      for (final c in customers) {
        if (c.nextContact.isBefore(now)) {
          tasks.add(TodayTask(
            id: 'tc-${c.id}',
            kind: TodayKind.customer,
            title: '联系 ${c.name}',
            reason: c.urgency == CustomerUrgency.urgent
                ? '急购，超过约1天未联系 · ${c.intentCar}'
                : '找车中，超过约3天节奏 · 预算${c.budget}万',
            route: 'customers',
          ));
        }
      }
    }
    if (role == '全部' || role == '收购') {
      for (final b in buyLeads) {
        if (b.nextRemind.difference(now).inHours <= 12) {
          tasks.add(TodayTask(
            id: 'tb-${b.id}',
            kind: TodayKind.buyLead,
            title: '看车 ${b.title}',
            reason: '心理价 ${b.expectPrice}万 · ${b.city}',
            route: 'buyLeads',
          ));
        }
      }
    }
    if (role == '全部' || role == '销售' || role == '店长') {
      for (final v in shopCars) {
        if (v.stockDays >= 35) {
          tasks.add(TodayTask(
            id: 'ts-${v.id}',
            kind: TodayKind.stock,
            title: v.title,
            reason: '库龄${v.stockDays}天，已超过店内预警',
            route: 'car:${v.id}',
          ));
        } else if (!v.followedUp) {
          tasks.add(TodayTask(
            id: 'tf-${v.id}',
            kind: TodayKind.stock,
            title: v.title,
            reason: '超期未跟进',
            route: 'car:${v.id}',
          ));
        } else if (!v.claimValid || !v.maintainValid) {
          tasks.add(TodayTask(
            id: 'tr-${v.id}',
            kind: TodayKind.stock,
            title: v.title,
            reason: !v.claimValid ? '出险记录需重新查询' : '4S记录已超过60天',
            route: 'car:${v.id}',
          ));
        }
      }
    }
    if (role == '全部' || role == '店长') {
      for (final a in approvals.where((e) => e.status == ApprovalStatus.pending)) {
        tasks.add(TodayTask(
          id: 'ta-${a.id}',
          kind: TodayKind.approval,
          title: '审批 ${a.carTitle}',
          reason: '报价${a.askPrice}万低于底价${a.floor}万',
          route: 'approvals',
        ));
      }
    }
    if (role == '全部' || role == '销售') {
      for (final d in deliveries) {
        if (d.missing > 0) {
          tasks.add(TodayTask(
            id: 'td-${d.id}',
            kind: TodayKind.delivery,
            title: '交车 ${d.carTitle}',
            reason: '还差${d.missing}项 · ${d.customerName}',
            route: 'delivery',
          ));
        }
      }
    }
    for (final s in shipments) {
      if (!s.isActive) continue;
      final inboundOk = s.kind == LogisticsKind.inbound && (role == '全部' || role == '收购' || role == '店长');
      final outboundOk = s.kind == LogisticsKind.outbound && (role == '全部' || role == '销售' || role == '店长');
      if (!inboundOk && !outboundOk) continue;
      final dueSoon = s.eta.difference(now).inHours <= 12;
      if (s.status == LogisticsStatus.delayed || dueSoon || s.status == LogisticsStatus.pending) {
        tasks.add(TodayTask(
          id: 'tl-${s.id}',
          kind: TodayKind.logistics,
          title: '物流 ${s.carTitle}',
          reason: s.status == LogisticsStatus.delayed
              ? '延误 · 现停${s.currentPlace} · ${s.fromCity}→${s.toCity}'
              : '${s.statusLabel} · ${s.currentPlace} · ${s.fromCity}→${s.toCity}',
          route: 'logistics:${s.id}',
        ));
      }
    }
    return tasks;
  }

  Customer addCustomerFromSentence(String text, {String source = '一句话', String? externalId}) {
    final name = _customerName(text);
    final budgetMatch = RegExp(r'(\d+(?:\.\d+)?)\s*万').firstMatch(text);
    final budget = budgetMatch != null ? double.parse(budgetMatch.group(1)!) : 0.0;
    final car = _intentCar(text);
    final tradeIn = text.contains('置换');
    final urgent = text.contains('急') || text.contains('今天') || text.contains('马上');
    final now = DateTime.now();
    final customer = Customer(
      id: 'c-${now.microsecondsSinceEpoch}',
      name: name,
      budget: budget,
      buyTime: _buyTime(text),
      tradeIn: tradeIn,
      intentCar: car,
      lastContact: now,
      nextContact: urgent ? now.add(const Duration(hours: 4)) : now.add(const Duration(days: 1)),
      urgency: urgent ? CustomerUrgency.urgent : CustomerUrgency.searching,
      note: text,
      source: source,
      externalId: externalId,
    );
    customers.insert(0, customer);
    return customer;
  }

  List<Customer> importWecom() {
    final now = DateTime.now();
    final added = <Customer>[];
    for (final lead in wecomLeads) {
      if (lead.imported) continue;
      if (customers.any((c) => c.externalId == lead.id)) {
        lead.imported = true;
        continue;
      }
      final customer = Customer(
        id: 'c-${lead.id}',
        name: lead.name,
        budget: lead.budget,
        buyTime: lead.urgent ? '本周' : '待约',
        tradeIn: lead.tradeIn,
        intentCar: lead.intentCar,
        lastContact: now,
        nextContact: lead.urgent ? now.add(const Duration(hours: 4)) : now.add(const Duration(days: 1)),
        urgency: lead.urgent ? CustomerUrgency.urgent : CustomerUrgency.searching,
        note: lead.lastMessage,
        source: lead.kind,
        externalId: lead.id,
      );
      customers.insert(0, customer);
      lead.imported = true;
      added.add(customer);
    }
    wecomLeads.refresh();
    return added;
  }

  int get wecomPending => wecomLeads.where((e) => !e.imported).length;

  String customerNameOf(String text) => _customerName(text);

  String _customerName(String text) {
    final labeled = RegExp(r'(?:记一位客户|新增客户|记客户|客户)[:：\s]*([\u4e00-\u9fa5]{2,8})').firstMatch(text);
    if (labeled != null) {
      var name = labeled.group(1)!;
      const stops = ['预算', '想买', '意向', '这周', '周末', '今天', '有置'];
      for (final stop in stops) {
        final at = name.indexOf(stop);
        if (at > 0) name = name.substring(0, at);
      }
      if (name.isNotEmpty && name != '一位') return name;
    }
    final titled = RegExp(r'([\u4e00-\u9fa5]{1,3}(?:先生|女士|老板))').firstMatch(text);
    if (titled != null) return titled.group(1)!;
    return '新客户';
  }

  String _intentCar(String text) {
    const known = ['凯美瑞', '帕萨特', '奔驰GLE', 'GLE', '宝马', '比亚迪汉', '汉EV', '汉', '代步车'];
    for (final car in known) {
      if (text.contains(car)) return car == 'GLE' ? '奔驰GLE' : car;
    }
    final want = RegExp(r'(?:想买|意向|看看)([\u4e00-\u9fa5A-Za-z0-9]{2,10})').firstMatch(text);
    if (want != null) return want.group(1)!;
    return '未说';
  }

  String _buyTime(String text) {
    if (text.contains('今天') || text.contains('马上')) return '今天';
    if (text.contains('周末')) return '这周末';
    if (text.contains('本周') || text.contains('这周')) return '本周';
    if (text.contains('不急')) return '不急';
    if (text.contains('半月') || text.contains('半个月')) return '半个月';
    return '待约';
  }

  void markCustomerContacted(String id) {
    final c = customers.firstWhere((e) => e.id == id);
    final now = DateTime.now();
    c.lastContact = now;
    c.nextContact = c.urgency == CustomerUrgency.urgent
        ? now.add(const Duration(days: 1))
        : now.add(const Duration(days: 3));
    customers.refresh();
  }

  void decideApproval(String id, bool ok, String note) {
    final a = approvals.firstWhere((e) => e.id == id);
    a.status = ok ? ApprovalStatus.approved : ApprovalStatus.rejected;
    a.decisionNote = note;
    approvals.refresh();
  }

  void toggleDelivery(String orderId, String key) {
    final o = deliveries.firstWhere((e) => e.id == orderId);
    final item = o.items.firstWhere((e) => e.key == key);
    item.done = !item.done;
    deliveries.refresh();
  }

  void addPublished(String note) => publishedNotes.insert(0, note);

  void addShopCar(Vehicle car) {
    vehicles.insert(0, car);
    focusTab.value = 1;
  }

  List<Customer> matchesFor(Vehicle car) {
    final list = customers.where((c) => _intentMatches(car, c)).toList();
    list.sort((a, b) {
      final urgent = (b.urgency == CustomerUrgency.urgent ? 1 : 0) - (a.urgency == CustomerUrgency.urgent ? 1 : 0);
      if (urgent != 0) return urgent;
      return a.nextContact.compareTo(b.nextContact);
    });
    return list;
  }

  bool _intentMatches(Vehicle car, Customer customer) {
    final want = customer.intentCar.replaceAll(' ', '');
    if (want.isEmpty || want == '未说' || want == '代步车') return false;
    if (customer.budget > 0 && car.price > customer.budget * 1.15) return false;
    final title = car.title.replaceAll(' ', '');
    final series = car.series.replaceAll(' ', '');
    if (title.contains(want) || (series.isNotEmpty && want.contains(series))) return true;
    return series.isNotEmpty && title.contains(want) == false && want.length >= 2 && series.contains(want);
  }

  Vehicle? carById(String id) {
    try {
      return vehicles.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  CostCard? costById(String id) {
    try {
      return costCards.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  LogisticsShipment? shipmentById(String id) {
    try {
      return shipments.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  LogisticsShipment? shipmentForCar(String carId) {
    for (final s in shipments) {
      if (s.carId == carId && s.isActive) return s;
    }
    for (final s in shipments) {
      if (s.carId == carId) return s;
    }
    return null;
  }

  List<LogisticsShipment> searchShipments(String text) {
    final q = text.replaceAll(' ', '');
    final hits = shipments.where((s) {
      return q.contains(s.fromCity) ||
          q.contains(s.toCity) ||
          q.contains(s.waybill) ||
          s.carTitle.contains(q) ||
          (q.contains('GLE') && s.carTitle.contains('GLE')) ||
          (q.contains('汉') && s.carTitle.contains('汉')) ||
          (q.contains('凯美瑞') && s.carTitle.contains('凯美瑞')) ||
          (q.contains('宁波') && s.fromCity == '宁波') ||
          (q.contains('嘉兴') && s.fromCity == '嘉兴') ||
          (q.contains('苏州') && s.toCity == '苏州');
    }).toList();
    return hits;
  }

  String logisticsDigest() {
    if (shipments.isEmpty) return '现在没有物流单。外地找车成交后，可以说「给这台车安排板车」。';
    final active = shipments.where((e) => e.isActive).length;
    final delayed = shipments.where((e) => e.status == LogisticsStatus.delayed).length;
    final lines = shipments.map((s) {
      final eta = '${s.eta.month}-${s.eta.day} ${s.eta.hour.toString().padLeft(2, '0')}:00';
      return '· ${s.carTitle} ${s.kindLabel} ${s.fromCity}→${s.toCity}，${s.statusLabel}，现停${s.currentPlace}，预计 $eta，运费${s.fee}万，运单 ${s.waybill}';
    }).join('\n');
    return '在途/未到 $active 单，其中延误 $delayed 单。演示轨迹，不是真实GPS。\n$lines';
  }

  LogisticsShipment bookFromVehicle(Vehicle car, {LogisticsKind kind = LogisticsKind.inbound}) {
    final existing = shipmentForCar(car.id);
    if (existing != null && existing.isActive) return existing;
    final now = DateTime.now();
    final from = kind == LogisticsKind.inbound ? car.city : '杭州';
    final to = kind == LogisticsKind.inbound ? '杭州' : (car.city == '杭州' ? '外地客户' : car.city);
    final shipment = LogisticsShipment(
      id: 'lg-${now.millisecondsSinceEpoch}',
      carTitle: car.title,
      carId: car.id,
      kind: kind,
      fromCity: from,
      toCity: to,
      carrier: '金鱼塘板车',
      waybill: 'JCTS-LG-${now.millisecondsSinceEpoch % 10000}',
      status: LogisticsStatus.pending,
      currentPlace: '$from装车点',
      eta: now.add(Duration(hours: car.distanceKm > 100 ? 18 : 10)),
      fee: car.logistics == 0 ? 0.15 : car.logistics,
      events: [
        LogisticsEvent(at: now, place: '$from装车点', note: 'AI 已预约板车（演示）'),
      ],
    );
    shipments.insert(0, shipment);
    return shipment;
  }

  void advanceShipment(String id) {
    final s = shipmentById(id);
    if (s == null || !s.isActive) return;
    final now = DateTime.now();
    switch (s.status) {
      case LogisticsStatus.pending:
        s.status = LogisticsStatus.picked;
        s.currentPlace = '${s.fromCity}装车点';
        s.events.add(LogisticsEvent(at: now, place: s.currentPlace, note: '已装车（演示推进）'));
        break;
      case LogisticsStatus.picked:
      case LogisticsStatus.delayed:
        s.status = LogisticsStatus.inTransit;
        s.currentPlace = '${s.fromCity}至${s.toCity}高速';
        s.eta = now.add(const Duration(hours: 4));
        s.events.add(LogisticsEvent(at: now, place: s.currentPlace, note: '恢复发运，在途（演示推进）'));
        break;
      case LogisticsStatus.inTransit:
        s.status = LogisticsStatus.arrived;
        s.currentPlace = '${s.toCity}${s.kind == LogisticsKind.inbound ? '店' : '交车点'}';
        s.eta = now;
        s.events.add(LogisticsEvent(at: now, place: s.currentPlace, note: '已到达（演示推进）'));
        break;
      case LogisticsStatus.arrived:
        break;
    }
    shipments.refresh();
  }
}
