import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Dialog allowing users to paste multiple player names (one per line).
class BulkPasteResult {
  const BulkPasteResult({
    required this.names,
    required this.autoSuffixDuplicates,
  });

  final List<String> names;
  final bool autoSuffixDuplicates;
}

Future<BulkPasteResult?> showBulkPasteDialog(BuildContext context) {
  return showDialog<BulkPasteResult>(
    context: context,
    builder: (context) => const _BulkPasteDialog(),
  );
}

class _BulkPasteDialog extends StatefulWidget {
  const _BulkPasteDialog();

  @override
  State<_BulkPasteDialog> createState() => _BulkPasteDialogState();
}

class _BulkPasteDialogState extends State<_BulkPasteDialog> {
  final _controller = TextEditingController();
  bool _autoSuffixDuplicates = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> get _parsedNames => _controller.text
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    final count = _parsedNames.length;

    return AlertDialog(
      title: const Text(
        'Dán danh sách người chơi',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nhập hoặc dán mỗi tên trên một dòng. Dòng trống sẽ tự động bỏ qua.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 8,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'An\nBình\nChi\nDũng...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _autoSuffixDuplicates,
              onChanged: (val) => setState(() => _autoSuffixDuplicates = val),
              title: const Text(
                'Tự động đánh số nếu trùng tên',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'VD: Minh → Minh (2). Tắt để bỏ qua tên trùng.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: count == 0
              ? null
              : () => Navigator.of(context).pop(
                    BulkPasteResult(
                      names: _parsedNames,
                      autoSuffixDuplicates: _autoSuffixDuplicates,
                    ),
                  ),
          child: Text('Thêm $count người'),
        ),
      ],
    );
  }
}
