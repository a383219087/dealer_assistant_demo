import 'package:flutter/material.dart';

import '../../data/mock_reports.dart';
import '../../widgets/common.dart';
import '../../widgets/report_charts.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  ReportPeriod _period = ReportPeriod.currentMonth();
  DateTimeRange? _customRange;

  static const _kinds = [
    ReportKind.sales,
    ReportKind.inventoryIo,
    ReportKind.aging,
    ReportKind.margin,
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _kinds.length, vsync: this);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  ReportBundle get _bundle => MockReports.bundle(_period, _kinds[_tabs.index]);

  @override
  Widget build(BuildContext context) {
    final bundle = _bundle;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('经营报表'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          labelColor: kAccent,
          unselectedLabelColor: kMuted,
          indicatorColor: kAccent,
          tabs: const [
            Tab(text: '月销售'),
            Tab(text: '进出库'),
            Tab(text: '库龄周转'),
            Tab(text: '单车毛利'),
          ],
        ),
      ),
      body: Column(
        children: [
          _periodBar(),
          Expanded(
            child: PageContent(
              maxWidth: 880,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _aiCard(bundle),
                  const SizedBox(height: 10),
                  _kpiRow(bundle.kpis),
                  const SizedBox(height: 10),
                  SectionCard(
                    title: '趋势',
                    child: ReportLineChart(
                      seriesA: bundle.lineA,
                      seriesB: bundle.lineB,
                      nameA: bundle.lineAName,
                      nameB: bundle.lineBName,
                    ),
                  ),
                  if (bundle.pie.isNotEmpty)
                    SectionCard(
                      title: bundle.pieTitle,
                      child: ReportPieChart(slices: bundle.pie, title: ''),
                    ),
                  if (bundle.bars != null && bundle.bars!.isNotEmpty)
                    SectionCard(
                      title: bundle.barTitle ?? '分布',
                      child: ReportBarChart(bars: bundle.bars!, title: ''),
                    ),
                  SectionCard(
                    title: '明细',
                    child: Column(
                      children: [
                        for (final row in bundle.rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(child: Text(row.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                                Text(row.subtitle, style: const TextStyle(color: kMuted, fontSize: 13)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodBar() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SoftChip(
                label: '当月',
                selected: _period.kind == ReportPeriodKind.currentMonth,
                onTap: () => setState(() {
                  _period = ReportPeriod.currentMonth();
                  _customRange = null;
                }),
              ),
              SoftChip(
                label: '上月',
                selected: _period.kind == ReportPeriodKind.lastMonth,
                onTap: () => setState(() {
                  _period = ReportPeriod.lastMonth();
                  _customRange = null;
                }),
              ),
              SoftChip(
                label: '自定义',
                selected: _period.kind == ReportPeriodKind.custom,
                onTap: _pickCustom,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '统计区间 ${_fmt(_period.start)} – ${_fmt(_period.end)}',
            style: const TextStyle(fontSize: 12, color: kMuted),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustom() async {
    final now = DateTime.now();
    final initial = _customRange ??
        DateTimeRange(
          start: now.subtract(const Duration(days: 13)),
          end: now,
        );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: initial,
      helpText: '选择报表区间',
    );
    if (picked == null) return;
    setState(() {
      _customRange = picked;
      _period = ReportPeriod.custom(picked.start, picked.end);
    });
  }

  Widget _aiCard(ReportBundle bundle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kAccent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: kAccent),
              SizedBox(width: 6),
              Text('AI 总结', style: TextStyle(fontWeight: FontWeight.w800, color: kAccent)),
            ],
          ),
          const SizedBox(height: 8),
          Text(bundle.aiSummary, style: const TextStyle(height: 1.45, color: kInk)),
        ],
      ),
    );
  }

  Widget _kpiRow(List<ReportKpi> kpis) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = ((constraints.maxWidth - 8) / 2).clamp(140.0, 320.0);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kpis.map((k) {
            return Container(
              width: w,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(k.label, style: const TextStyle(fontSize: 12, color: kMuted)),
                  const SizedBox(height: 4),
                  Text(k.value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    '环比 ${_pct(k.mom)} · 同比 ${_pct(k.yoy)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: (k.mom ?? 0) >= 0 ? const Color(0xFF2F6B4F) : const Color(0xFFB33A3A),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _pct(double? v) {
    if (v == null) return '—';
    final sign = v > 0 ? '+' : '';
    return '$sign${v.toStringAsFixed(1)}%';
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
