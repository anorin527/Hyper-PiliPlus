import 'package:PiliPlus/common/widgets/miuix/miuix_scroll_inset.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_tab_strip.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/dynamic/dynamics_type.dart';
import 'package:PiliPlus/models/common/dynamic/up_panel_position.dart';
import 'package:PiliPlus/models/dynamics/up.dart';
import 'package:PiliPlus/pages/common/common_page.dart';
import 'package:PiliPlus/pages/dynamics/controller.dart';
import 'package:PiliPlus/pages/dynamics/widgets/up_panel.dart';
import 'package:PiliPlus/pages/dynamics_create/view.dart';
import 'package:PiliPlus/pages/dynamics_tab/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart' hide DraggableScrollableSheet;

class DynamicsPage extends StatefulWidget {
  const DynamicsPage({super.key});

  @override
  State<DynamicsPage> createState() => _DynamicsPageState();
}

class _DynamicsPageState extends CommonPageState<DynamicsPage>
    with AutomaticKeepAliveClientMixin {
  final _dynamicsController = Get.putOrFind(DynamicsController.new);
  UpPanelPosition get upPanelPosition => _dynamicsController.upPanelPosition;
  late final MainController _mainController = Get.find<MainController>();

  /// 动态流快照：只录内容，不含顶栏本身，避免玻璃采到自己的上一帧。
  final MiuixLayerBackdrop _headerBackdrop = MiuixLayerBackdrop();

  @override
  void dispose() {
    _headerBackdrop.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  Widget _createDynamicBtn(ColorScheme colorScheme, {bool isRight = true}) =>
      Container(
        width: 34,
        height: 34,
        margin: isRight ? const .only(right: 16) : const .only(left: 16),
        child: IconButton(
          tooltip: '发布动态',
          style: ButtonStyle(
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            backgroundColor: WidgetStatePropertyAll(
              colorScheme.secondaryContainer,
            ),
          ),
          onPressed: () => CreateDynPanel.onCreateDyn(context),
          icon: Icon(
            Icons.add,
            size: 18,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      );

  Widget upPanelPart(ColorScheme colorScheme) {
    final isTop = upPanelPosition == .top;
    final needBg = upPanelPosition.index > 2;
    return Material(
      type: needBg ? .canvas : .transparency,
      color: needBg ? colorScheme.surface : null,
      child: SizedBox(
        width: isTop ? null : 64,
        height: isTop ? 76 : null,
        child: NotificationListener<ScrollEndNotification>(
          onNotification: (notification) {
            final metrics = notification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 300) {
              _dynamicsController.onLoadMore();
            }
            return false;
          },
          child: Obx(
            () => _buildUpPanel(_dynamicsController.loadingState.value),
          ),
        ),
      ),
    );
  }

  Widget _buildUpPanel(LoadingState<FollowUpModel> upState) {
    return switch (upState) {
      Loading() => const SizedBox.shrink(),
      Success(:final response) => UpPanel(
        upData: response,
        dynamicsController: _dynamicsController,
      ),
      Error() => Center(
        child: IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _dynamicsController.onReload,
        ),
      ),
    };
  }

  bool get checkPage =>
      _mainController.navigationBars[0] != .dynamics &&
      _mainController.selectedIndex.value == 0;

  @override
  bool onNotificationType1(UserScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType1(notification);
  }

  @override
  bool onNotificationType2(ScrollNotification notification) {
    if (checkPage) {
      return false;
    }
    return super.onNotificationType2(notification);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);

    Widget? drawer;
    Widget? endDrawer;

    Widget? leading;
    Widget actions;

    Widget child = tabBarView(
      controller: _dynamicsController.tabController,
      children: DynamicsTabType.values
          .map((e) => DynamicsTabPage(dynamicsType: e))
          .toList(),
    );

    switch (upPanelPosition) {
      case .top:
        child = Column(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftFixed:
        child = Row(
          children: [
            upPanelPart(colorScheme),
            Expanded(child: child),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .rightFixed:
        child = Row(
          children: [
            Expanded(child: child),
            upPanelPart(colorScheme),
          ],
        );
        actions = _createDynamicBtn(colorScheme);
      case .leftDrawer:
        drawer = upPanelPart(colorScheme);
        actions = _createDynamicBtn(colorScheme);
        leading = const DrawerButton();
      case .rightDrawer:
        endDrawer = upPanelPart(colorScheme);
        leading = _createDynamicBtn(colorScheme, isRight: false);
        actions = const EndDrawerButton();
    }

    final header = Row(
      children: [
        ?leading,
        Expanded(
          child: Pref.miuixUI
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: MiuixTabStrip(
                    controller: _dynamicsController.tabController,
                    tabs: DynamicsTabType.values.map((e) => e.label).toList(),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    onTap: (_) {
                      if (!_dynamicsController.tabController.indexIsChanging) {
                        _dynamicsController.animateToTop();
                      }
                    },
                  ),
                )
              : TabBar(
            dividerHeight: 0,
            isScrollable: true,
            tabAlignment: .start,
            dividerColor: Colors.transparent,
            labelColor: colorScheme.primary,
            indicatorColor: colorScheme.primary,
            controller: _dynamicsController.tabController,
            unselectedLabelColor: colorScheme.onSurface,
            labelStyle:
                TabBarTheme.of(context).labelStyle?.copyWith(fontSize: 13) ??
                const TextStyle(fontSize: 13),
            tabs: DynamicsTabType.values
                .map((e) => Tab(text: e.label))
                .toList(),
            onTap: (index) {
              if (!_dynamicsController.tabController.indexIsChanging) {
                _dynamicsController.animateToTop();
              }
            },
          ),
        ),
        actions,
      ],
    );

    // Miuix 竖屏：把顶部导航浮到动态流之上，内容从栏下穿过，
    // 顶栏玻璃带对动态流快照采样，得到渐进模糊。
    const headerHeight = 50.0;
    final overlayHeader =
        Pref.miuixUI &&
        MediaQuery.isPortraitOf(context) &&
        upPanelPosition != .top;

    return Scaffold(
      primary: false,
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      appBar: overlayHeader
          ? null
          : PreferredSize(
              preferredSize: const .fromHeight(headerHeight),
              child: header,
            ),
      drawer: drawer,
      endDrawer: endDrawer,
      body: overlayHeader
          ? Stack(
              children: [
                Positioned.fill(
                  child: MiuixLayerBackdropCapture(
                    backdrop: _headerBackdrop,
                    child: onBuild(
                      MiuixScrollInset(top: headerHeight, child: child),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: headerHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(child: _buildHeaderGlass()),
                      header,
                    ],
                  ),
                ),
              ],
            )
          : onBuild(child),
    );
  }

  /// 顶栏玻璃带：库的 OS4 材质采样内容快照，外层 dstIn 渐变让下缘淡出。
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
}
