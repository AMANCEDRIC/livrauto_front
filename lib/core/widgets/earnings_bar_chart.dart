import 'package:flutter/material.dart';
import 'package:livrauto/core/constants/app_colors.dart';
import 'package:livrauto/core/constants/app_spacing.dart';

class EarningsBarChart extends StatelessWidget {
  const EarningsBarChart({
    super.key,
    required this.dailyAmounts,
    this.highlightColor,
    this.baseColor,
  });

  final List<int> dailyAmounts;
  final Color? highlightColor;
  final Color? baseColor;

  @override
  Widget build(BuildContext context) {
    final maxVal = dailyAmounts.fold(1, (a, b) => a > b ? a : b);
    const labels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final today = DateTime.now().weekday; // 1=Mon, 7=Sun

    // Map weekday index (0=Mon..6=Sun) to label index
    final todayIndex = today - 1; // 0-based

    final activeColor = highlightColor ?? AppColors.primaryContainer;
    final inactiveColor = baseColor ?? const Color(0xFFD1FAE5);

    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (i) {
          final amount = i < dailyAmounts.length ? dailyAmounts[i] : 0;
          // i=0 means 6 days ago, i=6 means today
          final daysAgo = 6 - i;
          final barDayOfWeek = (todayIndex - daysAgo) % 7;
          final adjustedIndex = barDayOfWeek < 0 ? barDayOfWeek + 7 : barDayOfWeek;
          final isToday = i == 6;
          final heightFactor = maxVal > 0 ? amount / maxVal : 0.0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                    height: 80 * heightFactor + (amount > 0 ? 8 : 4),
                    decoration: BoxDecoration(
                      color: isToday ? activeColor : inactiveColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    labels[adjustedIndex],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      color: isToday ? activeColor : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
