import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'shop/cost_card_page.dart';
import 'shop/logistics_page.dart';

class CarDetailPage extends StatelessWidget {
  final String carId;
  const CarDetailPage({super.key, required this.carId});

  @override
  Widget build(BuildContext context) {
    final car = MockStore.to.carById(carId);
    if (car == null) {
      return const Scaffold(body: Center(child: Text('车源不存在')));
    }
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Text(car.title),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: '交易指数 ${car.index} · ${car.grade}',
            subtitle: '车况 ${car.conditionScore} / 记录 ${car.recordScore} / 性价比 ${car.valueScore} / 流通 ${car.flowScore}',
          ),
          SectionCard(
            title: '车况',
            subtitle: '结构件：${car.structure == '原版' ? '已核实原版' : '未见记录'}\n'
                '事故：${car.accident ? '记录冲突：是' : '已核实：否'}\n漆面：${car.paint}',
          ),
          SectionCard(
            title: '记录',
            subtitle: '检测：${car.detectValid ? '有效' : '缺失'}\n'
                '4S：${car.maintainText.isEmpty ? (car.maintainValid ? '有效' : '需重新查询') : car.maintainText}\n'
                '出险：${car.claimText.isEmpty ? (car.claimValid ? '已核实' : '未见记录') : car.claimText}',
          ),
          SectionCard(
            title: '性价比',
            subtitle: '报价 ${car.price}万，3日行情 ${(car.market == 0 ? car.price : car.market)}万。底价 ${car.floor}万仅店内可见。',
          ),
          SectionCard(
            title: '怎么讲',
            subtitle: car.shareCopy,
          ),
          SectionCard(
            title: '客户说别家更便宜',
            subtitle: '这台报价对照的是同款 3 日行情，不是口头一口价。底价不在这段话里。',
          ),
          SectionCard(
            title: '客户问事故和里程',
            subtitle: '${car.claimText.isEmpty ? '出险按报告状态说明' : car.claimText}。维保：${car.maintainText.isEmpty ? '按有效/过期状态说明' : car.maintainText}。',
          ),
          if (MockStore.to.shipmentForCar(car.id) != null)
            SectionCard(
              title: '物流 ${MockStore.to.shipmentForCar(car.id)!.statusLabel}',
              subtitle:
                  '${MockStore.to.shipmentForCar(car.id)!.fromCity} → ${MockStore.to.shipmentForCar(car.id)!.toCity} · 现停 ${MockStore.to.shipmentForCar(car.id)!.currentPlace}',
              trailing: const Icon(Icons.local_shipping_outlined, color: kAccent),
              onTap: () => Get.to(() => LogisticsPage(focusId: MockStore.to.shipmentForCar(car.id)!.id)),
            ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: car.shareCopy));
              if (context.mounted) toast(context, '分享文案已复制，未写入底价');
            },
            child: const Text('复制分享文案'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _askDiscount(context, car),
            child: const Text('申请低于底价的让价'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Get.to(() => CostCardPage(focusId: car.series.contains('GLE') ? 'cost-gle' : null)),
            child: const Text('打开相关成本卡'),
          ),
        ],
      ),
    );
  }

  void _askDiscount(BuildContext context, Vehicle car) {
    final ask = car.floor - 0.3;
    MockStore.to.approvals.insert(
      0,
      PriceApproval(
        id: 'a-${DateTime.now().millisecondsSinceEpoch}',
        carId: car.id,
        carTitle: car.title,
        askPrice: double.parse(ask.toStringAsFixed(1)),
        floor: car.floor,
        reason: '详情页发起：客户压价',
      ),
    );
    toast(context, '已提交店长审批。通过前，话术不用 ${ask.toStringAsFixed(1)} 万这个价。');
  }
}
