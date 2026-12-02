import 'package:material_ui/material_ui.dart';

/// 把「悬浮顶栏占用的高度」传给信息流页面。
///
/// Miuix 模式下首页把搜索栏/分类栏浮在内容之上（内容从栏下方穿过，
/// 顶栏才能用 [BackdropFilter] 采到真实画面做渐进模糊）。页面本身并不知道
/// 这条栏有多高，于是由首页通过本 InheritedWidget 告知，页面在滚动视图顶部
/// 留出同样的空白：静止时首条内容正好在栏下方，滚动时内容从栏下穿过。
class MiuixScrollInset extends InheritedWidget {
  const MiuixScrollInset({
    super.key,
    required this.top,
    required super.child,
  });

  /// 顶部需要留白的高度；0 表示不做特殊处理。
  final double top;

  /// 取最近一层的高度；没有时返回 0（非 Miuix 布局不受影响）。
  static double of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MiuixScrollInset>()
            ?.top ??
        0;
  }

  @override
  bool updateShouldNotify(MiuixScrollInset oldWidget) => top != oldWidget.top;
}
