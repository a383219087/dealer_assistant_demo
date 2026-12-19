import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/common.dart';
import 'approvals_page.dart';
import 'buy_leads_page.dart';
import 'cost_card_page.dart';
import 'customers_page.dart';
import 'delivery_page.dart';
import 'logistics_page.dart';
import 'reports_page.dart';

class ShopHubPage extends StatelessWidget {
  const ShopHubPage({super.key});

  static const _items = <_ShopTile>[
    _ShopTile('经营报表', '销售 / 进出库 / 库龄 / 毛利', Icons.insights_outlined, _ShopRoute.reports),
    _ShopTile('客户跟进', '一句话新增 · 企微整理', Icons.people_outline, _ShopRoute.customers),
    _ShopTile('收购线索', '关注条件 · 三类车源', Icons.handshake_outlined, _ShopRoute.buyLeads),
    _ShopTile('交车清单', '证件手续缺项高亮', Icons.checklist_outlined, _ShopRoute.delivery),
    _ShopTile('物流追踪', '板车在途 · 延误提醒', Icons.local_shipping_outlined, _ShopRoute.logistics),
    _ShopTile('让价审批', '低于底价需店长确认', Icons.gavel_outlined, _ShopRoute.approvals),
    _ShopTile('单车成本卡', '最高可收价与批发退路', Icons.calculate_outlined, _ShopRoute.cost),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('管店'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: PageContent(
        maxWidth: 880,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 560;
            final cross = wide ? 3 : 2;
            return CustomScrollView(
              slivers: [
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('收费能力', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                        SizedBox(height: 4),
                        Text('客户、交车、物流、审批、收购成本、经营报表。演示默认店长已登录。', style: TextStyle(color: kMuted, height: 1.35)),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cross,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: wide ? 1.15 : 1.05,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final item = _items[i];
                        return _ShopGridCard(
                          title: item.title,
                          subtitle: item.subtitle,
                          icon: item.icon,
                          onTap: () => _open(item.route),
                        );
                      },
                      childCount: _items.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _open(_ShopRoute route) {
    switch (route) {
      case _ShopRoute.reports:
        Get.to(() => const ReportsPage());
        break;
      case _ShopRoute.customers:
        Get.to(() => const CustomersPage());
        break;
      case _ShopRoute.buyLeads:
        Get.to(() => const BuyLeadsPage());
        break;
      case _ShopRoute.delivery:
        Get.to(() => const DeliveryPage());
        break;
      case _ShopRoute.logistics:
        Get.to(() => const LogisticsPage());
        break;
      case _ShopRoute.approvals:
        Get.to(() => const ApprovalsPage());
        break;
      case _ShopRoute.cost:
        Get.to(() => const CostCardPage());
        break;
    }
  }
}

enum _ShopRoute { reports, customers, buyLeads, delivery, logistics, approvals, cost }

class _ShopTile {
  final String title;
  final String subtitle;
  final IconData icon;
  final _ShopRoute route;
  const _ShopTile(this.title, this.subtitle, this.icon, this.route);
}

class _ShopGridCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ShopGridCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: kAccent),
              ),
              const Spacer(),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kInk)),
              const SizedBox(height: 4),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.35, color: kMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
