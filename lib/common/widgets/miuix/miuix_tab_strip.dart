import 'package:PiliPlus/utils/miuix_settings.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// 用 [MiuixTabRow] 呈现一组与 [TabController] 同步的标签。
///
/// 传入 [backdrop] 且开启玻璃材质时，改用 OS4 的 [MiuixGlassTabRow]；
/// 否则退回常规 Miuix 标签栏。选中项切换会驱动 [TabController.animateTo]，
/// 因此页面仍可沿用原有的 TabBarView。
class MiuixTabStrip extends StatelessWidget {
  const MiuixTabStrip({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.backdrop,
    this.height = MiuixTabRowDefaults.tabRowHeight,
  });

  final TabController controller;
  final List<String> tabs;

  /// 选中标签后的额外回调（例如滚动回顶部）。
  final ValueChanged<int>? onTap;
  final EdgeInsetsGeometry padding;
  final MiuixBackdrop? backdrop;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final index = controller.index;
        void select(int i) {
          onTap?.call(i);
          controller.animateTo(i);
        }

        final Widget strip = backdrop != null && MiuixSettings.glassEnabled
            ? MiuixGlassTabRow(
                tabs: tabs,
                selectedIndex: index,
                backdrop: backdrop,
                onSelect: select,
              )
            : MiuixTabRow(
                tabs: tabs,
                selectedTabIndex: index,
                onTabSelected: select,
                height: height,
              );
        return Padding(padding: padding, child: strip);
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
        color: colors.secondaryContainer,
        contentColor: colors.onSecondaryContainer,
        cornerRadius: height / 2,
        onPressed: onTap,
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, size: 20, color: colors.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: colors.onSecondaryContainer,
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
