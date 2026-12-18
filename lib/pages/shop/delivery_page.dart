import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../widgets/common.dart';

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('交车清单'), backgroundColor: Colors.white, foregroundColor: kInk, elevation: 0),
      body: Obx(() {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: store.deliveries.map((o) {
            return SectionCard(
              title: '${o.carTitle} · ${o.customerName}',
              subtitle: '交车日 ${_fmt(o.deliverAt)} · 还差 ${o.missing} 项',
              child: Column(
                children: o.items.map((item) {
                  final missing = !item.done;
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: item.done,
                    activeColor: kAccent,
                    title: Text(
                      item.label,
                      style: TextStyle(
                        color: missing ? const Color(0xFFB45309) : kInk,
                        fontWeight: missing ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    onChanged: (_) => store.toggleDelivery(o.id, item.key),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  String _fmt(DateTime d) => '${d.month}-${d.day}';
}
