import 'package:flutter/painting.dart';

import '../models/device_status.dart';
import 'app_colors.dart';

/// The colours and name for one risk level, so every widget shows a level
/// the same way. A level is never shown by colour alone: the icon and the
/// title also change.
class LevelStyle {
  const LevelStyle._({
    required this.label,
    required this.container,
    required this.onContainer,
    required this.strong,
    required this.glow,
  });

  final String label; // "Stable", "Watch", …
  final Color container; // chip / badge background
  final Color onContainer; // text on [container]
  final Color strong; // accent: hero icon, warning values
  final Color glow; // dome behind the status icon

  static const _stable = LevelStyle._(
    label: 'Stable',
    container: AppColors.stableContainer,
    onContainer: AppColors.stableOn,
    strong: AppColors.stableOn,
    glow: AppColors.heroGlow,
  );
  static const _watch = LevelStyle._(
    label: 'Watch',
    container: AppColors.watchContainer,
    onContainer: AppColors.watchOn,
    strong: AppColors.watchStrong,
    glow: AppColors.watchContainer,
  );
  static const _high = LevelStyle._(
    label: 'High',
    container: AppColors.highContainer,
    onContainer: AppColors.highOn,
    strong: AppColors.highContainer,
    glow: AppColors.highGlow,
  );
  static const _critical = LevelStyle._(
    label: 'Critical',
    container: AppColors.criticalContainer,
    onContainer: AppColors.criticalOn,
    strong: AppColors.criticalContainer,
    glow: AppColors.criticalGlow,
  );

  static LevelStyle of(StatusLevel level) => switch (level) {
    StatusLevel.stable => _stable,
    StatusLevel.watch => _watch,
    StatusLevel.high => _high,
    StatusLevel.critical => _critical,
  };
}

class SeismicStyle {
  const SeismicStyle._({required this.color, required this.container});

  final Color color;
  final Color container;

  static const _normal = SeismicStyle._(
    color: AppColors.seismicNormal,
    container: Color(0xFFE8F5E9),
  );
  static const _light = SeismicStyle._(
    color: AppColors.seismicLight,
    container: Color(0xFFE3F2FD),
  );
  static const _moderate = SeismicStyle._(
    color: AppColors.seismicModerate,
    container: Color(0xFFFFF8E1),
  );
  static const _strong = SeismicStyle._(
    color: AppColors.seismicStrong,
    container: Color(0xFFFFF3E0),
  );
  static const _severe = SeismicStyle._(
    color: AppColors.seismicSevere,
    container: Color(0xFFFFEBEE),
  );

  static SeismicStyle of(SeismicLevel level) => switch (level) {
    SeismicLevel.normal => _normal,
    SeismicLevel.light => _light,
    SeismicLevel.moderate => _moderate,
    SeismicLevel.strong => _strong,
    SeismicLevel.severe => _severe,
  };
}
