import 'package:PiliPlus/common/widgets/miuix/miuix_theme_scope.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MiuixThemeProvider', () {
    testWidgets('按 isDark 提供对应明暗的 Miuix 主题', (tester) async {
      late MiuixThemeData theme;
      await tester.pumpWidget(
        MaterialApp(
          home: MiuixThemeProvider(
            isDark: true,
            seedColor: const Color(0xFF3482FF),
            child: Builder(
              builder: (context) {
                theme = MiuixTheme.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(theme.brightness, Brightness.dark);
    });

    testWidgets('关闭动态取色时仍能生成完整主题', (tester) async {
      late MiuixThemeData theme;
      await tester.pumpWidget(
        MaterialApp(
          home: MiuixThemeProvider(
            monet: false,
            child: Builder(
              builder: (context) {
                theme = MiuixTheme.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(theme.colors.primary, isNot(theme.colors.background));
      expect(theme.textStyles.main.fontSize, isPositive);
    });
  });

  group('Miuix 组件在本地主题下渲染', () {
    Widget app(Widget child) => MaterialApp(
      home: MiuixThemeProvider(
        monet: false,
        child: child,
      ),
    );

    testWidgets('MiuixScaffold + 偏好项', (tester) async {
      var switched = false;
      await tester.pumpWidget(
        app(
          MiuixScaffold(
            topBar: const MiuixSmallTopAppBar(title: 'Miuix 外观'),
            content: (padding) => ListView(
              padding: padding,
              children: [
                const MiuixSmallTitle('界面'),
                MiuixSwitchPreference(
                  title: 'Miuix 界面',
                  summary: 'HyperOS 风格',
                  value: true,
                  onChanged: (value) => switched = value,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Miuix 外观'), findsOneWidget);
      expect(find.text('Miuix 界面'), findsOneWidget);
      expect(find.text('HyperOS 风格'), findsOneWidget);
      expect(switched, isFalse);
    });

    testWidgets('MiuixNavigationBar 渲染标签', (tester) async {
      await tester.pumpWidget(
        app(
          Scaffold(
            bottomNavigationBar: MiuixNavigationBar(
              children: [
                MiuixNavigationBarItem(
                  selected: true,
                  onPressed: () {},
                  icon: const Icon(Icons.home_outlined),
                  label: '首页',
                ),
                MiuixNavigationBarItem(
                  selected: false,
                  onPressed: () {},
                  icon: const Icon(Icons.person_outline),
                  label: '我的',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('首页'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);
    });
  });
}
