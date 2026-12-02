# Miuix 重构说明

本仓库是 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 的复刻分支，目标是用
[flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix) 把界面逐步改造成 HyperOS（miuix）风格，
同时保留随时退回 Material 的能力。

## 1. 组件库：vendored + 对齐 material_ui

- `flutter_miuix` 以 **path 依赖**放在 `third_party/flutter_miuix`（版本 1.3.0，只保留 `lib/`、`shaders/`、
  `pubspec.yaml` 等运行时必要文件）。
- 本项目不用 `flutter/material.dart`，而是用 `material_ui`（上游 PiliPlus 的做法，并打了 9 个补丁，
  见 `tools/README-devenv.md`）。因此 vendored 库里的 `package:flutter/material.dart` 已全部替换为
  `package:material_ui/material_ui.dart`，依赖也改成 `material_ui: ^1.0.0` + `dynamic_color: ^2.1.0`。
- 主工程 `pubspec.yaml`：

  ```yaml
  flutter_miuix:
    path: third_party/flutter_miuix
  ```

## 2. 主题作用域：`MiuixThemeScope`

`lib/common/widgets/miuix/miuix_theme_scope.dart`

- `MiuixThemeProvider`：`MiuixThemeController(colorSchemeMode: monetSystem|system, keyColor, paletteStyle, isDark)` 的薄封装。
- `MiuixThemeScope`：挂在 `GetMaterialApp.builder`（见 `lib/main.dart`），位于 `Theme`/`MediaQuery` 之下、所有路由之上。
  - `Pref.miuixUI == false` 时**原样返回 child**，整棵树保持 Material 外观。
  - 种子色直接取当前 Material 主题的 `colorScheme.primary`，因此「动态取色」跟着应用主题走，不需要另存颜色。
  - 监听 `MiuixSettings.revision`，开关/配色变化即时重建，无需重启。
- `MiuixLocalTheme`：祖先没有 `MiuixTheme` 时按当前 Material 明暗/主色补一层，供独立页面（如 Miuix 设置页）
  在关闭 Miuix 界面后仍能正常渲染。

## 3. 设置项与开关

- 新键在 `lib/utils/storage_key.dart` 的 `SettingBoxKey`，读取封装在 `lib/utils/storage_pref.dart` 的 `Pref`：

  | 键 | 默认值 | 说明 |
  | --- | --- | --- |
  | `miuixUI` | `true` | 是否启用 Miuix 界面 |
  | `miuixDynamicColor` | `true` | 是否用应用主色生成 Miuix 配色 |
  | `miuixPaletteStyle` | `0` | 色彩风格（柔和/鲜艳/活泼/单色） |

- `lib/utils/miuix_settings.dart`：写入 Hive 并 `revision.value++` 通知界面刷新。
- 独立设置页 `lib/pages/miuix_setting/view.dart`：`MiuixScaffold + MiuixSmallTopAppBar + MiuixSwitchPreference /
  MiuixOverlaySpinnerPreference`，按「界面 / 配色 / 关于」分组。
- 入口：设置页 `lib/pages/setting/view.dart` 的「通用」分组里（Miuix 版）或列表第二项（Material 版）。

## 4. 已 Miuix 化的部分

- 底部导航栏：`lib/pages/main/view.dart` 的 `_bottomNav` 在 `Pref.miuixUI` 时走 `_buildMiuixNavBar()`，
  根据原有的 `floatingNavBar` 开关在 `MiuixFloatingNavigationBar` 与 `MiuixNavigationBar` 之间切换，
  图标/文案复用 `NavigationBarType` 的 `icon`/`selectIcon`/`label`，动态页的红点仍走 `Badge`。
- 设置首页：`_buildMiuixPage()`，卡片分组（`MiuixSettingsGroup`）+ `MiuixArrowPreference`，
  平板上仍用 Material 的双栏布局。
- 分组组件 `lib/common/widgets/miuix/miuix_settings_group.dart`：`MiuixCard` 包裹条目、`MiuixIndentDivider` 分隔。

## 5. 扩展指引

新增一个 Miuix 页面时：

1. 页面根：`MiuixLocalTheme → Material(type: MaterialType.transparency) → MiuixScaffold`。
   `Material` 是必需的，`MiuixTextField` 等输入组件需要 Material 祖先。
2. `content` 是 `(padding) => Widget`，**必须自己把 padding 用到滚动视图上**。
3. 设置类页面统一用 `MiuixSmallTitle` 分组标题 + `MiuixSettingsGroup` 卡片。
4. 需要大标题折叠效果时，`MiuixTopAppBar` 要配 `MiuixScrollBehaviorListener`，两者共用同一个
   `MiuixScrollBehavior` 实例。
5. 优先按页面（route）而不是按组件切换，避免在 Material 列表里零散塞 Miuix 控件导致主题缺失。

## 6. 本地验证

见 `tools/README-devenv.md`（Flutter SDK 补丁、material_ui 补丁、Android SDK、Gradle 镜像、测试绕过 MSVC 的说明）。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ..\tools\flutter.ps1 analyze --no-fatal-infos --no-fatal-warnings lib
powershell -NoProfile -ExecutionPolicy Bypass -File ..\tools\flutter.ps1 test
```

## 7. 后续路线

- 设置子页（`CommonSetting` + `NormalModel/SwitchModel/PopupModel`）整体 Miuix 化：需要在模型层做一层
  Miuix 渲染适配（开关、跳转、单选弹窗），业务回调保持不变。
- 常用弹窗（`showConfirmDialog`、选择对话框）提供 Miuix 版本。
- 首页/动态/我的等业务页逐个迁移，迁移前先保证「关掉 Miuix 界面」时行为与上游一致。
