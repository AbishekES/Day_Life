import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/data_scope.dart';
import '../theme/app_theme.dart';
import '../theme/daylife_colors.dart';

/// Palette for the active theme brightness.
DayLifeColors paletteOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? DayLifeColors.dark
        : DayLifeColors.light;

/// Maps a routine icon key to a Material icon.
IconData iconFor(String key) {
  switch (key) {
    case 'sunrise':
      return Icons.wb_twilight;
    case 'fitness':
    case 'workout':
      return Icons.fitness_center;
    case 'book':
      return Icons.auto_stories;
    case 'moon':
      return Icons.nights_stay;
    case 'brain':
    case 'study':
      return Icons.psychology;
    case 'coffee':
      return Icons.local_cafe;
    case 'alarm':
      return Icons.alarm;
    case 'heart':
      return Icons.favorite;
    case 'work':
      return Icons.work;
    default:
      return Icons.star;
  }
}

/// The routine type presets offered by the routine editor
/// (design: Morning / Night / Study / Workout / Custom).
class RoutinePreset {
  const RoutinePreset({
    required this.key,
    required this.label,
    required this.icon,
    required this.defaultMinutes,
  });

  final String key;
  final String label;
  final String icon;
  final int defaultMinutes;

  static const List<RoutinePreset> all = [
    RoutinePreset(key: 'morning', label: 'Morning', icon: 'sunrise', defaultMinutes: 6 * 60 + 30),
    RoutinePreset(key: 'night', label: 'Night', icon: 'moon', defaultMinutes: 21 * 60 + 30),
    RoutinePreset(key: 'study', label: 'Study', icon: 'brain', defaultMinutes: 17 * 60),
    RoutinePreset(key: 'workout', label: 'Workout', icon: 'fitness', defaultMinutes: 18 * 60),
    RoutinePreset(key: 'custom', label: 'Custom', icon: 'star', defaultMinutes: 8 * 60),
  ];

  static RoutinePreset forKey(String key) =>
      all.firstWhere((p) => p.key == key, orElse: () => all.last);
}

/// Task categories offered across the app (design: Engineering/Work tags).
const List<String> taskCategories = ['Work', 'Home', 'Health', 'Study', 'Personal'];

/// A tonal card with an optional title row, matching the design's surface
/// layering (`surfaceContainerLow` + outline border + 16px radius).
class CardPanel extends StatelessWidget {
  const CardPanel({
    super.key,
    required this.title,
    this.trailing,
    required this.child,
    this.padding = AppTheme.pageMargin,
  });

  final String title;
  final Widget? trailing;
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            SizedBox(height: padding / 2),
            child,
          ],
        ),
      ),
    );
  }
}

/// Empty-state placeholder (icon + title + optional hint).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
  });

  final IconData icon;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: c.surfaceContainerHigh,
              child: Icon(icon, size: 32, color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: c.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A small pill chip carrying a status color + optional icon
/// (status is always paired with shape/label, never color alone).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    required this.label,
    this.icon,
  });

  final String status;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final color = AppTheme.statusColor(c, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 12, color: color),
          if (icon != null) const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular progress ring with a center label (design: "75%" rings).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 72,
    this.lineWidth = 7,
    this.label,
    this.subLabel,
  });

  /// 0.0 .. 1.0
  final double value;
  final double size;
  final double lineWidth;
  final String? label;
  final String? subLabel;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final clamped = value.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: clamped,
            strokeWidth: lineWidth,
            strokeCap: StrokeCap.round,
            backgroundColor: c.surfaceContainerHigh,
            color: c.primary,
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                if (subLabel != null)
                  Text(
                    subLabel!,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: c.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating banner shown while in guest mode (local-only edits).
class GuestBanner extends StatelessWidget {
  const GuestBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = context.read<DataScope>();
    if (!scope.requiresAuthToSave) return const SizedBox.shrink();
    final c = paletteOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        0,
        AppTheme.pageMargin,
        8,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.tertiaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppTheme.cornerMd),
        border: Border.all(color: c.tertiaryContainer.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: c.tertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Guest mode — changes are kept on this device only. Sign in to keep them forever.',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: c.tertiary),
            ),
          ),
        ],
      ),
    );
  }
}

/// A color swatch row picker (used by the event editor).
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({
    super.key,
    required this.colors,
    required this.value,
    required this.onChanged,
  });

  final List<int> colors;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final color in colors)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onChanged(color),
              child: CircleAvatar(
                radius: 13,
                backgroundColor: Color(color),
                child: color == value
                    ? Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
