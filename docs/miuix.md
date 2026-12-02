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
  - 玻璃分支：`MiuixGlassPanel`（库的 OS4 材质：模糊 + 色调层 + 高光 + 描边，阴影关掉）套在
    `MiuixLayerBackdropCapture` 采到的内容快照上，宽度 `min(屏宽*0.72, 320)`、高 54、圆角 27、居中悬浮。
    capture 只包 `MainLayout` 的 body（`MiuixBackdropScope`），所以栏模糊的是真实内容、且不会采到自己。
  - 非玻璃分支：沿用 `MiuixFloatingNavigationBar` / `MiuixNavigationBar`。
- 首页：`lib/pages/home/view.dart` 在 Miuix 竖屏下改成 `Stack`——搜索栏 + 分类胶囊栏（`MiuixTabStrip`）浮在
  信息流之上；整条栏后是 `ShaderMask(dstIn) + MiuixGlassPanel`（顶部实、底部淡出）；
  信息流通过 `MiuixScrollInset` 拿到 104dp 的顶部留白（`lib/common/widgets/miuix/miuix_scroll_inset.dart`），
  静止时首条内容在栏下，滚动时从栏下穿过。rcmd/hot/live/pgc 在 sliver 顶部插入占位，rank 用 `Padding`。
- 我的：`lib/pages/mine/view.dart` 同样的悬浮顶栏（60dp，图标行） + 列表顶部留白。
- 动态：`lib/pages/dynamics/view.dart` 在 Miuix 竖屏下同样把顶栏浮起（50dp），`dynamics_tab` 的瀑布流顶部
  留出栏高；`upPanelPosition == .top` 时保持原结构。
- 设置首页：`_buildMiuixPage()`，卡片分组（`MiuixSettingsGroup`）+ `MiuixArrowPreference`，
  平板上仍用 Material 的双栏布局。
- 标签栏：`lib/common/widgets/miuix/miuix_tab_strip.dart`（胶囊分段）+ `miuix_segmented_tabs.dart`（共用轨道，
  选中块 `surfaceContainerHighest`、选中文字 `primary`）；播放页的「简介/评论」也换成同一套。
- 视频卡片：`lib/common/widgets/video_card/video_card_v.dart` 在 Miuix 下用 `MiuixCard`（圆角 12、
  `MiuixPressFeedbackType.sink` 按压下沉），Material 下仍是 `Card + InkWell`。
- 分组组件 `lib/common/widgets/miuix/miuix_settings_group.dart`：`MiuixCard` 包裹条目、`MiuixIndentDivider` 分隔。

## 5. 扩展指引

新增一个 Miuix 页面时：

1. 页面根：`MiuixLocalTheme → Material(type: MaterialType.transparency) → MiuixScaffold`。
   `Material` 是必需的，`MiuixTextField` 等输入组件需要 Material 祖先。
2. `content` 是 `(padding) => Widget`，**必须自己把 padding 用到滚动视图上**。
3. 设置类页面统一用 `MiuixSmallTitle` 分组标题 + `MiuixSettingsGroup` 卡片。
4. 需要大标题折叠效果时，`MiuixTopAppBar` 要配 `MiuixScrollBehaviorListener`，两者共用同一个
   `MiuixScrollBehavior` 实例。
5. 想复刻「内容从悬浮栏下穿过 + 渐进模糊」：
   - 页面自己的 `MiuixLayerBackdrop`（`_headerBackdrop`）+ 只把**内容**包进 `MiuixLayerBackdropCapture`，
     玻璃作为 `Stack` 兄弟画在上层——不要用 app 级 capture 包整页，否则玻璃会采到自己上一帧。
   - 栏位：`IgnorePointer(ShaderMask(dstIn, 白→白(0.62)→透明) → MiuixGlassPanel(material:
     MiuixGlassMaterials.puredThinGlass(dark), shape: MiuixGlassShape(cornerRadius: 0), sharp 阴影透明))`；
     栏本体（搜索框/标签）再叠一层并保持可点击。
   - 内容滚动视图顶部留出栏高（`MiuixScrollInset` 或 `SliverToBoxAdapter` 占位）。
   - **不要**用 `BackdropFilter` + `ShaderMask` 组合：`ShaderMask` 会 `saveLayer`，BackdropFilter 采不到背后的内容。
6. 优先按页面（route）而不是按组件切换，避免在 Material 列表里零散塞 Miuix 控件导致主题缺失。
7. 组件颜色统一从 `MiuixTheme.of(context).colors` 取（`background/primary/onSurfaceVariantSummary/surfaceContainer`
   等），不要再混用 `Theme.of(context).colorScheme`，否则改主题色时两套界面颜色会不一致。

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
