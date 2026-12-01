import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'pressable.dart';

/// One tab in [BottomNav]: either a single-colour PNG ([iconAsset]) or a
/// Material [icon]. Either way it gets tinted.
class BottomNavItem {
  const BottomNavItem({
    required this.label,
    required this.iconSize,
    this.iconAsset,
    this.icon,
  }) : assert(iconAsset != null || icon != null);

  final String label; // read out by screen readers
  final String? iconAsset;
  final IconData? icon;
  final double iconSize; // each Figma icon has its own size
}

/// The red navigation bar at the bottom of the screen.
/// The selected tab sits in a white tile with a red icon and label.
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<BottomNavItem> items;
  final int selectedIndex;

  /// Called with the tapped tab's index. `ValueChanged<int>` = a function
  /// that takes an int.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          // `for` inside a list builds one child per item.
          for (var i = 0; i < items.length; i++)
            Expanded(child: _buildTab(items[i], i == selectedIndex, i)),
        ],
      ),
    );
  }

  Widget _buildTab(BottomNavItem item, bool selected, int index) {
    final color = selected ? AppColors.brand : AppColors.onBrand;
    final iconSize = item.iconSize > 21 ? 21.0 : item.iconSize;
    final asset = item.iconAsset;
    final Widget icon = asset != null
        ? Image.asset(
            asset,
            width: iconSize,
            height: iconSize,
            color: color,
            colorBlendMode: BlendMode.srcIn,
          )
        : Icon(item.icon, size: iconSize, color: color);

    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: () => onSelected(index),
        semanticLabel: item.label,
        child: Center(
          child: Container(
            height: 59,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? AppColors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: color,
                      fontSize: 9.5,
                      height: 1,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
