import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../data/watch_prefs_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../car_detail_page.dart';
import '../watch_cars_page.dart';
import 'cost_card_page.dart';

class BuyLeadsPage extends StatelessWidget {
  const BuyLeadsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    final watches = WatchPrefsStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('收购线索'), backgroundColor: Colors.white, foregroundColor: kInk, elevation: 0),
      body: Obx(() {
        store.vehicles.length;
        final leads = store.buyLeads;
        final prefs = watches.prefs;
        return PageContent(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('收购关注', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                TextButton.icon(
                  onPressed: () => _editPref(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('新增'),
                ),
              ],
            ),
            const Text('设置车型、年份等后，下方直接列出匹配车源，可增删改。', style: TextStyle(color: kMuted, fontSize: 13)),
            const SizedBox(height: 8),
            if (prefs.isEmpty)
              const SectionCard(title: '还没有关注条件', subtitle: '点右上角新增，例如 GLE · 2021年 · 非事故')
            else
              ...prefs.map(
                (p) => SectionCard(
                  title: p.series,
                  subtitle: p.summary,
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        _editPref(context, existing: p);
                      } else if (v == 'delete') {
                        await watches.remove(p.id);
                        if (context.mounted) toast(context, '已删除关注');
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('修改')),
                      PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                  onTap: () => _editPref(context, existing: p),
                ),
              ),
            if (prefs.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('关注车源', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 4),
              const Text('按关注条件汇总：匹配度 / 性价比 / 距离。', style: TextStyle(color: kMuted, fontSize: 13)),
              const SizedBox(height: 8),
              _WatchBucketBlock(
                title: '匹配度最高',
                bucket: 'match',
                cars: watches.ranked('match', limit: 3),
                scoreOf: watches.bestScore,
              ),
              _WatchBucketBlock(
                title: '性价比最高',
                bucket: 'value',
                cars: watches.ranked('value', limit: 3),
                scoreOf: watches.bestScore,
              ),
              _WatchBucketBlock(
                title: '距离最近',
                bucket: 'near',
                cars: watches.ranked('near', limit: 3),
                scoreOf: watches.bestScore,
              ),
            ],
            const SizedBox(height: 12),
            const Text('线索列表', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            ...leads.map(
              (b) => SectionCard(
                title: b.title,
                subtitle: '心理价 ${b.expectPrice}万 · ${b.city}\n'
                    '看车 ${_fmt(b.seeAt)} · 提醒 ${_fmt(b.nextRemind)}\n${b.note}',
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: () => Get.to(() => CostCardPage(focusId: b.linkedCostCarId)),
                    child: const Text('看最高可收价'),
                  ),
                ),
              ),
            ),
          ],
        ),
        );
      }),
    );
  }

  String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _editPref(BuildContext context, {WatchPreference? existing}) {
    final series = TextEditingController(text: existing?.series ?? '');
    final year = TextEditingController(text: existing?.year?.toString() ?? '');
    final maxPrice = TextEditingController(text: existing?.maxPrice?.toString() ?? '');
    final city = TextEditingController(text: existing?.city ?? '');
    var noAccident = existing?.noAccident ?? true;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (ctx, setLocal) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
            child: Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(existing == null ? '新增关注' : '修改关注', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      TextField(
                        controller: series,
                        decoration: const InputDecoration(labelText: '车型 / 车系', hintText: '如 GLE、凯美瑞'),
                      ),
                      TextField(
                        controller: year,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '年份（可空）', hintText: '如 2021'),
                      ),
                      TextField(
                        controller: maxPrice,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: '最高心理价（万，可空）'),
                      ),
                      TextField(
                        controller: city,
                        decoration: const InputDecoration(labelText: '优先城市（可空）', hintText: '如 杭州'),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('只要非事故'),
                        value: noAccident,
                        activeColor: kAccent,
                        onChanged: (v) => setLocal(() => noAccident = v),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: kAccent),
                          onPressed: () async {
                            final s = series.text.trim();
                            if (s.isEmpty) {
                              toast(ctx, '请填写车型');
                              return;
                            }
                            final item = WatchPreference(
                              id: existing?.id ?? 'w-${DateTime.now().millisecondsSinceEpoch}',
                              series: s,
                              year: int.tryParse(year.text.trim()),
                              maxPrice: double.tryParse(maxPrice.text.trim()),
                              city: city.text.trim().isEmpty ? null : city.text.trim(),
                              noAccident: noAccident,
                            );
                            await WatchPrefsStore.to.upsert(item);
                            Get.back();
                            if (context.mounted) toast(context, existing == null ? '已新增关注' : '已保存修改');
                          },
                          child: const Text('保存到本地'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }
}

class _WatchBucketBlock extends StatelessWidget {
  final String title;
  final String bucket;
  final List<Vehicle> cars;
  final int Function(Vehicle) scoreOf;

  const _WatchBucketBlock({
    required this.title,
    required this.bucket,
    required this.cars,
    required this.scoreOf,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      subtitle: cars.isEmpty ? '暂无符合关注条件的车' : null,
      trailing: TextButton(
        onPressed: () => Get.to(() => WatchCarsPage(bucket: bucket)),
        child: const Text('看更多'),
      ),
      child: cars.isEmpty
          ? null
          : Column(
              children: [
                for (final car in cars)
                  InkWell(
                    onTap: () => Get.to(() => CarDetailPage(carId: car.id)),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${car.title}\n${car.city} · ${car.distanceKm.toStringAsFixed(0)}km · ${car.price}万'
                              '${car.accident ? ' · 事故' : ''} · 匹配分 ${scoreOf(car)}',
                              style: const TextStyle(height: 1.35, fontSize: 13, color: kInk),
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 18, color: kMuted),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
