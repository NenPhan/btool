import 'package:flutter/material.dart';

import '../../domain/models/player.dart';

/// Displays a player with appearance count badge, active toggle, edit, and delete.
class PlayerListTile extends StatelessWidget {
  const PlayerListTile({
    super.key,
    required this.player,
    required this.appearanceCount,
    required this.onToggleActive,
    required this.onRename,
    required this.onDelete,
  });

  final Player player;
  final int appearanceCount;
  final VoidCallback onToggleActive;
  final ValueChanged<String> onRename;
  final VoidCallback onDelete;

  Future<void> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: player.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Đổi tên người chơi',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (val) => Navigator.of(context).pop(val.trim()),
          decoration: const InputDecoration(labelText: 'Tên mới'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty && newName != player.name) {
      onRename(newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = player.isActive;
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: isActive ? colors.surface : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 20,
          backgroundColor:
              isActive ? colors.primaryContainer : colors.outlineVariant,
          child: Text(
            player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: isActive
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
        title: Text(
          player.name,
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: isActive ? colors.onSurface : colors.onSurfaceVariant,
            decoration: isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Text(
          isActive
              ? '$appearanceCount lượt ra sân'
              : 'Tạm nghỉ ($appearanceCount lượt)',
          style: TextStyle(
            fontSize: 13.5,
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: isActive ? 'Đánh dấu tạm nghỉ' : 'Kích hoạt lại',
              icon: Icon(
                isActive
                    ? Icons.pause_circle_outline_rounded
                    : Icons.play_circle_outline_rounded,
                size: 22,
                color: colors.onSurfaceVariant,
              ),
              onPressed: onToggleActive,
            ),
            IconButton(
              tooltip: 'Đổi tên',
              icon: Icon(
                Icons.edit_outlined,
                size: 21,
                color: colors.onSurfaceVariant,
              ),
              onPressed: () => _showRenameDialog(context),
            ),
            IconButton(
              tooltip: 'Xóa',
              icon: Icon(
                Icons.close_rounded,
                size: 22,
                color: colors.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
