import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/custom_height_widget.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_scroll_inset.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_tab_strip.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/home/controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends CommonPageState<HomePage>
    with AutomaticKeepAliveClientMixin {
  late ColorScheme _colorScheme;
  final _homeController = Get.putOrFind(HomeController.new);
  final _mainController = Get.find<MainController>();

  /// 信息流快照：只录内容，不含顶栏本身，避免玻璃采到自己的上一帧。
  final MiuixLayerBackdrop _headerBackdrop = MiuixLayerBackdrop();

  @override
  bool get needsCorrection => _homeController.hideTopBar;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  @override
  void dispose() {
    _headerBackdrop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    Widget tabBar;
    if (_homeController.tabs.length > 1) {
      if (Pref.miuixUI) {
        tabBar = MiuixTabStrip(
          controller: _homeController.tabController,
          tabs: _homeController.tabs.map((e) => e.label).toList(),
          padding: const EdgeInsets.only(top: 4, left: 8, right: 8),
          onTap: (_) {
            feedBack();
            if (!_homeController.tabController.indexIsChanging) {
              _homeController.animateToTop();
            }
          },
        );
      } else {
        tabBar = Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SizedBox(
            height: 42,
            width: double.infinity,
            child: TabBar(
              controller: _homeController.tabController,
              tabs: _homeController.tabs
                  .map((e) => Tab(text: e.label))
                  .toList(),
              isScrollable: true,
              dividerColor: Colors.transparent,
              dividerHeight: 0,
              splashBorderRadius: Style.mdRadius,
              tabAlignment: TabAlignment.center,
              onTap: (_) {
                feedBack();
                if (!_homeController.tabController.indexIsChanging) {
                  _homeController.animateToTop();
                }
              },
            ),
          ),
        );
      }
      if (_homeController.hideTopBar &&
          _mainController.barHideType == .instant) {
        tabBar = Material(
          color: _colorScheme.surface,
          child: tabBar,
        );
      }
    } else {
      tabBar = const SizedBox(height: 6);
    }
    if (Pref.miuixUI &&
        !_mainController.useSideBar &&
        MediaQuery.isPortraitOf(context) &&
        !_homeController.hideTopBar) {
      // 搜索栏 + 分类栏浮在信息流上方：内容从栏下穿过，
      // 顶栏用的玻璃材质再对「信息流快照」取样，实现渐进模糊。
      const headerHeight = 104.0;
      return Stack(
        children: [
          Positioned.fill(
            child: MiuixLayerBackdropCapture(
              backdrop: _headerBackdrop,
              child: onBuild(
                tabBarView(
                  controller: _homeController.tabController,
                  children: _homeController.tabs
                      .map(
                        (e) =>
                            MiuixScrollInset(top: headerHeight, child: e.page),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: headerHeight,
            child: _buildHeaderGlass(),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [customAppBar(), tabBar],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        if (!_mainController.useSideBar && MediaQuery.isPortraitOf(context))
          customAppBar(),
        tabBar,
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: onBuild(
                  tabBarView(
                    controller: _homeController.tabController,
                    children: _homeController.tabs.map((e) => e.page).toList(),
                  ),
                ),
              ),
              // Miuix 模式下在内容顶部叠一条渐隐遮罩，
              // 让信息流与上方搜索/分类区域之间不再是一条生硬的横线。
              if (Pref.miuixUI)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 22,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            _colorScheme.surface,
                            _colorScheme.surface.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// 顶栏玻璃带：库的 OS4 材质（快照采样）负责模糊/色调/高光/描边，
  /// 外层再用 dstIn 渐变让下缘平滑淡出，得到「渐进模糊」而不是硬边。
  Widget _buildHeaderGlass() {
    final dark = MiuixTheme.of(context).colors.background.computeLuminance() < .5;
    return IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
          stops: [0, 0.62, 1],
        ).createShader(rect),
        child: MiuixGlassPanel(
          backdrop: _headerBackdrop,
          material: MiuixGlassMaterials.puredThinGlass(dark),
          shape: const MiuixGlassShape(cornerRadius: 0),
          shading: false,
          shadow: const MiuixGlassShadow(color: Color(0x00000000)),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  Widget customAppBar() {
    const padding = EdgeInsets.fromLTRB(14, 6, 14, 0);
    final child = Row(
      children: [
        searchBar(),
        const SizedBox(width: 4),
        msgBadge(_mainController),
        const SizedBox(width: 8),
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
      ],
    );
    if (_homeController.hideTopBar) {
      if (_mainController.barOffset case final barOffset?) {
        return Obx(
          () {
            final offset = barOffset.value;
            return CustomHeightWidget(
              offset: Offset(0, -offset),
              height: Style.topBarHeight - offset,
              child: Padding(
                padding: padding,
                child: child,
              ),
            );
          },
        );
      }
      if (_homeController.showTopBar case final showTopBar?) {
        return Obx(() {
          final showSearchBar = showTopBar.value;
          return AnimatedOpacity(
            opacity: showSearchBar ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              curve: Curves.easeInOutCubicEmphasized,
              duration: const Duration(milliseconds: 500),
              height: showSearchBar ? Style.topBarHeight : 0,
              padding: padding,
              child: child,
            ),
          );
        });
      }
    }
    return Container(
      height: Style.topBarHeight,
      padding: padding,
      child: child,
    );
  }

  Widget searchBar() {
    const borderRadius = BorderRadius.all(Radius.circular(25));
    if (Pref.miuixUI) {
      return Expanded(
        child: Obx(
          () => MiuixSearchButton(
            hint: _homeController.defaultSearch.value,
            onTap: () => Get.toNamed(
              '/search',
              parameters: _homeController.enableSearchWord
                  ? {'hintText': _homeController.defaultSearch.value}
                  : null,
            ),
          ),
        ),
      );
    }
    return Expanded(
      child: SizedBox(
        height: 44,
        child: Material(
          borderRadius: borderRadius,
          color: _colorScheme.onSecondaryContainer.withValues(alpha: 0.05),
          child: InkWell(
            borderRadius: borderRadius,
            splashColor: _colorScheme.primaryContainer.withValues(
              alpha: 0.3,
            ),
            onTap: () => Get.toNamed(
              '/search',
              parameters: _homeController.enableSearchWord
                  ? {'hintText': _homeController.defaultSearch.value}
                  : null,
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(
                  Icons.search_outlined,
                  color: _colorScheme.onSecondaryContainer,
                  semanticLabel: '搜索',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(
                    () => Text(
                      _homeController.defaultSearch.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _colorScheme.outline),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget userAvatar({
  required ColorScheme colorScheme,
  required MainController mainController,
}) {
  return Semantics(
    label: "我的",
    child: Obx(
      () {
        if (mainController.accountService.isLogin.value) {
          return Stack(
            clipBehavior: .none,
            children: [
              Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(2),
                decoration: Pref.miuixUI
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.surfaceContainer.withValues(
                          alpha: 0.6,
                        ),
                      )
                    : null,
                child: ClipOval(
                  child: NetworkImgLayer(
                    type: .avatar,
                    width: 32,
                    height: 32,
                    src: mainController.accountService.face.value,
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  type: .transparency,
                  child: InkWell(
                    onTap: mainController.toMinePage,
                    splashColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                    customBorder: const CircleBorder(),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Obx(
                  () => MineController.anonymity.value
                      ? IgnorePointer(
                          child: Container(
                            padding: const .all(2),
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: colorScheme.secondaryContainer,
                            ),
                            child: Icon(
                              size: 14,
                              MdiIcons.incognito,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        }
        return SizedBox(
          width: 38,
          height: 38,
          child: IconButton(
            tooltip: '点击登录',
            style: IconButton.styleFrom(
              padding: .zero,
              backgroundColor: colorScheme.onInverseSurface,
            ),
            onPressed: mainController.toMinePage,
            icon: Icon(
              Icons.person_rounded,
              size: 22,
              color: colorScheme.primary,
            ),
          ),
        );
      },
    ),
  );
}

Widget msgBadge(MainController mainController) {
  return Obx(
    () {
      if (mainController.accountService.isLogin.value) {
        final count = mainController.msgUnReadCount.value;
        final isNumBadge = mainController.msgBadgeMode == .number;
        final badge = Badge(
          isLabelVisible:
              mainController.msgBadgeMode != .hidden && count != null,
          alignment: isNumBadge
              ? const Alignment(0.0, -0.85)
              : const Alignment(1.0, -0.85),
          label: isNumBadge && count != null ? Text(count) : null,
          child: const Icon(Icons.notifications_none),
        );
        void open() {
          mainController
            ..clearUnreadMsg()
            ..lastCheckUnreadAt = DateTime.now().millisecondsSinceEpoch;
          Get.toNamed('/whisper');
        }

        if (Pref.miuixUI) {
          return MiuixIconButton(
            onPressed: open,
            minWidth: 38,
            minHeight: 38,
            child: IconTheme.merge(
              data: const IconThemeData(size: 22),
              child: Badge(
                isLabelVisible:
                    mainController.msgBadgeMode != .hidden && count != null,
                alignment: isNumBadge
                    ? const Alignment(0.0, -0.85)
                    : const Alignment(1.0, -0.85),
                label: isNumBadge && count != null ? Text(count) : null,
                child: const MiuixIcon(icon: Icons.notifications_none),
              ),
            ),
          );
        }
        return IconButton(
          tooltip: '消息',
          onPressed: open,
          icon: badge,
        );
      }
      return const SizedBox.shrink();
    },
  );
}
