import 'package:flutter/material.dart';

class QuickStat {
  final String label;
  final String value;
  final IconData icon;

  const QuickStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  factory QuickStat.fromJson(Map<String, dynamic> json) {
    return QuickStat(
      label: json['label']?.toString() ?? 'Fact',
      value: json['value']?.toString() ?? '--',
      icon: _getIconForLabel(json['label']?.toString() ?? ''),
    );
  }

  static IconData _getIconForLabel(String label) {
    label = label.toLowerCase();
    if (label.contains('curr') || label.contains('money')) return Icons.payments;
    if (label.contains('lang')) return Icons.translate;
    if (label.contains('pop')) return Icons.people;
    if (label.contains('time')) return Icons.access_time;
    if (label.contains('best') || label.contains('visit')) return Icons.calendar_month;
    if (label.contains('volt') || label.contains('plug')) return Icons.power;
    return Icons.info_outline;
  }
}

class QuickStatsWidget extends StatelessWidget {
  final String title;
  final List<QuickStat> stats;

  const QuickStatsWidget({
    super.key,
    required this.title,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(stat.icon, size: 18, color: Colors.blueAccent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stat.label,
                          style: TextStyle(color: Colors.grey[500], fontSize: 10, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          stat.value,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
