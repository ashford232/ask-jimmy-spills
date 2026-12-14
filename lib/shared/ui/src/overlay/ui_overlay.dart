import 'dart:async';

import 'package:ask_jimmy/main.dart';
import 'package:flutter/material.dart';

enum UIOverlayType { success, error, warning, info }

class UIOverlay {
  const UIOverlay();

  static OverlayEntry? _entry;

  void show({
    required String title,
    String? message,
    UIOverlayType type = UIOverlayType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Widget? leading,
    Duration duration = const Duration(seconds: 4),
  }) {
    final overlay = router.navigatorKey.currentState?.overlay;
    if (overlay == null) {
      return;
    }
    _entry?.remove();
    _entry = null;

    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (overlayContext) => _AppOverlay(
        title: title,
        message: message,
        type: type,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        additionalWidget: leading,
        onDismiss: () {
          if (identical(_entry, entry)) {
            _entry = null;
          }
          entry.remove();
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

class _AppOverlay extends StatefulWidget {
  const _AppOverlay({
    required this.title,
    this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
    this.additionalWidget,
  });

  final String title;
  final String? message;
  final UIOverlayType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;
  final Widget? additionalWidget;

  @override
  State<_AppOverlay> createState() => _AppOverlayState();
}

class _AppOverlayState extends State<_AppOverlay> {
  Timer? _timer;
  bool _visible = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });

    if (widget.duration > Duration.zero) {
      _timer = Timer(widget.duration, _hide);
    }
  }

  void _hide() {
    if (_closing || !mounted) return;

    _closing = true;
    _timer?.cancel();

    setState(() => _visible = false);

    Future.delayed(const Duration(milliseconds: 220), () {
      widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return Positioned(
      bottom: keyboardHeight + 20,
      right: 12,
      left: 12,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _hide,
            child: AnimatedSlide(
              offset: _visible ? Offset.zero : const Offset(0.08, 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _visible ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 380,
                    minWidth: 300,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.onSurface.withValues(alpha: 0.05),
                        width: 1.75,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (widget.additionalWidget != null) ...[
                                widget.additionalWidget!,
                                const SizedBox(width: 10),
                              ] else
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: colors.surface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if (widget.message != null) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          widget.message!,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                height: 1.4,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          if (widget.actionLabel != null) ...[
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonal(
                                onPressed: widget.onAction == null
                                    ? null
                                    : () {
                                        _hide();
                                        widget.onAction!();
                                      },
                                child: Text(widget.actionLabel!),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
