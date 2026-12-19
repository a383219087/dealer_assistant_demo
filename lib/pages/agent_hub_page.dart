import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/agent_engine.dart';
import '../widgets/common.dart';
import 'agent_chat_page.dart';

/// 保留专项入口；主路径已改为底部「AI 聊天」直进对话。
class AgentHubPage extends StatelessWidget {
  const AgentHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('专项能力'),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: '直接跟 AI 聊',
            subtitle: '统一聊天：说一句话就开始干活。',
            trailing: const Icon(Icons.chat_bubble_rounded, color: kAccent),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.chat)),
          ),
          const SizedBox(height: 8),
          const Text('或从专项进入', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SectionCard(
            title: '一句话发车',
            subtitle: '说车况、传行驶证、给三天行情、可选检测后再发布。',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.publish)),
          ),
          SectionCard(
            title: '一句话找车',
            subtitle: '三类推荐；不要事故则排除；可发求购、收购、批发。',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.find)),
          ),
          SectionCard(
            title: '记收购线索',
            subtitle: '心理价、看车时间记下来，到点提醒。',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.buyLead)),
          ),
          SectionCard(
            title: '问最高可收价',
            subtitle: '零售减整备、资金、毛利和风险，另给批发退路。',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.costAsk)),
          ),
          SectionCard(
            title: '查物流 / 约板车',
            subtitle: '在途汇总、延误说明，外地车可预约板车。',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Get.to(() => const AgentChatPage(mode: AgentMode.logistics)),
          ),
        ],
      ),
    );
  }
}
