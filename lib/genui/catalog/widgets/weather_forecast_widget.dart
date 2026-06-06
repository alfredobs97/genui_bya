import 'package:flutter/material.dart';

class ForecastDay {
  final String day;
  final String condition;
  final String tempHigh;
  final String tempLow;
  final IconData icon;

  const ForecastDay({
    required this.day,
    required this.condition,
    required this.tempHigh,
    required this.tempLow,
    required this.icon,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      day: json['day']?.toString() ?? '...',
      condition: json['condition']?.toString() ?? 'Unknown',
      tempHigh: json['tempHigh']?.toString() ?? '--',
      tempLow: json['tempLow']?.toString() ?? '--',
      icon: _getIconForCondition(json['condition']?.toString() ?? ''),
    );
  }

  static IconData _getIconForCondition(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('sun') || condition.contains('clear')) return Icons.wb_sunny;
    if (condition.contains('cloud')) return Icons.cloud;
    if (condition.contains('rain')) return Icons.beach_access; // Umbrella alternative
    if (condition.contains('snow')) return Icons.ac_unit;
    if (condition.contains('storm')) return Icons.thunderstorm;
    return Icons.wb_cloudy;
  }
}

class WeatherForecastWidget extends StatelessWidget {
  final String title;
  final List<ForecastDay> forecast;

  const WeatherForecastWidget({
    super.key,
    required this.title,
    required this.forecast,
  });

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) return const SizedBox.shrink();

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
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: forecast.asMap().entries.map((entry) {
                final index = entry.key;
                final day = entry.value;
                final isLast = index == forecast.length - 1;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              day.day,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                Icon(day.icon, size: 20, color: Colors.blueAccent),
                                const SizedBox(width: 8),
                                Text(
                                  day.condition,
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            day.tempHigh,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            day.tempLow,
                            style: TextStyle(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast) Divider(color: Colors.grey[200]),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
