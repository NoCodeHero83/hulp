import 'package:flutter/material.dart';

import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';

class BuscadorServicioWidget extends StatelessWidget {
  const BuscadorServicioWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final ValueChanged<String> onChanged;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  OutlineInputBorder _borde(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: HulpTextStyles.input.copyWith(color: HulpColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Busca un servicio...',
          hintStyle: HulpTextStyles.input.copyWith(color: HulpColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded),
          prefixIconColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? HulpColors.brand
                : HulpColors.textMuted,
          ),
          filled: true,
          fillColor: HulpColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: _borde(HulpColors.border),
          focusedBorder: _borde(HulpColors.brand),
        ),
      );
}
