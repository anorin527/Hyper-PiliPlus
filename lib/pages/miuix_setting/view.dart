import 'package:PiliPlus/common/widgets/miuix/miuix_settings_group.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_theme_scope.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/utils/miuix_settings.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 独立的 Miuix 外观设置页。
///
/// 用 Miuix 自身的 Scaffold / Preference 组件搭建，作为「Miuix 化」的第一个
/// 完整页面；从设置页入口进入，可即时切换整套界面的风格与配色。
class MiuixSettingPage extends StatefulWidget {
  const MiuixSettingPage({super.key});

  @override
  State<MiuixSettingPage> createState() => _MiuixSettingPageState();
}

class _MiuixSettingPageState extends State<MiuixSettingPage> {
  late bool _enabled = Pref.miuixUI;
  late bool _dynamicColor = Pref.miuixDynamicColor;
  late bool _glass = Pref.miuixGlass;
  late int _paletteIndex = Pref.miuixPaletteStyle.clamp(
    0,
    MiuixSettings.paletteStyles.length - 1,
  );

  @override
  Widget build(BuildContext context) {
    return MiuixLocalTheme(
      child: Material(
        type: MaterialType.transparency,
        child: MiuixScaffold(
          topBar: MiuixSmallTopAppBar(
            title: 'Miuix 外观',
            navigationIcon: MiuixIconButton(
              onPressed: Get.back,
              child: const MiuixIcon(
                icon: Icons.arrow_back_ios_new,
                size: 18,
              ),
            ),
          ),
          content: (padding) => ListView(
            padding: padding.copyWith(bottom: padding.bottom + 24),
            children: [
              const MiuixSmallTitle('界面'),
              MiuixSettingsGroup(
                children: [
                  MiuixSwitchPreference(
                    title: 'Miuix 界面',
                    summary: 'HyperOS 风格的导航栏与页面组件；关闭后恢复 Material 风格',
                    value: _enabled,
                    onChanged: (value) {
                      setState(() => _enabled = value);
                      MiuixSettings.setEnabled(value);
                    },
                  ),
                  const MiuixIndentDivider(),
                  MiuixSwitchPreference(
                    title: '玻璃材质',
                    summary: '底部导航栏与顶栏使用真实背景模糊；关闭后改用实色导航栏',
                    value: _glass,
                    enabled: _enabled,
                    onChanged: (value) {
                      setState(() => _glass = value);
                      MiuixSettings.setGlass(value);
                    },
                  ),
                ],
              ),
              const MiuixSmallTitle('配色'),
              MiuixSettingsGroup(
                children: [
                  MiuixSwitchPreference(
                    title: '跟随应用主题色',
                    summary: 'Miuix 配色由「外观设置」里的主题色 / 动态取色生成，'
                        '两套界面的颜色保持一致',
                    value: _dynamicColor,
                    onChanged: (value) {
                      setState(() => _dynamicColor = value);
                      MiuixSettings.setDynamicColor(value);
                    },
                  ),
                  const MiuixIndentDivider(),
                  MiuixOverlaySpinnerPreference(
                    title: '色彩风格',
                    summary: '仅在跟随应用主题色时生效',
                    items: [
                      for (final label in MiuixSettings.paletteLabels)
                        MiuixDropdownItem(text: label),
                    ],
                    selectedIndex: _paletteIndex,
                    enabled: _dynamicColor,
                    onSelectedIndexChange: (index) {
                      setState(() => _paletteIndex = index);
                      MiuixSettings.setPaletteStyle(index);
                    },
                  ),
                  const MiuixIndentDivider(),
                  MiuixArrowPreference(
                    title: '颜色与主题设置',
                    summary: '主题色、动态取色、深色模式、纯黑主题',
                    onClick: () => Get.to(
                      () => const CommonSetting(
                        settingType: SettingType.styleSetting,
                      ),
                    ),
                  ),
                ],
              ),
              const MiuixSmallTitle('关于'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                child: MiuixText(
                  'Miuix 组件来自 flutter_miuix 1.3.0（已 vendored 到 third_party，'
                  '并统一对齐 material_ui）。',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
