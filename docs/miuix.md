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
  | `miuixGlass` | `true` | 悬浮导航栏/顶栏是否使用玻璃（真实背景模糊） |
  | `miuixDynamicColor` | `true` | 是否用应用主色生成 Miuix 配色 |
  | `miuixPaletteStyle` | `0` | 色彩风格（柔和/鲜艳/活泼/单色） |

- `lib/utils/miuix_settings.dart`：写入 Hive 并 `revision.value++` 通知界面刷新；`glassEnabled` = `miuixUI && miuixGlass`。
- 独立设置页 `lib/pages/miuix_setting/view.dart`：`MiuixScaffold + MiuixSmallTopAppBar + MiuixSwitchPreference /
  MiuixOverlaySpinnerPreference / MiuixArrowPreference`，按「界面 / 配色 / 关于」分组；「颜色与主题设置」直接跳
  原有的 `CommonSetting(settingType: SettingType.styleSetting)`，主题色/动态取色/深色/纯黑两套界面共用。
- 入口：设置页 `lib/pages/setting/view.dart` 的「通用」分组里（Miuix 版）或列表第二项（Material 版）。

## 4. 已 Miuix 化的部分

- 底部导航栏：`lib/pages/main/view.dart` 的 `_bottomNav` 在 `Pref.miuixUI` 时走 `_buildMiuixNavBar()`：
  - 玻璃分支：`ClipRRect(28) + BackdropFilter(blur 28) + 半透明 surface`，宽度 `min(屏宽*0.72, 320)`、高 56、
    居中悬浮；内容因此可以直接滚到栏下面，模糊的是真实画面（不是像 `MiuixGlassNavigationBar` 那样需要
    `MiuixLayerBackdropCapture` 快照，快照层会与内容层错位产生鬼影）。
  - 非玻璃分支：沿用 `MiuixFloatingNavigationBar` / `MiuixNavigationBar`。
- 首页：`lib/pages/home/view.dart` 在 Miuix 竖屏下改成 `Stack`——搜索栏 + 分类胶囊栏（`MiuixTabStrip`）浮在
  信息流之上，栏后用 `ShaderMask(dstIn) + BackdropFilter` 做**渐进模糊**（顶部实、底部淡出）；信息流通过
  `MiuixScrollInset` 拿到 104dp 的顶部留白（`lib/common/widgets/miuix/miuix_scroll_inset.dart`），
  静止时首条内容在栏下，滚动时从栏下穿过。rcmd/hot/live/pgc 在 sliver 顶部插入占位，rank 用 `Padding`。
- 我的：`lib/pages/mine/view.dart` 同样的悬浮顶栏（60dp，图标行） + 列表顶部留白。
- 设置首页：`_buildMiuixPage()`，卡片分组（`MiuixSettingsGroup`）+ `MiuixArrowPreference`，
  平板上仍用 Material 的双栏布局。
- 标签栏：`lib/common/widgets/miuix/miuix_tab_strip.dart`（胶囊分段）+ `miuix_segmented_tabs.dart`（共用轨道，
  选中块 `surfaceContainerHighest`、选中文字 `primary`）；播放页的「简介/评论」也换成同一套。
- 分组组件 `lib/common/widgets/miuix/miuix_settings_group.dart`：`MiuixCard` 包裹条目、`MiuixIndentDivider` 分隔。

## 5. 扩展指引

新增一个 Miuix 页面时：

1. 页面根：`MiuixLocalTheme → Material(type: MaterialType.transparency) → MiuixScaffold`。
   `Material` 是必需的，`MiuixTextField` 等输入组件需要 Material 祖先。
2. `content` 是 `(padding) => Widget`，**必须自己把 padding 用到滚动视图上**。
3. 设置类页面统一用 `MiuixSmallTitle` 分组标题 + `MiuixSettingsGroup` 卡片。
4. 需要大标题折叠效果时，`MiuixTopAppBar` 要配 `MiuixScrollBehaviorListener`，两者共用同一个
   `MiuixScrollBehavior` 实例。
5. 想复刻「内容从悬浮栏下穿过 + 渐进模糊」：外层 `Stack` → 内容 `Positioned.fill`（滚动视图顶部留出栏高）
   → 栏位 `Positioned` 内 `IgnorePointer(ShaderMask(dstIn, 渐变) → BackdropFilter)`，栏本体再叠一层。
6. 优先按页面（route）而不是按组件切换，避免在 Material 列表里零散塞 Miuix 控件导致主题缺失。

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
- 播放页（`lib/pages/video/view.dart`）的顶栏/操作按钮/简介卡片逐步替换为 Miuix 组件；播放器本身（media_kit）不动。
- 动态页、搜索页、视频卡片（`VideoCardH/V`）逐个迁移，迁移前先保证「关掉 Miuix 界面」时行为与上游一致。
