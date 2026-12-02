import 'package:PiliPlus/common/widgets/miuix/miuix_segmented_tabs.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// 用 HyperOS 胶囊分段样式呈现一组与 [TabController] 同步的标签。
///
/// 选中项切换会驱动 [TabController.animateTo]，因此页面仍可沿用原有的
/// TabBarView；[onTap] 用于在选中后附加行为（例如滚动回顶部）。
class MiuixTabStrip extends StatelessWidget {
  const MiuixTabStrip({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.height = 36,
  });

  final TabController controller;
  final List<String> tabs;

  /// 选中标签后的额外回调（例如滚动回顶部）。
  final ValueChanged<int>? onTap;
  final EdgeInsetsGeometry padding;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MiuixSegmentedTabs(
          tabs: tabs,
          selectedIndex: controller.index,
          height: height,
          padding: padding,
          scrollable: tabs.length > 4,
          onSelected: (i) {
            onTap?.call(i);
            if (controller.index != i) {
              controller.animateTo(i);
            }
          },
        );
      },
    );
  }
}

/// 仅用于跳转搜索页的 Miuix 风格搜索按钮（不做输入）。
class MiuixSearchButton extends StatelessWidget {
  const MiuixSearchButton({
    super.key,
    required this.hint,
    this.onTap,
    this.height = 42,
  });

  final String hint;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = MiuixTheme.of(context).colors;
    return SizedBox(
      height: height,
      child: MiuixSurface(
        color: colors.surfaceContainer.withValues(alpha: 0.6),
        contentColor: colors.onSurfaceVariantSummary,
        cornerRadius: height / 2,
        onPressed: onTap,
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, size: 20, color: colors.onSurfaceVariantSummary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: colors.onSurfaceVariantSummary,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
