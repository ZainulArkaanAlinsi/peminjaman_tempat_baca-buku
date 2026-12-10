import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../app/theme.dart';

/// Tactile press state: scales to 0.97 and dims slightly, like iOS cells.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? 0.97 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _pressed ? 0.85 : 1,
            duration: const Duration(milliseconds: 160),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Inset grouped section (Settings style): white rounded block on the grouped
/// background, rows split by hairlines that start after the leading icon.
class InsetGroup extends StatelessWidget {
  const InsetGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = 16,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<Widget> children;
  final String? header;
  final String? footer;
  final double dividerIndent;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Padding(
            padding: EdgeInsetsDirectional.only(start: dividerIndent),
            child: Container(height: 0.5, color: context.separator),
          ),
        );
      }
    }

    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                header!.toUpperCase(),
                style: TextStyle(
                  fontSize: 13,
                  color: context.labelSecondary,
                  letterSpacing: -0.08,
                ),
              ),
            ),
          ClipRSuperellipse(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              color: context.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                footer!,
                style: TextStyle(fontSize: 13, color: context.labelSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row inside an [InsetGroup]. Minimum height 44 (HIG touch target).
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    final chevron = showChevron ?? (onTap != null && !destructive);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          color: destructive
                              ? context.destructive
                              : context.label,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.labelSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                if (chevron) ...[
                  const SizedBox(width: 6),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: 16,
                    color: context.labelTertiary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Coloured squircle icon used as the leading element of a [GroupRow].
class SquircleIcon extends StatelessWidget {
  const SquircleIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 29,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: squircle(size * 0.24)),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: size * 0.62, color: Colors.white),
      ),
    );
  }
}

/// iOS-style alert with a cancel action and one main action.
Future<bool> showIosConfirm({
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final result = await showCupertinoDialog<bool>(
    context: Get.context!,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: destructive,
          isDefaultAction: !destructive,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Short floating notice at the top, styled like an iOS banner.
class AppToast {
  AppToast._();

  static void show(String message, {String? title, bool isError = false}) {
    if (isError) {
      HapticFeedback.mediumImpact();
    }
    final ctx = Get.context;
    final dark = ctx != null && Theme.of(ctx).brightness == Brightness.dark;
    Get.snackbar(
      title ?? '',
      message,
      titleText: title == null ? const SizedBox.shrink() : null,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      borderRadius: 14,
      backgroundColor: dark ? AppColors.elevatedDark : AppColors.surface,
      colorText: dark ? AppColors.inkDark : AppColors.ink,
      barBlur: 20,
      boxShadows: const [
        BoxShadow(
          color: Color(0x1F1C1B19),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ],
      icon: Icon(
        isError
            ? CupertinoIcons.exclamationmark_circle_fill
            : CupertinoIcons.checkmark_circle_fill,
        color: isError
            ? (dark ? AppColors.dangerDark : AppColors.danger)
            : (dark ? AppColors.successDark : AppColors.success),
      ),
      shouldIconPulse: false,
      duration: const Duration(milliseconds: 2400),
      animationDuration: const Duration(milliseconds: 300),
    );
  }
}

/// Borderless text field for iOS-style forms inside an [InsetGroup].
class GroupTextField extends StatelessWidget {
  const GroupTextField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.obscure = false,
    this.onToggleObscure,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String placeholder;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              autofillHints: autofillHints,
              onSubmitted: onSubmitted,
              autocorrect: false,
              style: TextStyle(fontSize: 17, color: context.label),
              decoration: InputDecoration(
                hintText: placeholder,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          if (onToggleObscure != null)
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(44, 44),
              onPressed: onToggleObscure,
              child: Icon(
                obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                size: 20,
                color: context.labelSecondary,
                semanticLabel: obscure
                    ? 'Tampilkan sandi'
                    : 'Sembunyikan sandi',
              ),
            ),
        ],
      ),
    );
  }
}
