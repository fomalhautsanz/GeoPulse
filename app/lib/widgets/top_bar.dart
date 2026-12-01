import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import 'pressable.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.onNotificationsTap,
    this.showNotifications = true,
    this.showUnreadDot = false,
  });

  static const double contentHeight = 82;

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onNotificationsTap;
  final bool showNotifications;
  final bool showUnreadDot;

  @override
  Widget build(BuildContext context) {
    final back = onBack;

    return SizedBox(
      height: contentHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 34,
            child: Row(
              children: [
                if (back != null) ...[
                  Pressable(
                    onTap: back,
                    semanticLabel: 'Back',
                    child: const SizedBox(
                      width: 30,
                      height: 34,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 28,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                SvgPicture.asset(
                  'assets/icons/logo.svg',
                  width: 30,
                  height: 30,
                  semanticsLabel: 'GeoPulse logo',
                ),
                const SizedBox(width: 9),
                const Text(
                  'GeoPulse',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (showNotifications)
                  Pressable(
                    onTap: onNotificationsTap,
                    semanticLabel: showUnreadDot
                        ? 'Notifications, unread'
                        : 'Notifications',
                    child: SizedBox(
                      width: 38,
                      height: 34,
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              'assets/icons/bell.png',
                              width: 23,
                              height: 23,
                              color: AppColors.brand,
                              colorBlendMode: BlendMode.srcIn,
                            ),
                            if (showUnreadDot)
                              Positioned(
                                right: -1,
                                top: -1,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppColors.unreadDot,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.surface,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 20,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
