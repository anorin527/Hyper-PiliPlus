import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// 一组 miuix 设置项：圆角卡片 + 内部条目，条目之间用 [MiuixIndentDivider] 分隔。
///
/// miuix 官方示例（example/lib/showcase/preferences.dart）推荐的布局。
class MiuixSettingsGroup extends StatelessWidget {
  const MiuixSettingsGroup({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: MiuixCard(
        // MiuixCard 默认 insideMargin 为零，由内部条目各自控制内边距。
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// 与设置项标题对齐的水平分隔线（避开左侧图标槽位）。
class MiuixIndentDivider extends StatelessWidget {
  const MiuixIndentDivider({super.key, this.indent = 56});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: const MiuixHorizontalDivider(),
    );
  }
}
