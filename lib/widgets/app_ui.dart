import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/theme.dart';
import 'ios_widgets.dart';

enum AppButtonStyle { primary, secondary, ghost, danger, inverse }

/// The one button of the app: primary, secondary, ghost and danger variants,
/// with icon and loading state. 52 high (44 when [compact]).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.primary,
    this.loading = false,
    this.expand = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final (bg, fg) = switch (style) {
      AppButtonStyle.primary => (context.tint, context.onTint),
      AppButtonStyle.secondary => (context.tintContainer, context.tint),
      AppButtonStyle.ghost => (Colors.transparent, context.tint),
      AppButtonStyle.danger => (
        context.destructive.withValues(alpha: 0.12),
        context.destructive,
      ),
      AppButtonStyle.inverse => (const Color(0xFFF6F4ED), AppColors.primary),
    };
    final background = enabled || loading ? bg : context.sunken;
    final foreground = enabled || loading ? fg : context.labelTertiary;

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 19, color: foreground),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(color: foreground).copyWith(fontSize: 15),
          ),
        ),
      ],
    );

    return PressableScale(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compact ? 44 : 52),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: background, shape: squircle(14)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 20,
              vertical: 8,
            ),
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Section title (Fraunces, title 2) with an optional "Lihat semua" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpace.margin,
      0,
      AppSpace.margin,
      12,
    ),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppText.title2(color: context.label)),
            ),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  child: Text(
                    actionLabel!,
                    style: AppText.label(color: context.tint),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Status pill: always an icon plus a label, never colour alone.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 12 : 14, color: color),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sansStyle(compact ? 12 : 13, color: color, height: 1.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White card on the ivory page: radius 16, soft forest shadow.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.onTap,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final card = DecoratedBox(
      decoration: ShapeDecoration(
        color: color ?? context.surface,
        shape: squircle(AppRadius.lg),
        shadows: context.cardShadow,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return PressableScale(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: card,
    );
  }
}

/// Title row at the top of a tab root: Fraunces title 1, optional trailing
/// actions, safe area on top. Scrolls away with the content.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.safeTop = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Add the status bar inset above the title (false under an AppBar).
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.margin,
        (safeTop ? MediaQuery.paddingOf(context).top : 0) + 16,
        AppSpace.margin,
        12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.title1(color: context.label),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppText.callout(color: context.labelSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Round 44 icon button used in headers.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.surface,
                shape: BoxShape.circle,
                boxShadow: context.cardShadow,
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icon, size: 21, color: context.label),
              ),
            ),
            if (badge > 0)
              Positioned(top: 0, right: -2, child: CountBadge(count: badge)),
          ],
        ),
      ),
    );
  }
}

/// Small red unread badge.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.2,
        ),
      ),
    );
  }
}

/// Fades and slides its child up once, on first build. Instant when the
/// system asks to reduce motion.
class FadeUp extends StatefulWidget {
  const FadeUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.distance = 14,
  });

  final Widget child;
  final Duration delay;
  final double distance;

  @override
  State<FadeUp> createState() => _FadeUpState();
}

class _FadeUpState extends State<FadeUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: const Cubic(0.2, 0.8, 0.2, 1),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.distance),
          child: child,
        ),
      ),
    );
  }
}

/// Static placeholder block shown while content loads (no looping motion).
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.tintContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(width: width ?? double.infinity, height: height),
    );
  }
}

/// Labelled text field used by every form: label above, white field, hairline
/// border that turns into a forest focus ring.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscure = false,
    this.onToggleObscure,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(label, style: AppText.callout(color: context.label)),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted,
          autocorrect: false,
          style: AppText.body(color: context.label).copyWith(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, size: 20, color: context.labelSecondary),
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    tooltip: obscure ? 'Tampilkan sandi' : 'Sembunyikan sandi',
                    onPressed: onToggleObscure,
                    icon: Icon(
                      obscure ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                      size: 20,
                      color: context.labelSecondary,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Bottom sheet with the app's shape: rounded top, drag handle, safe area.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: builder,
);

/// Confirmation dialog: serif title, message, stacked actions (confirm on
/// top so long labels never get squeezed side by side).
Future<bool> showAppConfirm({
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: Get.context!,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.x2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: serifStyle(20, color: context.label, height: 26 / 20),
              ),
              const SizedBox(height: 8),
              Text(message, style: AppText.body(color: context.labelSecondary)),
              const SizedBox(height: 20),
              AppButton(
                label: confirmLabel,
                style: destructive
                    ? AppButtonStyle.danger
                    : AppButtonStyle.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 4),
              AppButton(
                label: cancelLabel,
                style: AppButtonStyle.ghost,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}
