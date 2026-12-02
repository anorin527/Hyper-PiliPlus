import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_miuix/miuix.dart' show MiuixThemePaletteStyle;

/// Miuix（HyperOS 风格界面）外观设置的统一入口。
///
/// 所有写入都会自增 [revision]，全局监听者据此即时重建界面，
/// 因此切换 Miuix 界面/配色时无需重启应用。
abstract final class MiuixSettings {
  /// 视图修订号，任一 Miuix 外观项变化后自增。
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// 设置页可选的动态取色风格，顺序与 [paletteLabels] 一致。
  static const List<MiuixThemePaletteStyle> paletteStyles = [
    MiuixThemePaletteStyle.tonalSpot,
    MiuixThemePaletteStyle.vibrant,
    MiuixThemePaletteStyle.expressive,
    MiuixThemePaletteStyle.monochrome,
  ];

  /// [paletteStyles] 对应的中文名称。
  static const List<String> paletteLabels = ['柔和', '鲜艳', '活泼', '单色'];

  /// 当前生效的动态取色风格。
  static MiuixThemePaletteStyle get paletteStyle {
    final index = Pref.miuixPaletteStyle;
    return paletteStyles[index.clamp(0, paletteStyles.length - 1)];
  }

  static void _commit(String key, Object? value) {
    GStorage.setting.put(key, value);
    revision.value++;
  }

  /// 是否启用 Miuix 界面。
  static void setEnabled(bool value) => _commit(SettingBoxKey.miuixUI, value);

  /// 是否跟随主题主色动态取色。
  static void setDynamicColor(bool value) =>
      _commit(SettingBoxKey.miuixDynamicColor, value);

  /// 设置动态取色风格下标。
  static void setPaletteStyle(int index) =>
      _commit(SettingBoxKey.miuixPaletteStyle, index);

  /// 是否启用 OS4 玻璃材质。
  static void setGlass(bool value) => _commit(SettingBoxKey.miuixGlass, value);

  /// 当前是否应渲染玻璃材质：Miuix 界面与玻璃开关同时开启。
  static bool get glassEnabled => Pref.miuixUI && Pref.miuixGlass;
}
