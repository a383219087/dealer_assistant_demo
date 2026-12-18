import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../models/models.dart';
import '../../services/agent_engine.dart';
import '../../widgets/common.dart';
import '../agent_chat_page.dart';
import 'wecom_page.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('客户跟进'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: '整理企业微信',
            onPressed: () => Get.to(() => const WecomPage()),
            icon: const Icon(Icons.wechat),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('新增客户'),
      ),
      body: Obx(() {
        final list = [...store.customers]..sort((a, b) => a.nextContact.compareTo(b.nextContact));
        final pending = store.wecomPending;
        return PageContent(
          child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: list.length + 1,
          itemBuilder: (_, i) {
            if (i == 0) {
              return SectionCard(
                title: pending == 0 ? '企业微信已整理' : '企业微信还有 $pending 条',
                subtitle: '客户档案和聊天线索可以整理进这份跟进名单。',
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.to(() => const WecomPage()),
              );
            }
            final c = list[i - 1];
            final overdue = c.nextContact.isBefore(DateTime.now());
            return SectionCard(
              title: '${c.name} · ${c.intentCar}',
              subtitle: '${c.source} · 预算 ${c.budget}万 · ${c.buyTime} · ${c.tradeIn ? '有置换' : '无置换'}\n'
                  '下次联系：${_fmt(c.nextContact)}${overdue ? '（已到期）' : ''}\n${c.note}',
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kAccent),
                  onPressed: () {
                    store.markCustomerContacted(c.id);
                    toast(context, '已记为联系过，下次按${c.urgency == CustomerUrgency.urgent ? '1天' : '3天'}排');
                  },
                  child: const Text('标记已联系'),
                ),
              ),
            );
          },
        ),
        );
      }),
    );
  }

  String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _openAdd(BuildContext context) {
    final input = TextEditingController();
    Get.bottomSheet(
      Builder(
        builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('一句话新增客户', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('例如：陈先生，预算25万，想买汉，这周末，有置换', style: TextStyle(color: kMuted)),
                const SizedBox(height: 12),
                TextField(
                  controller: input,
                  autofocus: true,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: '说这位客户是谁、预算、想买什么',
                    filled: true,
                    fillColor: kBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: kAccent),
                        onPressed: () {
                          final text = input.text.trim();
                          if (text.isEmpty) return;
                          final customer = MockStore.to.addCustomerFromSentence(text);
                          Get.back();
                          toast(context, '已记下 ${customer.name}');
                        },
                        child: const Text('记入跟进'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        Get.back();
                        Get.to(() => const AgentChatPage(mode: AgentMode.chat));
                      },
                      child: const Text('去助手说'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      ),
      isScrollControlled: true,
    );
  }
}
