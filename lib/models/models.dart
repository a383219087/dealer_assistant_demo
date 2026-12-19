class AgentAction {
  final String id;
  final String label;
  const AgentAction(this.id, this.label);
}

class AgentLine {
  final bool self;
  final String text;
  final String? card;
  final Map<String, Object?> data;
  final List<AgentAction> actions;

  const AgentLine({
    required this.self,
    required this.text,
    this.card,
    this.data = const {},
    this.actions = const [],
  });
}

class Vehicle {
  final String id;
  final String title;
  final String series;
  final int year;
  final String city;
  final double distanceKm;
  final double price;
  final double floor;
  final double logistics;
  final bool accident;
  final String structure;
  final double mileage;
  final int stockDays;
  final bool followedUp;
  final bool detectValid;
  final bool maintainValid;
  final bool claimValid;
  final String paint;
  final String cityScope;
  final double market;
  final String claimText;
  final String maintainText;
  final List<String> tags;
  final bool inShop;

  const Vehicle({
    required this.id,
    required this.title,
    required this.series,
    required this.year,
    required this.city,
    required this.distanceKm,
    required this.price,
    required this.floor,
    required this.logistics,
    required this.accident,
    required this.structure,
    required this.mileage,
    this.stockDays = 0,
    this.followedUp = true,
    this.detectValid = true,
    this.maintainValid = true,
    this.claimValid = true,
    this.paint = '正常',
    this.cityScope = '同城',
    this.market = 0,
    this.claimText = '',
    this.maintainText = '',
    this.tags = const [],
    this.inShop = false,
  });

  double get landed => price + logistics;

  int get conditionScore {
    var score = 0;
    if (structure == '原版') score += 16;
    if (!accident) score += 10;
    score += 7; // flood known no
    score += 7; // burn known no
    return score;
  }

  int get recordScore {
    var score = 0;
    if (detectValid) score += 10;
    if (maintainValid) score += 8;
    if (claimValid) score += 7;
    return score;
  }

  int get valueScore {
    final m = market == 0 ? price : market;
    if (price <= m) return 25;
    final over = (price - m) / m;
    final steps = (over / 0.02).floor();
    final left = 25 - steps * 5;
    return left < 0 ? 0 : left;
  }

  int get flowScore {
    if (cityScope == '同城') return 10;
    if (cityScope == '省内') return 7;
    return 4;
  }

  int get index => conditionScore + recordScore + valueScore + flowScore;

  String get grade {
    if (index >= 90) return '优先成交';
    if (index >= 75) return '正常交易';
    if (index >= 60) return '建议补报告或议价';
    return '谨慎交易';
  }

  String get shareCopy {
    final m = market == 0 ? price : market;
    final cheaper = price <= m
        ? '较3日行情价低${(m - price).toStringAsFixed(1)}万'
        : '较3日行情价高${(price - m).toStringAsFixed(1)}万';
    return '$title，报价${price.toStringAsFixed(1)}万。交易指数$index，$grade。'
        '${structure == '原版' ? '结构件原版已核实' : '结构件未见记录'}，'
        '${maintainValid ? '4S记录在有效期内' : '4S记录需重新查询'}，'
        '${claimText.isEmpty ? (claimValid ? '出险已核实' : '出险未见记录') : claimText}。'
        '$cheaper。漆面：$paint。演示数据。';
  }
}

enum CustomerUrgency { urgent, searching }

class Customer {
  final String id;
  String name;
  double budget;
  String buyTime;
  bool tradeIn;
  String intentCar;
  DateTime lastContact;
  DateTime nextContact;
  CustomerUrgency urgency;
  String note;
  final String source;
  final String? externalId;

  Customer({
    required this.id,
    required this.name,
    required this.budget,
    required this.buyTime,
    required this.tradeIn,
    required this.intentCar,
    required this.lastContact,
    required this.nextContact,
    required this.urgency,
    this.note = '',
    this.source = '店内',
    this.externalId,
  });
}

class WecomLead {
  final String id;
  final String name;
  final String kind;
  final String lastMessage;
  final String intentCar;
  final double budget;
  final bool tradeIn;
  final bool urgent;
  bool imported;

  WecomLead({
    required this.id,
    required this.name,
    required this.kind,
    required this.lastMessage,
    required this.intentCar,
    required this.budget,
    this.tradeIn = false,
    this.urgent = false,
    this.imported = false,
  });
}

class BuyLead {
  final String id;
  String title;
  double expectPrice;
  DateTime seeAt;
  DateTime nextRemind;
  String city;
  String note;
  String? linkedCostCarId;

  BuyLead({
    required this.id,
    required this.title,
    required this.expectPrice,
    required this.seeAt,
    required this.nextRemind,
    required this.city,
    this.note = '',
    this.linkedCostCarId,
  });
}

/// 收购关注条件：本地持久化，供 AI 汇总车源
class WatchPreference {
  final String id;
  String series;
  int? year;
  double? maxPrice;
  String? city;
  bool noAccident;

  WatchPreference({
    required this.id,
    required this.series,
    this.year,
    this.maxPrice,
    this.city,
    this.noAccident = true,
  });

  String get summary {
    final parts = <String>[series];
    if (year != null) parts.add('$year年');
    if (maxPrice != null) parts.add('≤$maxPrice万');
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (noAccident) parts.add('非事故');
    return parts.join(' · ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'series': series,
        'year': year,
        'maxPrice': maxPrice,
        'city': city,
        'noAccident': noAccident,
      };

  factory WatchPreference.fromJson(Map<String, dynamic> json) => WatchPreference(
        id: json['id'] as String,
        series: json['series'] as String? ?? '',
        year: json['year'] as int?,
        maxPrice: (json['maxPrice'] as num?)?.toDouble(),
        city: json['city'] as String?,
        noAccident: json['noAccident'] as bool? ?? true,
      );
}

class CostCard {
  final String id;
  final String title;
  double retail;
  double prep;
  double holding;
  double targetMargin;
  double risk;
  double wholesaleExit;

  CostCard({
    required this.id,
    required this.title,
    required this.retail,
    required this.prep,
    required this.holding,
    required this.targetMargin,
    required this.risk,
    required this.wholesaleExit,
  });

  double get maxBuy => retail - prep - holding - targetMargin - risk;
}

enum ApprovalStatus { pending, approved, rejected }

class PriceApproval {
  final String id;
  final String carId;
  final String carTitle;
  final double askPrice;
  final double floor;
  final String reason;
  ApprovalStatus status;
  String? decisionNote;

  PriceApproval({
    required this.id,
    required this.carId,
    required this.carTitle,
    required this.askPrice,
    required this.floor,
    required this.reason,
    this.status = ApprovalStatus.pending,
    this.decisionNote,
  });
}

class DeliveryItem {
  final String key;
  final String label;
  bool done;

  DeliveryItem({required this.key, required this.label, this.done = false});
}

class DeliveryOrder {
  final String id;
  final String carTitle;
  final String customerName;
  DateTime deliverAt;
  final List<DeliveryItem> items;

  DeliveryOrder({
    required this.id,
    required this.carTitle,
    required this.customerName,
    required this.deliverAt,
    required this.items,
  });

  int get missing => items.where((e) => !e.done).length;
}

enum LogisticsKind { inbound, outbound }

enum LogisticsStatus { pending, picked, inTransit, delayed, arrived }

class LogisticsEvent {
  final DateTime at;
  final String place;
  final String note;

  const LogisticsEvent({required this.at, required this.place, required this.note});
}

class LogisticsShipment {
  final String id;
  final String carTitle;
  final String? carId;
  final LogisticsKind kind;
  String fromCity;
  String toCity;
  String carrier;
  String waybill;
  LogisticsStatus status;
  String currentPlace;
  DateTime eta;
  double fee;
  final List<LogisticsEvent> events;

  LogisticsShipment({
    required this.id,
    required this.carTitle,
    this.carId,
    required this.kind,
    required this.fromCity,
    required this.toCity,
    required this.carrier,
    required this.waybill,
    required this.status,
    required this.currentPlace,
    required this.eta,
    required this.fee,
    required this.events,
  });

  bool get isActive => status != LogisticsStatus.arrived;

  String get kindLabel => kind == LogisticsKind.inbound ? '收购入店' : '售出交车';

  String get statusLabel {
    switch (status) {
      case LogisticsStatus.pending:
        return '待揽收';
      case LogisticsStatus.picked:
        return '已装车';
      case LogisticsStatus.inTransit:
        return '在途';
      case LogisticsStatus.delayed:
        return '延误';
      case LogisticsStatus.arrived:
        return '已到达';
    }
  }
}

enum TodayKind { customer, buyLead, stock, approval, delivery, logistics }

class TodayTask {
  final String id;
  final TodayKind kind;
  final String title;
  final String reason;
  final String route;

  const TodayTask({
    required this.id,
    required this.kind,
    required this.title,
    required this.reason,
    required this.route,
  });
}
