import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../app/theme.dart';

/// App logo: forest-green rounded square with an open book.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: AppColors.primary,
          shape: squircle(size * 0.28),
          shadows: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.28),
              blurRadius: size * 0.32,
              offset: Offset(0, size * 0.12),
            ),
          ],
        ),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.menu_book_rounded,
            size: size * 0.54,
            color: const Color(0xFFF6F2E9),
          ),
        ),
      ),
    );
  }
}

/// Rounded search field in the brand style. With [onTap] it is a read-only
/// button that opens another screen (home); otherwise it is editable.
class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    this.controller,
    this.hint = 'Judul atau penulis',
    this.onChanged,
    this.onClear,
    this.onTap,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 17, color: context.labelSecondary),
      prefixIcon: Icon(
        CupertinoIcons.search,
        size: 20,
        color: context.labelSecondary,
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 44),
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
      fillColor: context.sunken,
    );

    if (onTap != null) {
      return Semantics(
        button: true,
        label: 'Cari buku',
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AbsorbPointer(
              child: SizedBox(
                height: 44,
                child: TextField(
                  readOnly: true,
                  decoration: decoration,
                  style: TextStyle(fontSize: 17, color: context.label),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: TextStyle(fontSize: 17, color: context.label),
        decoration: decoration.copyWith(
          suffixIcon: controller == null
              ? null
              : ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller!,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          icon: Icon(
                            CupertinoIcons.clear_circled_solid,
                            size: 19,
                            color: context.labelTertiary,
                          ),
                          onPressed: onClear,
                        ),
                ),
        ),
      ),
    );
  }
}
