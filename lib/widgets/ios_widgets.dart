import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../app/theme.dart';

/// Tactile press state: scales to 0.98 and dims slightly. With reduced motion
/// the transform is skipped and only the opacity changes.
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
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? 0.98 : 1,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 150),
          curve: const Cubic(0.2, 0.8, 0.2, 1),
          child: AnimatedOpacity(
            opacity: _pressed ? 0.88 : 1,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 150),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Grouped section: overline header, white rounded block with a soft shadow,
/// rows split by hairlines that start after the leading icon.
class InsetGroup extends StatelessWidget {
  const InsetGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = 16,
    this.margin = const EdgeInsets.symmetric(horizontal: AppSpace.margin),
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
            child: Container(height: 1, color: context.separator),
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
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Semantics(
                header: true,
                child: Text(
                  header!.toUpperCase(),
                  style: AppText.overline(color: context.labelSecondary),
                ),
              ),
            ),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: context.surface,
              shape: squircle(AppRadius.lg),
              shadows: context.cardShadow,
            ),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: rows,
                ),
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                footer!,
                style: AppText.caption(color: context.labelSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// One row inside an [InsetGroup]. Minimum height 48 (touch target).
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
          constraints: const BoxConstraints(minHeight: 48),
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
                        style: sansStyle(
                          15,
                          weight: FontWeight.w500,
                          height: 20 / 15,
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
                          style: AppText.caption(color: context.labelSecondary),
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
                    size: 15,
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

/// Tinted rounded icon tile used as the leading element of a [GroupRow] and
/// for quick actions. The tile takes a 12% wash of [color].
class SquircleIcon extends StatelessWidget {
  const SquircleIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 34,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.13),
        shape: squircle(size * 0.3),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: size * 0.56, color: color),
      ),
    );
  }
}

/// Short floating notice at the top.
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
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      borderRadius: AppRadius.lg,
      backgroundColor: dark ? AppColors.elevatedDark : AppColors.surface,
      colorText: dark ? AppColors.inkDark : AppColors.ink,
      barBlur: 0,
      boxShadows: const [
        BoxShadow(
          color: Color(0x2E193F2D),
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
