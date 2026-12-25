import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme.dart';

/// Input teks standar dengan label opsional, prefix icon rata tengah, dan validasi.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String hint;
  final FaIconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool autofocus;
  final int maxLines;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    required this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.onSubmitted,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      autofocus: autofocus,
      maxLines: maxLines,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      style: AppText.subtitle.copyWith(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefixIcon == null
            ? null
            : SizedBox(
                width: 44,
                child: Center(
                  child: FaIcon(
                    prefixIcon,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
        suffixIcon: suffixIcon,
      ),
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!, style: AppText.label.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
