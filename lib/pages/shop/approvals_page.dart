import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/mock_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MockStore.to;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('让价审批'), backgroundColor: Colors.white, foregroundColor: kInk, elevation: 0),
      body: Obx(() {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: store.approvals.length,
          itemBuilder: (_, i) {
            final a = store.approvals[i];
            return SectionCard(
              title: a.carTitle,
              subtitle: '申请 ${a.askPrice}万 · 底价 ${a.floor}万\n${a.reason}\n'
                  '状态：${_status(a.status)}${a.decisionNote == null ? '' : ' · ${a.decisionNote}'}',
              child: a.status == ApprovalStatus.pending
                  ? Row(
                      children: [
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: kAccent),
                          onPressed: () {
                            store.decideApproval(a.id, true, '可以按此价谈');
                            toast(context, '已通过。销售话术可用 ${a.askPrice} 万。');
                          },
                          child: const Text('通过'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () {
                            store.decideApproval(a.id, false, '不低于底价');
                            toast(context, '已驳回。话术仍不得使用该价。');
                          },
                          child: const Text('驳回'),
                        ),
                      ],
                    )
                  : null,
            );
          },
        );
      }),
    );
  }

  String _status(ApprovalStatus s) {
    switch (s) {
      case ApprovalStatus.pending:
        return '待审批';
      case ApprovalStatus.approved:
        return '已通过';
      case ApprovalStatus.rejected:
        return '已驳回';
    }
  }
}
