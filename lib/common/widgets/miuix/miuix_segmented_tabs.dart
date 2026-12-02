import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// HyperOS 风格的胶囊分段标签栏。
///
/// 与 [MiuixTabRow] 的区别：整条标签共用一个胶囊轨道，选中项是轨道内部的一块
/// 药丸，文字用主题色；未选中项不画边框。首页/动态/播放页的顶部分类都走这里，
/// 保证 Miuix 模式下这几处观感一致。
class MiuixSegmentedTabs extends StatelessWidget {
  const MiuixSegmentedTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.height = 36,
    this.scrollable = false,
    this.padding = EdgeInsets.zero,
    this.minTabWidth = 56,
    this.tabPadding = const EdgeInsets.symmetric(horizontal: 14),
    this.trackColor,
    this.indicatorColor,
    this.selectedTextColor,
    this.textColor,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double height;
  final bool scrollable;
  final EdgeInsetsGeometry padding;
  final double minTabWidth;
  final EdgeInsetsGeometry tabPadding;
  final Color? trackColor;
  final Color? indicatorColor;
  final Color? selectedTextColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final selected = selectedIndex.clamp(0, tabs.length - 1);
    final track =
        trackColor ?? colors.surfaceContainer.withValues(alpha: 0.55);
    final indicator =
        indicatorColor ?? colors.surfaceContainerHighest.withValues(alpha: 0.9);
    final selectedText = selectedTextColor ?? colors.primary;
    final normalText = textColor ?? colors.onSurfaceVariantSummary;

    final items = <Widget>[
      for (var i = 0; i < tabs.length; i++)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelected(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(minWidth: scrollable ? minTabWidth : 0),
            padding: tabPadding,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: i == selected ? indicator : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: MiuixText(
              tabs[i],
              fontSize: 13,
              fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500,
              color: i == selected ? selectedText : normalText,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
    ];

    final row = Row(
      mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (scrollable && i > 0) const SizedBox(width: 2),
          if (!scrollable) Expanded(child: items[i]) else items[i],
        ],
      ],
    );

    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: track,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: SizedBox(
            height: height - 6,
            child: scrollable
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: row,
                  )
                : row,
          ),
        ),
      ),
    );
  }
}
