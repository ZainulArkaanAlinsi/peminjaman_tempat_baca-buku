import 'package:flutter/cupertino.dart';

import '../app/theme.dart';
import 'app_ui.dart';

/// Centered icon, serif title, message and an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.tintContainer,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 80,
                height: 80,
                child: Icon(icon, size: 34, color: context.tint),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.title2(color: context.label),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.body(color: context.labelSecondary),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 20),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
                compact: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error with a "Coba lagi" button.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: CupertinoIcons.wifi_slash,
    title: 'Tidak bisa memuat',
    message: message,
    actionLabel: 'Coba lagi',
    onAction: onRetry,
  );
}

/// Placeholder list rows (cover + text lines) for loading screens.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
      child: Column(
        children: [
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(
                    width: 64,
                    height: 96,
                    radius: AppRadius.cover,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SkeletonBox(height: 16),
                        SizedBox(height: 8),
                        SkeletonBox(width: 120, height: 12),
                        SizedBox(height: 14),
                        SkeletonBox(width: 80, height: 20, radius: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Placeholder two-column grid for the catalogue and home shelves.
class GridSkeleton extends StatelessWidget {
  const GridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 16.0;
        final w = (c.maxWidth - AppSpace.margin * 2 - gap) / 2;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.margin),
          child: Wrap(
            spacing: gap,
            runSpacing: 24,
            children: [
              for (var i = 0; i < 4; i++)
                SizedBox(
                  width: w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        width: w,
                        height: w * 1.5,
                        radius: AppRadius.cover,
                      ),
                      const SizedBox(height: 10),
                      const SkeletonBox(height: 14),
                      const SizedBox(height: 6),
                      const SkeletonBox(width: 80, height: 12),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
