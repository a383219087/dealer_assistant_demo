import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../models/models.dart';
import '../../services/agent_engine.dart';
import '../../widgets/common.dart';
import '../agent_chat_page.dart';

class LogisticsPage extends StatefulWidget {
  final String? focusId;
  const LogisticsPage({super.key, this.focusId});

  @override
  State<LogisticsPage> createState() => _LogisticsPageState();
}

class _LogisticsPageState extends State<LogisticsPage> {
  String? _focusId;

  @override
  void initState() {
    super.initState();
    _focusId = widget.focusId;
  }

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('物流追踪'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => openAgentChat(preset: '现在有哪些车在路上'),
            child: const Text('问 AI'),
          ),
        ],
      ),
      body: Obx(() {
        final list = store.shipments.toList();
        return PageContent(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              SectionCard(
                title: '板车运单（演示）',
                subtitle: '收购入店、售出外地交车都在这里跟。AI 能汇总在途、解释延误、给外地车预约板车。轨迹是假数据。',
                trailing: const Icon(Icons.local_shipping_outlined, color: kAccent),
                onTap: () => openAgentChat(mode: AgentMode.logistics, preset: '现在有哪些车在路上'),
              ),
              if (list.isEmpty)
                const SectionCard(title: '暂无运单', subtitle: '找车成交后，可以说「给这台宁波 GLE 安排板车」。')
              else
                ...list.map((s) => _card(store, s)),
            ],
          ),
        );
      }),
    );
  }

  Widget _card(MockStore store, LogisticsShipment s) {
    final selected = _focusId == s.id;
    return SectionCard(
      title: '${s.carTitle} · ${s.statusLabel}',
      subtitle: '${s.kindLabel}  ${s.fromCity} → ${s.toCity}\n现停 ${s.currentPlace} · 运单 ${s.waybill} · 运费 ${s.fee}万',
      trailing: Icon(
        s.status == LogisticsStatus.delayed ? Icons.warning_amber_rounded : Icons.chevron_right,
        color: s.status == LogisticsStatus.delayed ? const Color(0xFFB45309) : kMuted,
      ),
      onTap: () => setState(() => _focusId = selected ? null : s.id),
      child: selected
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('承运 ${s.carrier} · 预计 ${_fmt(s.eta)}', style: const TextStyle(color: kMuted, fontSize: 13)),
                const SizedBox(height: 8),
                ...s.events.reversed.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4, right: 8),
                          child: Icon(Icons.circle, size: 8, color: kAccent),
                        ),
                        Expanded(
                          child: Text(
                            '${_fmt(e.at)}  ${e.place}\n${e.note}',
                            style: const TextStyle(height: 1.35, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    if (s.isActive)
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: kAccent),
                        onPressed: () {
                          store.advanceShipment(s.id);
                          toast(context, '已演示推进一站');
                        },
                        child: const Text('推进到下一站'),
                      ),
                    OutlinedButton(
                      onPressed: () => openAgentChat(preset: '${s.carTitle}物流到哪了'),
                      child: const Text('让 AI 说明这单'),
                    ),
                  ],
                ),
              ],
            )
          : null,
    );
  }

  String _fmt(DateTime d) =>
      '${d.month}-${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
