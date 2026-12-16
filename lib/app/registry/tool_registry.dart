import 'package:flutter/material.dart';

/// Metadata describing an independent tool module in BTool.
class BToolItem {
  const BToolItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
    this.isAvailable = true,
  });

  final String id;
  final String category;
  final String title;
  final String description;
  final IconData icon;
  final String route;
  final bool isAvailable;
}

/// Central registry of all tools available in BTool.
///
/// New tools in Phase 2/3 can be registered here without modifying Home UI.
abstract final class ToolRegistry {
  static const List<BToolItem> tools = [
    BToolItem(
      id: 'badminton_random_team',
      category: 'Badminton Tools',
      title: 'Random Team Generator',
      description: 'Chia đội cầu lông ngẫu nhiên, công bằng lượt ra sân qua nhiều lượt đấu.',
      icon: Icons.sports_tennis_rounded,
      route: '/badminton/session/new',
      isAvailable: true,
    ),
    BToolItem(
      id: 'badminton_match_generator',
      category: 'Badminton Tools',
      title: 'Match Generator',
      description:
          'Ghép cặp đánh đôi 2v2 cân bằng, hạn chế trùng đồng đội và đối thủ.',
      icon: Icons.compare_arrows_rounded,
      route: '/coming-soon/match',
      isAvailable: false,
    ),
    BToolItem(
      id: 'badminton_scoreboard',
      category: 'Badminton Tools',
      title: 'Badminton Scoreboard',
      description: 'Bảng đếm điểm cầu lông 21 điểm nhanh gọn trên sân.',
      icon: Icons.scoreboard_rounded,
      route: '/coming-soon/scoreboard',
      isAvailable: false,
    ),
  ];
}
