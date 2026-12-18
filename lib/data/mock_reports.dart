enum ReportKind { sales, inventoryIo, aging, margin }

enum ReportPeriodKind { currentMonth, lastMonth, custom }

class ReportPeriod {
  final ReportPeriodKind kind;
  final DateTime start;
  final DateTime end;

  const ReportPeriod({required this.kind, required this.start, required this.end});

  String get label {
    switch (kind) {
      case ReportPeriodKind.currentMonth:
        return '当月';
      case ReportPeriodKind.lastMonth:
        return '上月';
      case ReportPeriodKind.custom:
        return '${_md(start)}–${_md(end)}';
    }
  }

  static String _md(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

  static ReportPeriod currentMonth([DateTime? now]) {
    final n = now ?? DateTime.now();
    return ReportPeriod(
      kind: ReportPeriodKind.currentMonth,
      start: DateTime(n.year, n.month, 1),
      end: DateTime(n.year, n.month + 1, 0),
    );
  }

  static ReportPeriod lastMonth([DateTime? now]) {
    final n = now ?? DateTime.now();
    final firstThis = DateTime(n.year, n.month, 1);
    final lastEnd = firstThis.subtract(const Duration(days: 1));
    return ReportPeriod(
      kind: ReportPeriodKind.lastMonth,
      start: DateTime(lastEnd.year, lastEnd.month, 1),
      end: lastEnd,
    );
  }

  static ReportPeriod custom(DateTime start, DateTime end) =>
      ReportPeriod(kind: ReportPeriodKind.custom, start: start, end: end);
}

class ReportKpi {
  final String label;
  final String value;
  final double? mom;
  final double? yoy;

  const ReportKpi({required this.label, required this.value, this.mom, this.yoy});
}

class SeriesPoint {
  final String label;
  final double value;
  const SeriesPoint(this.label, this.value);
}

class SliceItem {
  final String label;
  final double value;
  const SliceItem(this.label, this.value);
}

class ReportRow {
  final String title;
  final String subtitle;
  const ReportRow(this.title, this.subtitle);
}

class ReportBundle {
  final ReportKind kind;
  final String title;
  final String aiSummary;
  final List<ReportKpi> kpis;
  final List<SeriesPoint> lineA;
  final List<SeriesPoint>? lineB;
  final String lineAName;
  final String? lineBName;
  final List<SliceItem> pie;
  final String pieTitle;
  final List<SeriesPoint>? bars;
  final String? barTitle;
  final List<ReportRow> rows;

  const ReportBundle({
    required this.kind,
    required this.title,
    required this.aiSummary,
    required this.kpis,
    required this.lineA,
    this.lineB,
    required this.lineAName,
    this.lineBName,
    required this.pie,
    required this.pieTitle,
    this.bars,
    this.barTitle,
    required this.rows,
  });
}

class MockReports {
  static List<ReportBundle> forPeriod(ReportPeriod period) {
    switch (period.kind) {
      case ReportPeriodKind.currentMonth:
        return _current;
      case ReportPeriodKind.lastMonth:
        return _last;
      case ReportPeriodKind.custom:
        return _custom;
    }
  }

  static ReportBundle bundle(ReportPeriod period, ReportKind kind) =>
      forPeriod(period).firstWhere((e) => e.kind == kind);

  static const _current = [
    ReportBundle(
      kind: ReportKind.sales,
      title: '月销售报表',
      aiSummary:
          '本月成交 18 台、成交额 291.6 万，环比 +12.5%，同比 +8.2%；均价 16.2 万。门店零售占六成，王销售贡献最大。建议把周末看车客户在 48 小时内回访完。',
      kpis: [
        ReportKpi(label: '成交台次', value: '18', mom: 12.5, yoy: 8.2),
        ReportKpi(label: '成交额', value: '291.6万', mom: 10.1, yoy: 6.4),
        ReportKpi(label: '均价', value: '16.2万', mom: -2.1, yoy: -1.5),
        ReportKpi(label: '成交周期', value: '9.4天', mom: -8.0, yoy: -5.2),
      ],
      lineA: [
        SeriesPoint('1周', 3),
        SeriesPoint('2周', 5),
        SeriesPoint('3周', 4),
        SeriesPoint('4周', 6),
      ],
      lineAName: '周成交台次',
      pie: [
        SliceItem('门店零售', 11),
        SliceItem('线上线索', 4),
        SliceItem('同行批发', 3),
      ],
      pieTitle: '渠道占比',
      rows: [
        ReportRow('王销售', '成交 7 台 · 113.4万'),
        ReportRow('李销售', '成交 6 台 · 98.2万'),
        ReportRow('陈销售', '成交 5 台 · 80.0万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.inventoryIo,
      title: '车辆进出库报表',
      aiSummary:
          '本月入库 22 台、出库 18 台，净增库存 +4；入库金额 286 万，环比 +6.8%，同比 +3.1%。出库以零售为主，批发 3 台清掉超龄车。建议下周少收 60 天以上同款。',
      kpis: [
        ReportKpi(label: '入库台次', value: '22', mom: 6.8, yoy: 3.1),
        ReportKpi(label: '出库台次', value: '18', mom: 12.5, yoy: 8.2),
        ReportKpi(label: '净增库存', value: '+4', mom: -20.0, yoy: 0),
        ReportKpi(label: '出入库金额', value: '577万', mom: 5.4, yoy: 4.0),
      ],
      lineA: [
        SeriesPoint('1周', 6),
        SeriesPoint('2周', 5),
        SeriesPoint('3周', 7),
        SeriesPoint('4周', 4),
      ],
      lineB: [
        SeriesPoint('1周', 3),
        SeriesPoint('2周', 5),
        SeriesPoint('3周', 4),
        SeriesPoint('4周', 6),
      ],
      lineAName: '入库',
      lineBName: '出库',
      pie: [
        SliceItem('零售出库', 15),
        SliceItem('批发出库', 3),
      ],
      pieTitle: '出库类型',
      rows: [
        ReportRow('个人收车入库', '14 台 · 168万'),
        ReportRow('拍卖/置换入库', '8 台 · 118万'),
        ReportRow('零售出库', '15 台 · 243万'),
        ReportRow('批发出库', '3 台 · 48万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.aging,
      title: '库存周转与库龄',
      aiSummary:
          '期末在库 46 台，平均库龄 28 天，月周转率 19.6%，环比 +1.8pt，同比 +2.1pt，处于健康区间。超 60 天仍有 5 台，资金占用约 78 万，建议优先批发或让价审批。',
      kpis: [
        ReportKpi(label: '期末库存', value: '46台', mom: 9.5, yoy: 4.5),
        ReportKpi(label: '平均库龄', value: '28天', mom: -6.7, yoy: -10.0),
        ReportKpi(label: '月周转率', value: '19.6%', mom: 10.1, yoy: 12.0),
        ReportKpi(label: '资金占用', value: '612万', mom: 4.2, yoy: 2.8),
      ],
      lineA: [
        SeriesPoint('9月', 16.2),
        SeriesPoint('10月', 17.5),
        SeriesPoint('11月', 17.8),
        SeriesPoint('12月', 19.6),
      ],
      lineAName: '月周转率%',
      pie: [],
      pieTitle: '',
      bars: [
        SeriesPoint('0–15天', 14),
        SeriesPoint('15–30天', 16),
        SeriesPoint('30–60天', 11),
        SeriesPoint('60天+', 5),
      ],
      barTitle: '库龄分档（台）',
      rows: [
        ReportRow('帕萨特 2019', '库龄 46 天 · 报价 9.8万'),
        ReportRow('凯美瑞 2020', '库龄 46 天 · 报价 12.5万'),
        ReportRow('汉 EV 2022', '库龄 62 天 · 报价 14.8万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.margin,
      title: '单车毛利报表',
      aiSummary:
          '本月毛利合计 41.2 万，平均毛利率 14.1%，环比 +0.9pt，同比 +1.2pt。GLE 与凯美瑞贡献过半毛利；事故车与超龄车拖累约 2.1 万。建议收车严控整备预算。',
      kpis: [
        ReportKpi(label: '毛利总额', value: '41.2万', mom: 15.2, yoy: 11.0),
        ReportKpi(label: '平均毛利率', value: '14.1%', mom: 6.8, yoy: 9.3),
        ReportKpi(label: '单车均毛利', value: '2.29万', mom: 2.4, yoy: 3.1),
        ReportKpi(label: '亏损车', value: '1台', mom: -50.0, yoy: -33.0),
      ],
      lineA: [
        SeriesPoint('1周', 8.2),
        SeriesPoint('2周', 11.5),
        SeriesPoint('3周', 9.1),
        SeriesPoint('4周', 12.4),
      ],
      lineAName: '周毛利（万）',
      pie: [
        SliceItem('零售毛利', 34.6),
        SliceItem('批发毛利', 4.1),
        SliceItem('金融/保险返佣', 2.5),
      ],
      pieTitle: '毛利结构',
      bars: [
        SeriesPoint('GLE', 12.8),
        SeriesPoint('凯美瑞', 8.6),
        SeriesPoint('汉EV', 6.4),
        SeriesPoint('帕萨特', 4.2),
        SeriesPoint('其他', 9.2),
      ],
      barTitle: '车型毛利排行（万）',
      rows: [
        ReportRow('2021 奔驰GLE', '毛利 3.6万 · 毛利率 11.0%'),
        ReportRow('2020 凯美瑞', '毛利 1.8万 · 毛利率 14.4%'),
        ReportRow('2019 帕萨特', '毛利 -0.4万 · 让价清库'),
      ],
    ),
  ];

  static const _last = [
    ReportBundle(
      kind: ReportKind.sales,
      title: '月销售报表',
      aiSummary:
          '上月成交 16 台、成交额 264.8 万，环比 -3.0%，同比 +5.1%；均价 16.55 万。线上下单偏少，批发撑住了台次。复盘时重点看周末到店未成交客户。',
      kpis: [
        ReportKpi(label: '成交台次', value: '16', mom: -3.0, yoy: 5.1),
        ReportKpi(label: '成交额', value: '264.8万', mom: -1.2, yoy: 4.0),
        ReportKpi(label: '均价', value: '16.55万', mom: 1.8, yoy: 0.6),
        ReportKpi(label: '成交周期', value: '10.2天', mom: 4.1, yoy: -2.0),
      ],
      lineA: [
        SeriesPoint('1周', 4),
        SeriesPoint('2周', 3),
        SeriesPoint('3周', 5),
        SeriesPoint('4周', 4),
      ],
      lineAName: '周成交台次',
      pie: [
        SliceItem('门店零售', 9),
        SliceItem('线上线索', 3),
        SliceItem('同行批发', 4),
      ],
      pieTitle: '渠道占比',
      rows: [
        ReportRow('王销售', '成交 6 台 · 99.0万'),
        ReportRow('李销售', '成交 5 台 · 86.5万'),
        ReportRow('陈销售', '成交 5 台 · 79.3万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.inventoryIo,
      title: '车辆进出库报表',
      aiSummary:
          '上月入库 20 台、出库 16 台，净增 +4；入库金额 268 万，环比 -2.5%，同比 +1.0%。批发出库偏多，零售节奏偏慢。',
      kpis: [
        ReportKpi(label: '入库台次', value: '20', mom: -2.5, yoy: 1.0),
        ReportKpi(label: '出库台次', value: '16', mom: -3.0, yoy: 5.1),
        ReportKpi(label: '净增库存', value: '+4', mom: 0, yoy: 33.0),
        ReportKpi(label: '出入库金额', value: '548万', mom: -1.8, yoy: 2.2),
      ],
      lineA: [
        SeriesPoint('1周', 5),
        SeriesPoint('2周', 6),
        SeriesPoint('3周', 4),
        SeriesPoint('4周', 5),
      ],
      lineB: [
        SeriesPoint('1周', 4),
        SeriesPoint('2周', 3),
        SeriesPoint('3周', 5),
        SeriesPoint('4周', 4),
      ],
      lineAName: '入库',
      lineBName: '出库',
      pie: [
        SliceItem('零售出库', 12),
        SliceItem('批发出库', 4),
      ],
      pieTitle: '出库类型',
      rows: [
        ReportRow('个人收车入库', '12 台 · 152万'),
        ReportRow('拍卖/置换入库', '8 台 · 116万'),
        ReportRow('零售出库', '12 台 · 210万'),
        ReportRow('批发出库', '4 台 · 55万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.aging,
      title: '库存周转与库龄',
      aiSummary:
          '上月末在库 42 台，平均库龄 30 天，月周转率 17.8%，环比持平，同比 +0.8pt。超 60 天 6 台，资金占用偏高。',
      kpis: [
        ReportKpi(label: '期末库存', value: '42台', mom: 2.4, yoy: 5.0),
        ReportKpi(label: '平均库龄', value: '30天', mom: 0, yoy: -6.3),
        ReportKpi(label: '月周转率', value: '17.8%', mom: 0, yoy: 4.7),
        ReportKpi(label: '资金占用', value: '588万', mom: 1.5, yoy: 3.2),
      ],
      lineA: [
        SeriesPoint('8月', 15.8),
        SeriesPoint('9月', 16.2),
        SeriesPoint('10月', 17.5),
        SeriesPoint('11月', 17.8),
      ],
      lineAName: '月周转率%',
      pie: [],
      pieTitle: '',
      bars: [
        SeriesPoint('0–15天', 12),
        SeriesPoint('15–30天', 14),
        SeriesPoint('30–60天', 10),
        SeriesPoint('60天+', 6),
      ],
      barTitle: '库龄分档（台）',
      rows: [
        ReportRow('帕萨特 2019', '库龄 52 天 · 报价 9.8万'),
        ReportRow('汉 EV 2022', '库龄 71 天 · 报价 14.8万'),
        ReportRow('凯美瑞 2020', '库龄 39 天 · 报价 12.5万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.margin,
      title: '单车毛利报表',
      aiSummary:
          '上月毛利合计 35.8 万，平均毛利率 13.5%，环比 -0.4pt，同比 +0.6pt。批发占比抬升拉低了整体毛利率。',
      kpis: [
        ReportKpi(label: '毛利总额', value: '35.8万', mom: -3.2, yoy: 5.5),
        ReportKpi(label: '平均毛利率', value: '13.5%', mom: -2.9, yoy: 4.7),
        ReportKpi(label: '单车均毛利', value: '2.24万', mom: -0.9, yoy: 1.8),
        ReportKpi(label: '亏损车', value: '2台', mom: 100.0, yoy: 0),
      ],
      lineA: [
        SeriesPoint('1周', 7.5),
        SeriesPoint('2周', 9.0),
        SeriesPoint('3周', 10.2),
        SeriesPoint('4周', 9.1),
      ],
      lineAName: '周毛利（万）',
      pie: [
        SliceItem('零售毛利', 28.4),
        SliceItem('批发毛利', 5.2),
        SliceItem('金融/保险返佣', 2.2),
      ],
      pieTitle: '毛利结构',
      bars: [
        SeriesPoint('GLE', 10.5),
        SeriesPoint('凯美瑞', 7.8),
        SeriesPoint('汉EV', 5.1),
        SeriesPoint('帕萨特', 3.6),
        SeriesPoint('其他', 8.8),
      ],
      barTitle: '车型毛利排行（万）',
      rows: [
        ReportRow('2021 奔驰GLE', '毛利 3.1万 · 毛利率 9.8%'),
        ReportRow('2020 凯美瑞', '毛利 1.6万 · 毛利率 13.0%'),
        ReportRow('事故车清库', '毛利 -0.9万 · 两台'),
      ],
    ),
  ];

  static const _custom = [
    ReportBundle(
      kind: ReportKind.sales,
      title: '月销售报表',
      aiSummary:
          '所选区间成交 11 台、成交额 176.0 万，较上一段环比 +4.8%，同比 +2.0%。均价 16.0 万，节奏偏稳，适合拿来对标促销周效果。',
      kpis: [
        ReportKpi(label: '成交台次', value: '11', mom: 4.8, yoy: 2.0),
        ReportKpi(label: '成交额', value: '176.0万', mom: 3.5, yoy: 1.2),
        ReportKpi(label: '均价', value: '16.0万', mom: -1.2, yoy: -0.8),
        ReportKpi(label: '成交周期', value: '8.8天', mom: -5.0, yoy: -4.1),
      ],
      lineA: [
        SeriesPoint('段1', 2),
        SeriesPoint('段2', 3),
        SeriesPoint('段3', 3),
        SeriesPoint('段4', 3),
      ],
      lineAName: '分段成交',
      pie: [
        SliceItem('门店零售', 7),
        SliceItem('线上线索', 2),
        SliceItem('同行批发', 2),
      ],
      pieTitle: '渠道占比',
      rows: [
        ReportRow('王销售', '成交 4 台 · 68万'),
        ReportRow('李销售', '成交 4 台 · 62万'),
        ReportRow('陈销售', '成交 3 台 · 46万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.inventoryIo,
      title: '车辆进出库报表',
      aiSummary:
          '所选区间入库 13 台、出库 11 台，净增 +2；出入库金额合计 338 万，环比 +2.1%，同比持平。',
      kpis: [
        ReportKpi(label: '入库台次', value: '13', mom: 2.1, yoy: 0),
        ReportKpi(label: '出库台次', value: '11', mom: 4.8, yoy: 2.0),
        ReportKpi(label: '净增库存', value: '+2', mom: -33.0, yoy: 0),
        ReportKpi(label: '出入库金额', value: '338万', mom: 1.6, yoy: 0.5),
      ],
      lineA: [
        SeriesPoint('段1', 4),
        SeriesPoint('段2', 3),
        SeriesPoint('段3', 3),
        SeriesPoint('段4', 3),
      ],
      lineB: [
        SeriesPoint('段1', 2),
        SeriesPoint('段2', 3),
        SeriesPoint('段3', 3),
        SeriesPoint('段4', 3),
      ],
      lineAName: '入库',
      lineBName: '出库',
      pie: [
        SliceItem('零售出库', 9),
        SliceItem('批发出库', 2),
      ],
      pieTitle: '出库类型',
      rows: [
        ReportRow('个人收车入库', '8 台 · 96万'),
        ReportRow('拍卖/置换入库', '5 台 · 72万'),
        ReportRow('零售出库', '9 台 · 148万'),
        ReportRow('批发出库', '2 台 · 22万'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.aging,
      title: '库存周转与库龄',
      aiSummary:
          '区间末在库约 44 台，平均库龄 29 天，折算周转率 18.5%，环比 +0.5pt。超 60 天 5 台，与当月结构接近。',
      kpis: [
        ReportKpi(label: '期末库存', value: '44台', mom: 4.8, yoy: 2.3),
        ReportKpi(label: '平均库龄', value: '29天', mom: -3.3, yoy: -6.5),
        ReportKpi(label: '周转率', value: '18.5%', mom: 2.8, yoy: 5.1),
        ReportKpi(label: '资金占用', value: '598万', mom: 1.7, yoy: 2.0),
      ],
      lineA: [
        SeriesPoint('段1', 17.2),
        SeriesPoint('段2', 17.9),
        SeriesPoint('段3', 18.1),
        SeriesPoint('段4', 18.5),
      ],
      lineAName: '周转率%',
      pie: [],
      pieTitle: '',
      bars: [
        SeriesPoint('0–15天', 13),
        SeriesPoint('15–30天', 15),
        SeriesPoint('30–60天', 11),
        SeriesPoint('60天+', 5),
      ],
      barTitle: '库龄分档（台）',
      rows: [
        ReportRow('帕萨特 2019', '库龄 48 天'),
        ReportRow('凯美瑞 2020', '库龄 42 天'),
        ReportRow('汉 EV 2022', '库龄 65 天'),
      ],
    ),
    ReportBundle(
      kind: ReportKind.margin,
      title: '单车毛利报表',
      aiSummary:
          '所选区间毛利合计 24.6 万，平均毛利率 14.0%，环比 +0.3pt，同比 +0.9pt。高毛利仍集中在 GLE 与凯美瑞。',
      kpis: [
        ReportKpi(label: '毛利总额', value: '24.6万', mom: 5.1, yoy: 6.0),
        ReportKpi(label: '平均毛利率', value: '14.0%', mom: 2.2, yoy: 6.9),
        ReportKpi(label: '单车均毛利', value: '2.24万', mom: 0.5, yoy: 2.0),
        ReportKpi(label: '亏损车', value: '0台', mom: -100.0, yoy: -100.0),
      ],
      lineA: [
        SeriesPoint('段1', 5.2),
        SeriesPoint('段2', 6.8),
        SeriesPoint('段3', 6.1),
        SeriesPoint('段4', 6.5),
      ],
      lineAName: '分段毛利（万）',
      pie: [
        SliceItem('零售毛利', 20.8),
        SliceItem('批发毛利', 2.3),
        SliceItem('金融/保险返佣', 1.5),
      ],
      pieTitle: '毛利结构',
      bars: [
        SeriesPoint('GLE', 7.6),
        SeriesPoint('凯美瑞', 5.2),
        SeriesPoint('汉EV', 3.8),
        SeriesPoint('帕萨特', 2.4),
        SeriesPoint('其他', 5.6),
      ],
      barTitle: '车型毛利排行（万）',
      rows: [
        ReportRow('2021 奔驰GLE', '毛利 2.4万'),
        ReportRow('2020 凯美瑞', '毛利 1.5万'),
        ReportRow('汉 EV', '毛利 1.2万'),
      ],
    ),
  ];
}
