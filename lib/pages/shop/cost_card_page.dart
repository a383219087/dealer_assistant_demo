import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../widgets/common.dart';

class CostCardPage extends StatelessWidget {
  final String? focusId;
  const CostCardPage({super.key, this.focusId});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    final cards = focusId == null
        ? store.costCards.toList()
        : store.costCards.where((e) => e.id == focusId).toList();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('单车成本卡'), backgroundColor: Colors.white, foregroundColor: kInk, elevation: 0),
      body: Obx(() {
        // touch obs
        store.costCards.length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: cards.map((c) {
            return SectionCard(
              title: c.title,
              subtitle: '预计零售 ${c.retail}万\n'
                  '− 整备 ${c.prep}万\n'
                  '− 资金占用 ${c.holding}万\n'
                  '− 目标毛利 ${c.targetMargin}万\n'
                  '− 风险 ${c.risk}万\n'
                  '= 最高可收价 ${c.maxBuy.toStringAsFixed(2)}万\n'
                  '批发退路 ${c.wholesaleExit}万',
            );
          }).toList(),
        );
      }),
    );
  }
}
