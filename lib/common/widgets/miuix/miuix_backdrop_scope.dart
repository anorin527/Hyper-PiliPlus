import 'package:flutter/widgets.dart';
import 'package:flutter_miuix/miuix.dart';

/// 把内容区录成快照，供 [MiuixGlassPanel] 等玻璃组件按全局坐标采样。
///
/// 为什么需要它：flutter_miuix 的玻璃（OS4 材质）不是 [BackdropFilter]，
/// 而是「内容快照 + 材质合成」。快照由 [MiuixLayerBackdropCapture] 在每帧
/// 绘制结束后对内容子树做 `toImageSync`，玻璃组件拿到同一个 [MiuixBackdrop]
/// 后按自己的全局位置从快照里取样，因此内容与玻璃必须是同一坐标系下的兄弟
/// 节点，并且中间不能隔 [ShaderMask] 之类的隔离层（那会让 BackdropFilter 失明，
/// 但快照玻璃不受影响）。
///
/// 用法：在页面骨架里包一层本组件，内容（可滚动区域）作为 child；悬浮的
/// 顶栏 / 底栏再用 [maybeOf] 取同一个 backdrop 传给玻璃组件。
class MiuixBackdropScope extends StatelessWidget {
  const MiuixBackdropScope({
    super.key,
    required this.backdrop,
    required this.child,
  });

  final MiuixLayerBackdrop backdrop;
  final Widget child;

  /// 取最近的 backdrop；未开启玻璃材质时返回 null，玻璃组件会退回实色。
  static MiuixBackdrop? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_MiuixBackdropInherited>()
        ?.backdrop;
  }

  @override
  Widget build(BuildContext context) {
    return _MiuixBackdropInherited(
      backdrop: backdrop,
      child: MiuixLayerBackdropCapture(backdrop: backdrop, child: child),
    );
  }
}

class _MiuixBackdropInherited extends InheritedWidget {
  const _MiuixBackdropInherited({
    required this.backdrop,
    required super.child,
  });

  final MiuixLayerBackdrop backdrop;

  @override
  bool updateShouldNotify(_MiuixBackdropInherited oldWidget) {
    return backdrop != oldWidget.backdrop;
  }
}
