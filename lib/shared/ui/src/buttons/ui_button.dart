import 'package:ask_jimmy/main.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:ask_jimmy/shared/utls/extensions.dart';
import 'package:ask_jimmy/theme/app_fonts.dart';
import 'package:flutter/material.dart';

class UIButton {
  const UIButton();

  Widget button({
    void Function()? onPressed,
    String? text,
    ButtonVariant variant = ButtonVariant.primary,
    ButtonSize size = ButtonSize.medium,
    ButtonState state = ButtonState.normal,
    Widget? child,
    Widget? prefix,
    Widget? suffix,
    double radius = 30,
    OutlinedBorder? outlinedBorder,
    MainAxisAlignment childMainAxisAlignment = MainAxisAlignment.start,
  }) {
    final context = router.navigatorKey.currentContext;
    if (context == null) {
      return SizedBox();
    }
    return ElevatedButton(
      style: _getButtonStyle(size).copyWith(
        elevation: WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(
          _getBackgroundColor(context, variant),
        ),
        foregroundColor: WidgetStatePropertyAll(
          _getForegroundColor(context, variant),
        ),
        shape: WidgetStatePropertyAll(
          _getButtonShape(context, variant, radius, outlinedBorder),
        ),
      ),
      onPressed: resolveOnPressed(state, onPressed),
      child: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: childMainAxisAlignment,
        children: [
          if (prefix != null) ...[prefix, const SizedBox(width: 10)],

          Expanded(
            child:
                child ??
                Text(text ?? "Button", style: TextStyle(fontWeight: .bold)),
          ),
          if (suffix != null) ...[const SizedBox(width: 10), suffix],

          if (state == .loading) ...[
            const SizedBox(width: 10),

            UI.loader.loader(
              color: variant == .outline
                  ? Theme.of(context).colorScheme.onSurface
                  : _getBackgroundColor(context, variant).appropriateTextColor,
            ),
          ],
        ],
      ),
    );
  }
}

Color _getBackgroundColor(BuildContext context, ButtonVariant variant) {
  final colors = Theme.of(context).colorScheme;

  switch (variant) {
    case ButtonVariant.primary:
      return colors.primary;

    case ButtonVariant.secondary:
      return colors.secondaryContainer;

    case ButtonVariant.tertiary:
      return colors.surfaceContainerHighest;

    case ButtonVariant.outline:
    case ButtonVariant.link:
      return Colors.transparent;

    case ButtonVariant.destructive:
      return colors.error;

    case ButtonVariant.success:
      return Colors.green;

    case ButtonVariant.icon:
      return colors.surfaceContainerHighest;
  }
}

Color _getForegroundColor(BuildContext context, ButtonVariant variant) {
  final colors = Theme.of(context).colorScheme;

  switch (variant) {
    case ButtonVariant.primary:
      return colors.onPrimary;

    case ButtonVariant.secondary:
      return colors.onSecondaryContainer;

    case ButtonVariant.tertiary:
    case ButtonVariant.icon:
      return colors.onSurface;

    case ButtonVariant.outline:
    case ButtonVariant.link:
      return colors.onSurface;

    case ButtonVariant.destructive:
      return colors.onError;

    case ButtonVariant.success:
      return Colors.white;
  }
}

OutlinedBorder _getButtonShape(
  BuildContext context,
  ButtonVariant variant,
  double radius,
  OutlinedBorder? outlinedBorder,
) {
  switch (variant) {
    case ButtonVariant.icon:
      return const CircleBorder();

    case ButtonVariant.primary:
    case ButtonVariant.secondary:
    case ButtonVariant.tertiary:
    case ButtonVariant.outline:
      return outlinedBorder?.copyWith(
            side: BorderSide(
              width: 1,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.2),
            ),
          ) ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(
              width: 1,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.2),
            ),
          );
    case ButtonVariant.destructive:
    case ButtonVariant.success:
    case ButtonVariant.link:
      return outlinedBorder ??
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
  }
}

void Function()? resolveOnPressed(
  ButtonState? state,
  void Function()? callback,
) {
  return state == .ignore || state == .loading
      ? () {}
      : state == .disable
      ? null
      : callback;
}

ButtonStyle _getButtonStyle(ButtonSize? size) {
  switch (size) {
    case ButtonSize.small:
      return ElevatedButton.styleFrom(
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        textStyle: const TextStyle(fontSize: 12),
      );

    case ButtonSize.large:
      return ElevatedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 16),
      );

    default:
      return ElevatedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 14),
      );
  }
}

enum ButtonSize { small, medium, large }

enum ButtonState { normal, disable, ignore, loading }

enum ButtonVariant {
  primary,
  secondary,
  tertiary,
  outline,
  destructive,
  success,
  icon,
  link,
}
