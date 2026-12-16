import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';

/// Labelled text field styled like the designs (grey fill, 12 px radius).
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.mono = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.obscure = false,
    this.suffix,
    this.prefixText,
    this.onChanged,
    this.onTap,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.labelSuffix,
  });

  final String label;
  final String? labelSuffix; // grey text after the label, e.g. "(optional)"
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final TextInputType? keyboardType;
  final bool mono;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final int? maxLength;
  final bool obscure;
  final Widget? suffix;
  final String? prefixText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: w));
    final base = (mono ? kMono : const TextStyle()).copyWith(fontSize: mono ? 15 : 16, color: AppColors.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2),
            children: [
              if (labelSuffix != null) TextSpan(text: ' $labelSuffix', style: const TextStyle(fontWeight: FontWeight.w400, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          enabled: enabled,
          maxLines: obscure ? 1 : maxLines,
          minLines: 1,
          maxLength: maxLength,
          obscureText: obscure,
          onChanged: onChanged,
          onTap: onTap,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          autofocus: autofocus,
          style: base,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: enabled ? AppColors.white : AppColors.muteBg,
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.faint, fontSize: 15),
            counterText: '',
            prefixText: prefixText,
            prefixStyle: base.copyWith(color: AppColors.muted),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: border(AppColors.line2),
            enabledBorder: border(AppColors.line2),
            disabledBorder: border(AppColors.line),
            focusedBorder: border(AppColors.navy, 2),
            errorBorder: border(AppColors.bad),
            focusedErrorBorder: border(AppColors.bad, 2),
            errorText: error,
            errorMaxLines: 2,
            helperText: error == null ? helper : null,
            helperMaxLines: 2,
            helperStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
            errorStyle: const TextStyle(fontSize: 12, color: AppColors.bad),
          ),
        ),
      ],
    );
  }
}

/// Dashed tile for ID photos (R-03). [done] shows a green check.
class UploadTile extends StatelessWidget {
  const UploadTile({super.key, required this.label, required this.done, required this.onTap, this.error = false});

  final String label;
  final bool done;
  final bool error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = done ? AppColors.ok : (error ? AppColors.bad : AppColors.line2);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          color: done ? AppColors.okBg : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: done || error ? 1.5 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(done ? Icons.check_circle_rounded : Icons.add_a_photo_outlined, color: done ? AppColors.ok : AppColors.navy, size: 22),
            const SizedBox(height: 6),
            Text(done ? '$label added' : label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: done ? AppColors.ok : AppColors.ink2)),
          ],
        ),
      ),
    );
  }
}

/// Digits-only formatter that also caps the length.
List<TextInputFormatter> digitsOnly([int? max]) => [
      FilteringTextInputFormatter.digitsOnly,
      if (max != null) LengthLimitingTextInputFormatter(max),
    ];

/// Looks like a field but just shows a value (tap to pick, e.g. a date).
class ValueField extends StatelessWidget {
  const ValueField({super.key, required this.label, required this.value, this.onTap, this.suffix, this.muted = false});

  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? suffix;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
        const SizedBox(height: 6),
        Material(
          color: muted ? AppColors.muteBg : AppColors.field,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line2)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Expanded(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, color: muted ? AppColors.ink2 : AppColors.ink))),
                  if (suffix != null) suffix!,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
