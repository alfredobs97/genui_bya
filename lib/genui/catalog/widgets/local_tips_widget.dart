import 'package:flutter/material.dart';

class LocalTip {
  final String category;
  final String tip;
  final IconData icon;

  const LocalTip({
    required this.category,
    required this.tip,
    required this.icon,
  });

  factory LocalTip.fromJson(Map<String, dynamic> json) {
    return LocalTip(
      category: json['category']?.toString() ?? 'Tip',
      tip: json['tip']?.toString() ?? '',
      icon: _getIconForCategory(json['category']?.toString() ?? ''),
    );
  }

  static IconData _getIconForCategory(String category) {
    category = category.toLowerCase();
    if (category.contains('food') || category.contains('eat')) return Icons.restaurant;
    if (category.contains('safety')) return Icons.security;
    if (category.contains('trans') || category.contains('move')) return Icons.directions_bus;
    if (category.contains('money') || category.contains('cost')) return Icons.savings;
    if (category.contains('culture') || category.contains('social')) return Icons.theater_comedy;
    return Icons.lightbulb_outline;
  }
}

class LocalTipsWidget extends StatelessWidget {
  final String title;
  final List<LocalTip> tips;

  const LocalTipsWidget({
    super.key,
    required this.title,
    required this.tips,
  });

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();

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
        ...tips.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber[100]!),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.amber,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(tip.icon, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip.category.toUpperCase(),
                            style: TextStyle(
                              color: Colors.amber[900],
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip.tip,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
