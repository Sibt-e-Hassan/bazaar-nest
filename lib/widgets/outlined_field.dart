import 'package:flutter/material.dart';
import 'package:bazaarnest/theme/app_colors.dart';
import 'package:bazaarnest/theme/app_theme.dart';

class OutlinedField extends StatefulWidget {
  const OutlinedField({
    super.key,
    required this.label,
    this.controller,
    this.obscureText = false,
    this.showToggle = false,
    this.keyboardType,
    this.prefixIcon,
    this.onChanged,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.enabled = true,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final bool obscureText;
  final bool showToggle;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final int maxLines;

  @override
  State<OutlinedField> createState() => _OutlinedFieldState();
}

class _OutlinedFieldState extends State<OutlinedField> {
  late bool _obscure;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (v) => setState(() => _hasFocus = v),
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        keyboardType: widget.keyboardType,
        autofocus: widget.autofocus,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        onChanged: widget.onChanged,
        enabled: widget.enabled,
        maxLines: widget.obscureText ? 1 : widget.maxLines,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.text,
              fontWeight: FontWeight.w500,
            ),
        decoration: InputDecoration(
          labelText: widget.label,
          filled: true,
          fillColor: _hasFocus ? AppColors.primarySoft : AppColors.surface,
          prefixIcon: widget.prefixIcon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    widget.prefixIcon,
                    size: 20,
                    color: _hasFocus ? AppColors.primary : AppColors.textLight,
                  ),
                )
              : null,
          suffixIcon: widget.showToggle
              ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                    color: _hasFocus ? AppColors.primary : AppColors.textLight,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: _hasFocus ? AppColors.primary : AppColors.textLight,
              ),
          floatingLabelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}
