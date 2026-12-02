import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/utils/miuix_settings.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// 纯展示型 Miuix 主题提供者：不读取本地配置，便于测试与局部预览。
class MiuixThemeProvider extends StatelessWidget {
  const MiuixThemeProvider({
    super.key,
    required this.child,
    this.isDark,
    this.monet = true,
    this.seedColor,
    this.paletteStyle = MiuixThemePaletteStyle.tonalSpot,
  });

  final Widget child;

  /// true/false 强制明暗，null 跟随系统。
  final bool? isDark;

  /// 是否按 [seedColor] 动态取色；false 时使用 HyperOS 静态配色。
  final bool monet;

  final Color? seedColor;

  final MiuixThemePaletteStyle paletteStyle;

  @override
  Widget build(BuildContext context) {
    return MiuixThemeController(
      colorSchemeMode: monet
          ? MiuixColorSchemeMode.monetSystem
          : MiuixColorSchemeMode.system,
      keyColor: monet ? seedColor : null,
      paletteStyle: paletteStyle,
      isDark: isDark,
      child: child,
    );
  }
}

/// 应用级 Miuix 主题作用域。
///
/// 读取 [Pref.miuixUI] 决定是否包一层 Miuix 主题；[MiuixSettings.revision]
/// 变化时重建，使设置页的切换立即生效。配色跟随 Material 主题的主色，
/// 从而与 PiliPlus 的动态取色/自定义主题色保持一致。
class MiuixThemeScope extends StatefulWidget {
  const MiuixThemeScope({super.key, required this.child});

  final Widget child;

  @override
  State<MiuixThemeScope> createState() => _MiuixThemeScopeState();
}

class _MiuixThemeScopeState extends State<MiuixThemeScope> {
  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    MiuixSettings.revision.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    MiuixSettings.revision.removeListener(_onSettingsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (!Pref.miuixUI) return child;
    final monet = Pref.miuixDynamicColor;
    return MiuixThemeProvider(
      isDark: switch (Pref.themeType) {
        ThemeType.light => false,
        ThemeType.dark => true,
        ThemeType.system => null,
      },
      monet: monet,
      seedColor: Theme.of(context).colorScheme.primary,
      paletteStyle: MiuixSettings.paletteStyle,
      child: child,
    );
  }
}

/// 局部 Miuix 主题兜底：当祖先没有 [MiuixTheme]（例如全局 Miuix 界面已关闭）
/// 时，按当前 Material 主题补一层，保证 Miuix 页面在两种模式下都能正常显示。
class MiuixLocalTheme extends StatelessWidget {
  const MiuixLocalTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MiuixTheme.maybeOf(context) != null) return child;
    final scheme = Theme.of(context).colorScheme;
    return MiuixThemeProvider(
      isDark: scheme.brightness == Brightness.dark,
      monet: Pref.miuixDynamicColor,
      seedColor: scheme.primary,
      paletteStyle: MiuixSettings.paletteStyle,
      child: child,
    );
  }
}
