import 'package:flutter/material.dart';

/// Quick single-player input bar with bulk-paste trigger.
class QuickAddPlayerBar extends StatefulWidget {
  const QuickAddPlayerBar({
    super.key,
    required this.onAddSingle,
    required this.onBulkPaste,
  });

  final ValueChanged<String> onAddSingle;
  final VoidCallback onBulkPaste;

  @override
  State<QuickAddPlayerBar> createState() => _QuickAddPlayerBarState();
}

class _QuickAddPlayerBarState extends State<QuickAddPlayerBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onAddSingle(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              hintText: 'Nhập tên người chơi rồi nhấn Enter...',
              prefixIcon: Icon(Icons.person_add_alt_1_rounded),
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _submit,
          child: const Text('Thêm'),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: widget.onBulkPaste,
          icon: const Icon(Icons.content_paste_rounded, size: 18),
          label: const Text('Dán'),
        ),
      ],
    );
  }
}
