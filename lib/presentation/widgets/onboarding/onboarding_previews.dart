// Onboarding Preview Widgets

import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/app_enums.dart';

/// Preview for Slide 1: Home Dashboard
Widget buildHomePreview(BuildContext context) {
  final theme = Theme.of(context);
  final ext = theme.extension<DayLifeThemeExtension>()!;

  return Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ext.primaryCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.wb_sunny_outlined,
                    color: ext.primaryCyan,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Monday, December 17',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildStatChip(
                  context,
                  '6 of 8',
                  'Tasks Done',
                  ext.softGreen,
                  Icons.check_circle_outline,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  context,
                  '2h 30m',
                  'Focus Time',
                  ext.primaryCyan,
                  Icons.timer_outlined,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  context,
                  '85%',
                  'Routines',
                  ext.softPurple,
                  Icons.repeat_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Morning Routine',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '75%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ext.warmAmber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: 0.75,
                    strokeWidth: 6,
                    backgroundColor: theme.dividerColor,
                    valueColor: AlwaysStoppedAnimation<Color>(ext.warmAmber),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '3/4',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'complete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildRoutineStep(true, ext.softGreen),
                const SizedBox(width: 8),
                _buildRoutineStep(true, ext.primaryCyan),
                const SizedBox(width: 8),
                _buildRoutineStep(true, ext.softPurple),
                const SizedBox(width: 8),
                _buildRoutineStep(false, theme.dividerColor),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Up Next',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildUpNextItem(
              context,
              '09:00 AM',
              'Team Standup',
              ext.primaryCyan,
              TaskStatus.inProgress,
            ),
            const SizedBox(height: 10),
            _buildUpNextItem(
              context,
              '10:30 AM',
              'Design Review',
              ext.warmAmber,
              TaskStatus.upcoming,
            ),
            const SizedBox(height: 10),
            _buildUpNextItem(
              context,
              '12:00 PM',
              'Lunch Break',
              ext.softGreen,
              TaskStatus.upcoming,
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _buildStatChip(
  BuildContext context,
  String value,
  String label,
  Color color,
  IconData icon,
) {
  final theme = Theme.of(context);

  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
  );
}

Widget _buildRoutineStep(bool completed, Color color) {
  return Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: completed ? color.withValues(alpha: 0.2) : Colors.transparent,
      border: Border.all(color: color, width: 1.5),
    ),
    child: completed ? Icon(Icons.check, size: 14, color: color) : null,
  );
}

Widget _buildUpNextItem(
  BuildContext context,
  String time,
  String title,
  Color color,
  TaskStatus status,
) {
  final theme = Theme.of(context);
  final ext = theme.extension<DayLifeThemeExtension>()!;
  final statusColor = ext.statusColors[status] ?? color;
  final statusLabel = switch (status) {
    TaskStatus.inProgress => 'Active',
    TaskStatus.completed => 'Done',
    TaskStatus.missed => 'Missed',
    TaskStatus.skipped => 'Skipped',
    TaskStatus.upcoming => 'Next',
  };

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: theme.scaffoldBackgroundColor.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: theme.dividerColor),
    ),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 30,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            statusLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Preview for Slide 2: Daily Schedule (Timeline)
Widget buildTimelinePreview(BuildContext context) {
  final theme = Theme.of(context);
  final ext = theme.extension<DayLifeThemeExtension>()!;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: theme.dividerColor),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.schedule_outlined, color: ext.primaryCyan, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Today\'s Timeline',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ext.primaryCyan.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'LIVE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: ext.primaryCyan,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTimelineRow(
          context,
          '07:30',
          'Morning Workout',
          'Completed',
          ext.statusColors[TaskStatus.completed] ?? ext.softGreen,
        ),
        const SizedBox(height: 12),
        _buildNowIndicator(context, '09:45', ext.primaryCyan),
        const SizedBox(height: 12),
        _buildTimelineRow(
          context,
          '09:30',
          'Deep Work Sprint',
          'In Progress',
          ext.statusColors[TaskStatus.inProgress] ?? ext.primaryCyan,
          isActive: true,
        ),
        const SizedBox(height: 12),
        _buildTimelineRow(
          context,
          '11:00',
          'Product Sync',
          'Upcoming',
          ext.statusColors[TaskStatus.upcoming] ?? ext.warmAmber,
        ),
        const SizedBox(height: 12),
        _buildTimelineRow(
          context,
          '01:00',
          'Study Session',
          'Upcoming',
          ext.softPurple,
        ),
      ],
    ),
  );
}

Widget _buildTimelineRow(
  BuildContext context,
  String time,
  String title,
  String status,
  Color color, {
  bool isActive = false,
}) {
  final theme = Theme.of(context);

  return Row(
    children: [
      SizedBox(
        width: 44,
        child: Text(
          time,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isActive ? color : theme.colorScheme.onSurfaceVariant,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isActive ? 0.16 : 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: color.withValues(alpha: isActive ? 0.5 : 0.2),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _buildNowIndicator(BuildContext context, String time, Color color) {
  final theme = Theme.of(context);

  return Row(
    children: [
      SizedBox(
        width: 44,
        child: Text(
          time,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.5),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
      Expanded(child: Container(height: 2, color: color)),
    ],
  );
}

/// Preview for Slide 3: Smart Calendar Planning
Widget buildCalendarPreview(BuildContext context) {
  final theme = Theme.of(context);
  final ext = theme.extension<DayLifeThemeExtension>()!;

  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  const dates = ['15', '16', '17', '18', '19', '20', '21'];
  final dotColors = [
    ext.softGreen,
    ext.primaryCyan,
    ext.softPurple,
    ext.warmAmber,
    ext.softGreen,
    ext.primaryCyan,
    ext.neutralGray,
  ];

  return Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'December 2026',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 6,
                children: [
                  _buildViewChip(context, 'Day', false, ext.softPurple),
                  _buildViewChip(context, 'Week', true, ext.softPurple),
                  _buildViewChip(context, 'Month', false, ext.softPurple),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(days.length, (index) {
                final isSelected = index == 2;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ext.softPurple.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? Border.all(color: ext.softPurple)
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          days[index],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dates[index],
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? ext.softPurple
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: dotColors[index],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          children: [
            _buildCalendarReminderRow(
              context,
              Icons.repeat_rounded,
              'Morning Routine',
              'Every day · 07:00 AM',
              ext.softPurple,
            ),
            const SizedBox(height: 10),
            _buildCalendarReminderRow(
              context,
              Icons.alarm_rounded,
              'Smart Wake Alarm',
              'Mon–Fri · 06:30 AM',
              ext.warmAmber,
            ),
            const SizedBox(height: 10),
            _buildCalendarReminderRow(
              context,
              Icons.notifications_active_outlined,
              'Hydration Reminder',
              'Every 2 hours',
              ext.primaryCyan,
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _buildViewChip(
  BuildContext context,
  String label,
  bool isSelected,
  Color color,
) {
  final theme = Theme.of(context);

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: isSelected ? color : theme.dividerColor),
    ),
    child: Text(
      label,
      style: theme.textTheme.labelSmall?.copyWith(
        color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
  );
}

Widget _buildCalendarReminderRow(
  BuildContext context,
  IconData icon,
  String title,
  String subtitle,
  Color color,
) {
  final theme = Theme.of(context);

  return Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ],
  );
}

/// Preview for Slide 4: Track Your Progress (Stats)
Widget buildStatsPreview(BuildContext context) {
  final theme = Theme.of(context);
  final ext = theme.extension<DayLifeThemeExtension>()!;

  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  const values = [0.65, 0.85, 0.9, 0.72, 1.0, 0.55, 0.8];
  const heatmapLevels = [2, 3, 3, 1, 3, 2, 3, 3, 2, 3, 1, 2, 3, 3];

  return Column(
    children: [
      Row(
        children: [
          _buildStatChip(
            context,
            '87%',
            'Weekly Rate',
            ext.softGreen,
            Icons.trending_up_rounded,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            context,
            '12 Days',
            'Best Streak',
            ext.warmAmber,
            Icons.local_fire_department_outlined,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            context,
            '18h',
            'Focus Time',
            ext.primaryCyan,
            Icons.timer_outlined,
          ),
        ],
      ),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Completion',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 76,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(days.length, (index) {
                  final barHeight = 52 * values[index];
                  final isPeak = values[index] >= 0.9;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 16,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: isPeak
                                ? ext.softGreen
                                : ext.softGreen.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[index],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Routine Consistency',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: heatmapLevels.map((level) {
                final alpha = switch (level) {
                  3 => 0.9,
                  2 => 0.5,
                  _ => 0.2,
                };
                return Expanded(
                  child: Container(
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: ext.softGreen.withValues(alpha: alpha),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    ],
  );
}
