import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/shell_scope.dart';
import '../theme/app_colors.dart';
import 'bottom_nav.dart';
import 'top_bar.dart';

export '../state/shell_scope.dart' show AppTab;

/// The frame every main tab shares: [TopBar] at the top, [BottomNav] at
/// the bottom, and the screen's own [body] in between.
///
/// Inside the main app, tab taps and the bell go to the main shell
/// automatically; pass [onTabSelected] / [onNotificationsTap] to override.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.currentTab,
    required this.body,
    this.subtitle,
    this.onTabSelected,
    this.onNotificationsTap,
    this.overlay,
    this.background,
  });

  final String title;
  final String? subtitle;
  final AppTab currentTab;
  final Widget body;
  final ValueChanged<AppTab>? onTabSelected;
  final VoidCallback? onNotificationsTap;

  /// Optional widget drawn on top of [body].
  final Widget? overlay;

  /// Optional decoration drawn behind everything, in a Stack that starts at
  /// the top of the screen, e.g. the Status arch. Can be a `Positioned`.
  final Widget? background;

  static final _navItems = [
    for (final tab in AppTab.values)
      BottomNavItem(
        label: tab.label,
        iconAsset: tab.iconAsset,
        icon: tab == AppTab.sensors ? Icons.speed_rounded : null,
        iconSize: tab.iconSize,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    final shell = ShellScope.maybeOf(context);
    final overlay = this.overlay;
    final headerTopPadding = math.max(12.0, insets.top + 8.0);
    const headerBottomPadding = 12.0;
    final headerHeight =
        headerTopPadding + TopBar.contentHeight + headerBottomPadding;
    final content = overlay == null ? body : Stack(children: [body, overlay]);

    return Scaffold(
      backgroundColor: AppColors.surface, // pure white #FFFFFF
      body: Stack(
        children: [
          ?background, // `?` = only added when not null
          Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(top: headerHeight),
                        child: content,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Material(
                        color: AppColors.surface,
                        elevation: 1,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: AppColors.outline),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              20,
                              headerTopPadding,
                              20,
                              headerBottomPadding,
                            ),
                            child: TopBar(
                              title: title,
                              subtitle: subtitle,
                              showUnreadDot: shell?.hasUnread ?? false,
                              onNotificationsTap:
                                  onNotificationsTap ??
                                  shell?.actions.openNotifications,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  math.max(12, insets.bottom + 8),
                ),
                child: BottomNav(
                  items: _navItems,
                  selectedIndex: currentTab.index,
                  onSelected: (i) {
                    final tab = AppTab.values[i];
                    final handler = onTabSelected;
                    if (handler != null) {
                      handler(tab);
                    } else {
                      shell?.actions.selectTab(tab);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
