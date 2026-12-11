import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../app/theme.dart';

/// App logo: forest-green rounded square with an open book.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72, this.inverse = false});

  final double size;

  /// Ivory tile with a forest book, for use on forest backgrounds.
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: inverse ? const Color(0xFFF6F4ED) : AppColors.primary,
          shape: squircle(size * 0.28),
        ),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.menu_book_rounded,
            size: size * 0.54,
            color: inverse ? AppColors.primary : const Color(0xFFF6F4ED),
          ),
        ),
      ),
    );
  }
}

/// Search field with a clear button and a forest focus ring. Used by the home
/// hero (submit leads to the catalogue) and the catalogue header.
class SearchBox extends StatefulWidget {
  const SearchBox({
    super.key,
    required this.controller,
    this.hint = 'Cari judul, penulis, atau ISBN',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.large = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  /// 56 high with a stronger shadow (home); otherwise 48.
  final bool large;

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final focused = _focus.hasFocus;
    final height = widget.large ? 56.0 : 48.0;
    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
      height: height,
      decoration: ShapeDecoration(
        color: context.surface,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: focused ? context.tint : context.separator,
            width: focused ? 1.5 : 1,
          ),
        ),
        shadows: context.cardShadow,
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(
            CupertinoIcons.search,
            size: 20,
            color: focused ? context.tint : context.labelSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              style: AppText.body(
                color: context.label,
              ).copyWith(fontSize: 16, height: 1.25),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: context.labelSecondary,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 16)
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
                    onPressed: () {
                      widget.controller.clear();
                      widget.onClear?.call();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
