import 'package:flutter/material.dart';

import '../core/theme.dart';

class ResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const ResultCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isShop = data.containsKey('distance_km');
    final subtitle = isShop
        ? '${data['distance_km']} km  •  ★ ${data['rating']}'
        : '₹${data['price']}';

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isShop ? Icons.store : Icons.fastfood, color: AppColors.green),
          const SizedBox(height: 8),
          Text(
            data['name'] ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppColors.green)),
        ],
      ),
    );
  }
}
