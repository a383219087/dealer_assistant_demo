import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/agent_engine.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'shell_page.dart';
import 'shop/logistics_page.dart';
import 'watch_cars_page.dart';

class AgentChatPage extends StatefulWidget {
  final AgentMode mode;
  final String? preset;
  final bool asTab;

  const AgentChatPage({
    super.key,
    required this.mode,
    this.preset,
    this.asTab = false,
  });

  @override
  State<AgentChatPage> createState() => _AgentChatPageState();
}

class _AgentChatPageState extends State<AgentChatPage> {
  late AgentSession session;
  final input = TextEditingController();
  final scroll = ScrollController();
  final focus = FocusNode();
  Worker? _tabWorker;

  @override
  void initState() {
    super.initState();
    _boot();
    if (widget.asTab && Get.isRegistered<ShellController>()) {
      _tabWorker = ever(Get.find<ShellController>().index, (int i) {
        if (i != 2 || widget.mode != AgentMode.chat) return;
        setState(() {
          session.emitWatchDigest(replacePrevious: true);
          _scrollBottom();
        });
      });
    }
  }

  void _boot() {
    session = AgentSession(widget.mode)..start();
    if (widget.preset != null) {
      session.user(widget.preset!);
    }
  }

  @override
  void dispose() {
    _tabWorker?.dispose();
    input.dispose();
    scroll.dispose();
    focus.dispose();
    super.dispose();
  }

  String get title {
    switch (session.mode) {
      case AgentMode.chat:
        return 'JCTS 助手';
      case AgentMode.publish:
        return '发车中';
      case AgentMode.find:
        return '找车中';
      case AgentMode.buyLead:
        return '收购线索';
      case AgentMode.costAsk:
        return '最高可收价';
      case AgentMode.logistics:
        return '物流追踪';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(
              session.mode == AgentMode.chat ? '直接说，我来办' : '进行中 · 可点新对话重置',
              style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
        automaticallyImplyLeading: !widget.asTab,
        actions: [
          TextButton.icon(
            onPressed: () => setState(_boot),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('新对话'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (session.mode == AgentMode.chat || session.lines.length <= 2) _quickBar(),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              itemCount: session.lines.length,
              itemBuilder: (_, i) => _bubble(session.lines[i]),
            ),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _quickBar() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: AgentSession.chatQuickActions.map((a) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                avatar: const Icon(Icons.bolt, size: 16, color: kAccent),
                label: Text(a.label, style: const TextStyle(fontSize: 13)),
                backgroundColor: kAccent.withValues(alpha: 0.08),
                side: BorderSide.none,
                onPressed: () => setState(() => session.action(a.id)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _composer() {
    return Material(
      elevation: 8,
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  focusNode: focus,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: '跟 AI 说：发车 / 找车 / 物流 / 收购 / 收价…',
                    filled: true,
                    fillColor: kBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  onSubmitted: _send,
                ),
              ),
              const SizedBox(width: 4),
              IconButton.filled(
                onPressed: () => _send(input.text),
                style: IconButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _send(String text) {
    session.user(text);
    input.clear();
    setState(() {});
    _scrollBottom();
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _onAction(AgentAction a) {
    if (a.id.startsWith('watch_more:')) {
      final bucket = a.id.substring('watch_more:'.length);
      Get.to(() => WatchCarsPage(bucket: bucket));
      return;
    }
    if (a.id == 'open_logistics') {
      Get.to(() => const LogisticsPage());
      return;
    }
    setState(() {
      session.action(a.id);
      _scrollBottom();
    });
  }

  Widget _bubble(AgentLine line) {
    final bubble = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      constraints: const BoxConstraints(maxWidth: 420),
      decoration: BoxDecoration(
        color: line.self ? kAccent : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: line.self
            ? null
            : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!line.self)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text('AI', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kAccent)),
            ),
          Text(line.text, style: TextStyle(color: line.self ? Colors.white : kInk, height: 1.4)),
          if (line.actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: line.actions.map((a) {
                return ActionChip(
                  label: Text(a.label, style: const TextStyle(fontSize: 12)),
                  onPressed: () => _onAction(a),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
    return Align(
      alignment: line.self ? Alignment.centerRight : Alignment.centerLeft,
      child: bubble,
    );
  }
}

void openAgentChat({AgentMode mode = AgentMode.chat, String? preset}) {
  if (Get.isRegistered<ShellController>() && mode == AgentMode.chat && preset == null) {
    Get.find<ShellController>().openChat();
    return;
  }
  Get.to(() => AgentChatPage(mode: mode, preset: preset));
}
