import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/mock_store.dart';
import '../services/agent_engine.dart';
import '../widgets/common.dart';
import 'agent_chat_page.dart';
import 'inventory_page.dart';
import 'shop/shop_hub_page.dart';
import 'today_page.dart';

class ShellController extends GetxController {
  final index = 0.obs;

  void openChat() => index.value = 2;

  @override
  void onInit() {
    super.onInit();
    ever(MockStore.to.focusTab, (int tab) {
      if (tab < 0) return;
      index.value = tab;
      MockStore.to.focusTab.value = -1;
      Get.until((route) => route.isFirst);
    });
  }
}

class ShellPage extends StatelessWidget {
  const ShellPage({super.key});

  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: '今日'),
    NavigationDestination(icon: Icon(Icons.directions_car_outlined), selectedIcon: Icon(Icons.directions_car), label: '车源'),
    NavigationDestination(icon: Icon(Icons.smart_toy_outlined), selectedIcon: Icon(Icons.smart_toy), label: 'AI 聊天'),
    NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: '管店'),
  ];

  static const _railDestinations = [
    NavigationRailDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: Text('今日')),
    NavigationRailDestination(icon: Icon(Icons.directions_car_outlined), selectedIcon: Icon(Icons.directions_car), label: Text('车源')),
    NavigationRailDestination(icon: Icon(Icons.smart_toy_outlined), selectedIcon: Icon(Icons.smart_toy), label: Text('AI 聊天')),
    NavigationRailDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: Text('管店')),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ShellController());
    final pages = const [
      TodayPage(),
      InventoryPage(),
      AgentChatPage(mode: AgentMode.chat, asTab: true),
      ShopHubPage(),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kWideBreakpoint;
        return Obx(() {
          final fab = c.index.value == 2
              ? null
              : FloatingActionButton.extended(
                  onPressed: c.openChat,
                  backgroundColor: kAccent,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.chat_bubble_rounded),
                  label: const Text('跟 AI 聊'),
                );
          if (wide) {
            return Scaffold(
              backgroundColor: kBg,
              floatingActionButton: fab,
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: c.index.value,
                    onDestinationSelected: (i) => c.index.value = i,
                    backgroundColor: Colors.white,
                    indicatorColor: kAccent.withValues(alpha: 0.12),
                    selectedIconTheme: const IconThemeData(color: kAccent),
                    selectedLabelTextStyle: const TextStyle(color: kAccent, fontWeight: FontWeight.w700),
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/brand/jcts-logo-icon.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'JCTS',
                            style: TextStyle(
                              color: kAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    destinations: _railDestinations,
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                  Expanded(
                    child: ColoredBox(
                      color: kBg,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 960),
                          child: IndexedStack(index: c.index.value, children: pages),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return Scaffold(
            body: IndexedStack(index: c.index.value, children: pages),
            floatingActionButton: fab,
            bottomNavigationBar: NavigationBar(
              selectedIndex: c.index.value,
              onDestinationSelected: (i) => c.index.value = i,
              backgroundColor: Colors.white,
              indicatorColor: kAccent.withValues(alpha: 0.12),
              destinations: _destinations,
            ),
          );
        });
      },
    );
  }
}
