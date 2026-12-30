import 'package:material_ui/material_ui.dart';

import '../../app/theme/fw_colors.dart';
import '../../app/theme/fw_spacing.dart';

/// "Load more" footer for cursor-paged lists (F03, F05, E02).
///
/// Owns its own loading and failed state, so the list above it never flips to
/// a full-screen spinner or error. A failed load keeps the loaded items and
/// turns the button into a retry with a short message.
class FwLoadMore extends StatefulWidget {
  const FwLoadMore({
    super.key,
    required this.onLoadMore,
    required this.label,
    required this.errorLabel,
  });

  static const buttonKey = Key('fw-load-more');

  /// Fetches the next page. Throw to show the retry state.
  final Future<void> Function() onLoadMore;
  final String label;
  final String errorLabel;

  @override
  State<FwLoadMore> createState() => _FwLoadMoreState();
}

class _FwLoadMoreState extends State<FwLoadMore> {
  bool _loading = false;
  bool _failed = false;

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    var failed = false;
    try {
      await widget.onLoadMore();
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FwSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failed) ...[
            Text(
              widget.errorLabel,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: FwColors.danger),
            ),
            const SizedBox(height: FwSpacing.s2),
          ],
          OutlinedButton(
            key: FwLoadMore.buttonKey,
            onPressed: _loading ? null : _load,
            style: OutlinedButton.styleFrom(
              foregroundColor: FwColors.forest,
              side: const BorderSide(color: FwColors.line),
              minimumSize: const Size.fromHeight(FwSpacing.touchTarget),
            ),
            child: _loading
                ? const SizedBox.square(
                    dimension: FwSpacing.s5,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.label),
          ),
        ],
      ),
    );
  }
}
