import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'car_detail_page.dart';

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
        final cars = store.shopCars;
        return PageContent(
          maxWidth: 880,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final grid = constraints.maxWidth >= 640;
              if (!grid) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cars.length,
                  itemBuilder: (_, i) => _carCard(store, cars[i]),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.55,
                ),
                itemCount: cars.length,
                itemBuilder: (_, i) => _carCard(store, cars[i], compact: true),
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
