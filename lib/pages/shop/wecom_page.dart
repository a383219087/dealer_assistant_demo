import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../widgets/common.dart';

class WecomPage extends StatelessWidget {
  const WecomPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('企业微信'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: Obx(() {
        final leads = store.wecomLeads;
        final pending = leads.where((e) => !e.imported).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            SectionCard(
              title: '待整理 $pending 条',
              subtitle: '演示数据：企微客户档案，以及私聊、群聊里还没入档的买车线索。整理后进入客户跟进。',
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kAccent),
                  onPressed: pending == 0
                      ? null
                      : () {
                          final added = store.importWecom();
                          toast(context, '已整理 ${added.length} 条进客户跟进');
                        },
                  child: Text(pending == 0 ? '已全部入档' : '整理进客户跟进'),
                ),
              ),
            ),
            const Text('企微客户', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...leads.where((e) => e.kind == '企微客户').map((e) => _tile(e.imported, e.name, e.lastMessage, e.intentCar, e.budget)),
            const SizedBox(height: 8),
            const Text('聊天线索', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...leads.where((e) => e.kind == '聊天线索').map((e) => _tile(e.imported, e.name, e.lastMessage, e.intentCar, e.budget)),
          ],
        );
      }),
    );
  }

  Widget _tile(bool imported, String name, String message, String car, double budget) {
    return SectionCard(
      title: name,
      subtitle: '$message\n意向 $car · 预算 $budget万',
      trailing: Text(imported ? '已入档' : '待整理', style: TextStyle(color: imported ? kMuted : kAccent, fontWeight: FontWeight.w700)),
    );
  }
}
