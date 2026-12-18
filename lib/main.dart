import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'data/mock_store.dart';
import 'data/watch_prefs_store.dart';
import 'pages/shell_page.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(MockStore());
  final watches = Get.put(WatchPrefsStore());
  await watches.load();
  runApp(const DealerAssistantApp());
}

class DealerAssistantApp extends StatelessWidget {
  const DealerAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '车商助手 Demo',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kAccent, brightness: Brightness.light),
        useMaterial3: true,
        // CanvasKit 默认不含中文 glyphs；打包 NotoSansSC，避免 Web 豆腐块
        fontFamily: 'NotoSansSC',
        scaffoldBackgroundColor: kBg,
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.white,
          foregroundColor: kInk,
          elevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white),
        ),
      ),
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= kWideBreakpoint;
            if (!wide) return content;
            return ColoredBox(
              color: const Color(0xFFE8ECE8),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
                  child: Material(
                    elevation: 2,
                    color: kBg,
                    clipBehavior: Clip.antiAlias,
                    child: content,
                  ),
                ),
              ),
            );
          },
        );
      },
      home: const ShellPage(),
    );
  }
}

/// Web / 桌面：鼠标也可拖拽滚动，方便 PC 演示。
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        if (kIsWeb) PointerDeviceKind.unknown,
      };
}
