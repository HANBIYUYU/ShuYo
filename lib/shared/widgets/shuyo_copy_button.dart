import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/shuyo_theme.dart';

/// A compact icon button that copies a short value to the clipboard and
/// confirms the result with a SnackBar.
///
/// [label] is the user-facing name of the value, used for both the tooltip
/// (`复制课程号`) and the confirmation (`课程号已复制`).
class ShuYoCopyButton extends StatelessWidget {
  const ShuYoCopyButton({
    super.key,
    required this.text,
    required this.label,
    this.iconSize = 16,
  })  : assert(text != ''),
        assert(label != '');

  /// The exact text placed on the clipboard.
  final String text;

  /// The user-facing name of the copied value, such as `课程号`.
  final String label;

  final double iconSize;

  Future<void> _copy(BuildContext context) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on Object {
      if (context.mounted) _showMessage(context, '复制失败，请稍后重试');
      return;
    }
    if (!context.mounted) return;
    _showMessage(context, '$label已复制');
  }

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shuyoColors;
    return IconButton(
      tooltip: '复制$label',
      onPressed: () => _copy(context),
      icon: Icon(
        Icons.copy_outlined,
        size: iconSize,
        color: colors.textSecondary,
      ),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    );
  }
}
