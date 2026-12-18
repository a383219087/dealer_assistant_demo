import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/watch_prefs_store.dart';
import '../widgets/common.dart';
import 'car_detail_page.dart';

class WatchCarsPage extends StatelessWidget {
  final String bucket; // match | value | near
  const WatchCarsPage({super.key, required this.bucket});

  String get title {
    switch (bucket) {
      case 'value':
        return '性价比最高';
      case 'near':
        return '距离最近';
      default:
        return '匹配度最高';
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = WatchPrefsStore.to;
    final cars = store.ranked(bucket, limit: 30);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: cars.isEmpty
          ? const Center(child: Text('暂无符合关注条件的车源', style: TextStyle(color: kMuted)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cars.length,
              itemBuilder: (_, i) {
                final car = cars[i];
                final score = store.bestScore(car);
                return SectionCard(
                  title: car.title,
                  subtitle: '${car.city} · ${car.distanceKm.toStringAsFixed(0)}km · '
                      '报价 ${car.price}万 · 落地 ${car.landed.toStringAsFixed(2)}万\n'
                      '${car.accident ? '事故车' : '非事故'} · 匹配分 $score',
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => CarDetailPage(carId: car.id)),
                );
              },
            ),
    );
  }
}
