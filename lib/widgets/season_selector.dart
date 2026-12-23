import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_theme.dart';

class SeasonSelector extends StatelessWidget {
  final String? selectedSeason;
  final Function(String) onSeasonSelected;

  const SeasonSelector({
    super.key,
    required this.selectedSeason,
    required this.onSeasonSelected,
  });

  @override
  Widget build(BuildContext context) {
    final seasons = ['monsoon', 'summer', 'winter'];
    final seasonIcons = {
      'monsoon': Icons.water_drop,
      'summer': Icons.wb_sunny,
      'winter': Icons.ac_unit,
    };
    final seasonColors = {
      'monsoon': const Color(0xFF2196F3),
      'summer': const Color(0xFFFF9800),
      'winter': const Color(0xFF03A9F4),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.getCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'start_screen.season'.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Row(
            children: seasons.map((season) {
              final isSelected = selectedSeason == season;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => onSeasonSelected(season),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? seasonColors[season]!.withOpacity(0.2)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? seasonColors[season]!
                              : Colors.grey.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            seasonIcons[season],
                            color: isSelected
                                ? seasonColors[season]
                                : Colors.grey.shade600,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'seasons.$season'.tr(),
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? seasonColors[season]
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

