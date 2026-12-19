import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'car_detail_page.dart';
import 'shop/logistics_page.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('本店车源'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: Obx(() {
        store.vehicles.length;
        store.customers.length;
        store.shipments.length;
        final cars = store.shopCars;
        final inbound = store.shipments.where((s) => s.kind == LogisticsKind.inbound && s.isActive).toList();
        return PageContent(
          maxWidth: 880,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final grid = constraints.maxWidth >= 640;
              final banner = inbound.isEmpty
                  ? null
                  : SectionCard(
                      title: '有 ${inbound.length} 台收购车在路上',
                      subtitle: inbound.map((s) => '${s.carTitle} · ${s.statusLabel} · ${s.currentPlace}').join('\n'),
                      trailing: const Icon(Icons.local_shipping_outlined, color: kAccent),
                      onTap: () => Get.to(() => const LogisticsPage()),
                    );
              if (!grid) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cars.length + (banner == null ? 0 : 1),
                  itemBuilder: (_, i) {
                    if (banner != null && i == 0) return banner;
                    return _carCard(store, cars[banner == null ? i : i - 1]);
                  },
                );
              }
              return CustomScrollView(
                slivers: [
                  if (banner != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      sliver: SliverToBoxAdapter(child: banner),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.55,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _carCard(store, cars[i], compact: true),
                        childCount: cars.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }

  Widget _carCard(MockStore store, Vehicle car, {bool compact = false}) {
    final matched = store.matchesFor(car);
    return SectionCard(
      title: car.title,
      subtitle: '报价 ${car.price}万 · 底价 ${car.floor}万 · 库龄 ${car.stockDays}天 · 指数 ${car.index}',
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Get.to(() => CarDetailPage(carId: car.id)),
      child: matched.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('意向客户', style: TextStyle(fontWeight: FontWeight.w700, color: kAccent)),
                const SizedBox(height: 4),
                ...matched.take(compact ? 2 : matched.length).map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '${c.name} · ${c.source} · 预算${c.budget}万 · ${c.buyTime}',
                          style: const TextStyle(color: kInk, height: 1.35, fontSize: 13),
                        ),
                      ),
                    ),
              ],
            ),
    );
  }
}
