import 'package:flutter/material.dart';

import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

/// Rounded search bar. With [readOnly] + [onTap] it acts as a button that
/// opens the real search experience (used on Home).
class EcoSearchBar extends StatelessWidget {
  const EcoSearchBar({
    super.key,
    this.controller,
    this.hint = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      autofocus: autofocus,
      onTap: onTap,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: EcoText.body,
      decoration: InputDecoration(
        hintText: hint,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: EcoArt(EcoAssets.icon('search'), width: 28, height: 28),
        ),
        suffixIcon: controller == null
            ? null
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller!,
                builder: (_, value, __) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded, color: EcoColors.textSecondary),
                        onPressed: () {
                          controller!.clear();
                          onChanged?.call('');
                        },
                      ),
              ),
      ),
    );

    return Semantics(
      textField: true,
      label: hint,
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), boxShadow: EcoShadows.card),
        child: Material(
          color: Colors.white,
          shape: const StadiumBorder(side: BorderSide(color: EcoColors.border, width: 2)),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: field),
        ),
      ),
    );
  }
}
