import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models/generation_settings.dart';

/// Team size & incomplete-team configuration card.
class TeamSizeSelector extends StatelessWidget {
  const TeamSizeSelector({
    super.key,
    required this.settings,
    required this.activePlayerCount,
    required this.onChanged,
  });

  final GenerationSettings settings;
  final int activePlayerCount;
  final ValueChanged<GenerationSettings> onChanged;

  Future<void> _pickCustomSize(BuildContext context) async {
    final controller =
        TextEditingController(text: settings.teamSize.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Số người mỗi đội',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nhập số >= 2',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed != null && parsed >= 2) {
                Navigator.of(context).pop(parsed);
              }
            },
            child: const Text('Áp dụng'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) {
      onChanged(settings.copyWith(teamSize: value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamSize = settings.teamSize;
    final completeTeams = activePlayerCount ~/ teamSize;
    final remainder = activePlayerCount % teamSize;
    final isCustom = teamSize != 2 && teamSize != 4;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cấu hình chia đội',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Số người mỗi đội',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('2 người / đội'),
                  selected: teamSize == 2,
                  onSelected: (_) =>
                      onChanged(settings.copyWith(teamSize: 2)),
                ),
                ChoiceChip(
                  label: const Text('4 người / đội'),
                  selected: teamSize == 4,
                  onSelected: (_) =>
                      onChanged(settings.copyWith(teamSize: 4)),
                ),
                ChoiceChip(
                  label: Text(isCustom ? 'Tùy chỉnh ($teamSize)' : 'Tùy chỉnh'),
                  selected: isCustom,
                  onSelected: (_) => _pickCustomSize(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dự kiến chia lượt',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$activePlayerCount người → $completeTeams đội hoàn chỉnh'
                    '${remainder > 0 ? ', $remainder người dư' : ''}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (remainder >= 2) ...[
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: settings.allowIncompleteTeam,
                onChanged: (val) =>
                    onChanged(settings.copyWith(allowIncompleteTeam: val)),
                title: const Text(
                  'Ghép người dư thành 1 đội thiếu',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text(
                  'Mặc định người dư sẽ nghỉ lượt này và được ưu tiên ở lượt sau.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
