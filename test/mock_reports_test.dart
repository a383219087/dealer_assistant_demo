import 'package:dealer_assistant_demo/data/mock_reports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('三档时间各有四张报表，且含 AI 总结与环比同比', () {
    for (final period in [
      ReportPeriod.currentMonth(),
      ReportPeriod.lastMonth(),
      ReportPeriod.custom(DateTime(2026, 11, 1), DateTime(2026, 11, 14)),
    ]) {
      final list = MockReports.forPeriod(period);
      expect(list.length, 4);
      expect(list.map((e) => e.kind).toSet(), {
        ReportKind.sales,
        ReportKind.inventoryIo,
        ReportKind.aging,
        ReportKind.margin,
      });
      for (final b in list) {
        expect(b.aiSummary, isNotEmpty);
        expect(b.kpis, isNotEmpty);
        expect(b.kpis.first.mom, isNotNull);
        expect(b.lineA, isNotEmpty);
      }
    }
  });
}
