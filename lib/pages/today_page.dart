import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'agent_chat_page.dart';
import 'car_detail_page.dart';
import 'shell_page.dart';
import 'shop/approvals_page.dart';
import 'shop/buy_leads_page.dart';
import 'shop/customers_page.dart';
import 'shop/delivery_page.dart';
import 'shop/logistics_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/brand/jcts-logo-icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                '金鱼塘 · 今日',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: Obx(() {
        store.shipments.length;
        final tasks = store.todayTasks();
        return PageContent(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _ChatEntryBanner(onTap: () {
              if (Get.isRegistered<ShellController>()) {
                Get.find<ShellController>().openChat();
              } else {
                openAgentChat();
              }
            }),
            const SizedBox(height: 16),
            const Text('角色过滤', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['全部', '销售', '收购', '店长'].map((role) {
                  return SoftChip(
                    label: role,
                    selected: store.roleFilter.value == role,
                    onTap: () => store.roleFilter.value = role,
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Text('待办 ${tasks.length} 项', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            if (tasks.isEmpty)
              const SectionCard(title: '今天没事干', subtitle: '客户、收购、库存、审批都清了。')
            else
              ...tasks.map((t) => SectionCard(
                    title: t.title,
                    subtitle: t.reason,
                    trailing: Icon(_icon(t.kind), color: kAccent, size: 20),
                    onTap: () => _open(t),
                  )),
            if (store.publishedNotes.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text('演示发布记录', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...store.publishedNotes.take(5).map((n) => SectionCard(title: n)),
            ],
          ],
        ),
        );
      }),
    );
  }

  IconData _icon(TodayKind kind) {
    switch (kind) {
      case TodayKind.customer:
        return Icons.person_outline;
      case TodayKind.buyLead:
        return Icons.handshake_outlined;
      case TodayKind.stock:
        return Icons.inventory_2_outlined;
      case TodayKind.approval:
        return Icons.gavel_outlined;
      case TodayKind.delivery:
        return Icons.checklist_outlined;
      case TodayKind.logistics:
        return Icons.local_shipping_outlined;
    }
  }

  void _open(TodayTask t) {
    if (t.route == 'customers') {
      Get.to(() => const CustomersPage());
    } else if (t.route == 'buyLeads') {
      Get.to(() => const BuyLeadsPage());
    } else if (t.route == 'approvals') {
      Get.to(() => const ApprovalsPage());
    } else if (t.route == 'delivery') {
      Get.to(() => const DeliveryPage());
    } else if (t.route.startsWith('logistics:')) {
      Get.to(() => LogisticsPage(focusId: t.route.substring(10)));
    } else if (t.route.startsWith('car:')) {
      Get.to(() => CarDetailPage(carId: t.route.substring(4)));
    }
  }
}

class _ChatEntryBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _ChatEntryBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kAccent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('跟 AI 助手聊天', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('发车 · 找车 · 物流 · 收购 · 收价，一句话让它干活', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.3)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
