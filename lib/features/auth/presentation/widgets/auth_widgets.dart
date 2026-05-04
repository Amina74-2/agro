// ================================================================
// agro_text_field.dart — Champ de texte personnalisé AgroVision
// ================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

/// Champ de texte stylisé selon le design AgroVision.
/// Supporte tous les types d'inputs nécessaires (téléphone, texte, nombre...).
class AgroTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;
  final void Function(String)? onChanged;
  final TextCapitalization textCapitalization;
  final String? helperText;
  final int? maxLines;
  final bool enabled;

  const AgroTextField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.validator,
    this.onFieldSubmitted,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
    this.helperText,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label au-dessus du champ
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),

        // Champ de texte
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          onFieldSubmitted: onFieldSubmitted,
          onChanged: onChanged,
          maxLines: obscureText ? 1 : maxLines,
          enabled: enabled,
          style: GoogleFonts.dmSans(
            color: AppTheme.textPrimary,
            fontSize: 15,
          ),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: AppTheme.textTertiary)
                : null,
            suffixIcon: suffixIcon,
          ),
        ),

        // Texte d'aide optionnel
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: AppTheme.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}


// ================================================================
// agro_button.dart — Bouton principal AgroVision
// ================================================================

/// Bouton principal vert fluo avec état de chargement.
class AgroButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;

  const AgroButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: _buildChild(),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isLoading
            ? AppTheme.accentGreen.withOpacity(0.5)
            : AppTheme.accentGreen,
      ),
      child: _buildChild(),
    );
  }

  Widget _buildChild() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.backgroundPrimary,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isOutlined ? AppTheme.textPrimary : AppTheme.backgroundPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            icon,
            size: 18,
            color: isOutlined ? AppTheme.textPrimary : AppTheme.backgroundPrimary,
          ),
        ],
      );
    }

    return Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isOutlined ? AppTheme.textPrimary : AppTheme.backgroundPrimary,
      ),
    );
  }
}


// ================================================================
// step_indicator.dart — Indicateur d'étapes pour le formulaire
// ================================================================

/// Indicateur visuel de progression pour le formulaire multi-étapes.
class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> labels;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Barres de progression
        Row(
          children: List.generate(totalSteps, (index) {
            final isCompleted = index < currentStep;
            final isCurrent = index == currentStep;

            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
                height: 3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: isCompleted || isCurrent
                      ? AppTheme.accentGreen
                      : AppTheme.backgroundTertiary,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),

        // Labels des étapes
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index == currentStep;
            return Expanded(
              child: Text(
                labels[index],
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? AppTheme.accentGreen : AppTheme.textTertiary,
                  letterSpacing: 0.5,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
