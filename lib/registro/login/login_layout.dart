import 'dart:math' as math;

import '/flutter_flow/hulp_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Presentación del login. Las acciones y la autenticación viven en LoginWidget.
class LoginLayout extends StatelessWidget {
  const LoginLayout({
    super.key,
    required this.formKey,
    required this.correoController,
    required this.correoFocusNode,
    required this.correoValidator,
    required this.passwordController,
    required this.passwordFocusNode,
    required this.passwordValidator,
    required this.passwordVisible,
    required this.onTogglePassword,
    required this.onForgotPassword,
    required this.onSignIn,
    required this.onRegister,
    required this.onAppleSignIn,
    required this.appleLoading,
    required this.loginLoading,
    required this.showAppleSignIn,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController correoController;
  final FocusNode correoFocusNode;
  final FormFieldValidator<String>? correoValidator;
  final TextEditingController passwordController;
  final FocusNode passwordFocusNode;
  final FormFieldValidator<String>? passwordValidator;
  final bool passwordVisible;
  final VoidCallback onTogglePassword;
  final VoidCallback onForgotPassword;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onAppleSignIn;
  final bool appleLoading;
  final bool loginLoading;
  final bool showAppleSignIn;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final screenHeight = media.size.height;
    final textScale = media.textScaler.scale(20) / 20;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: HulpColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: HulpColors.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 820 || keyboardOpen;
            final extraHeroHeight = math.max(0, textScale - 1) * 110;
            final responsiveHeroHeight =
                (screenHeight * (compact ? 0.36 : 0.43))
                    .clamp(compact ? 270.0 : 330.0, compact ? 320.0 : 395.0)
                    .toDouble();
            final heroHeight =
                (keyboardOpen ? 250.0 : responsiveHeroHeight) +
                    extraHeroHeight;
            final wordmarkSize = compact ? 62.0 : 74.0;

            return SingleChildScrollView(
              physics: !keyboardOpen && textScale <= 1.0
                  ? const NeverScrollableScrollPhysics()
                  : const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: heroHeight),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(34),
                        bottomRight: Radius.circular(34),
                      ),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [HulpColors.brandDark, HulpColors.brand],
                          ),
                        ),
                        child: Stack(
                          children: [
                            const Positioned.fill(
                              child: IgnorePointer(
                                child:
                                    CustomPaint(painter: _LoginHeroPainter()),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                top: media.padding.top +
                                    (keyboardOpen ? 30 : (compact ? 36 : 72)),
                                left: 20,
                                right: 20,
                                bottom: compact ? 36 : 70,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Hulp',
                                      style: GoogleFonts.inter(
                                        color: Colors.black,
                                        fontSize: wordmarkSize,
                                        fontWeight: FontWeight.w800,
                                        height: 1.05,
                                        letterSpacing: -3.5,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Talento Hulp',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: compact ? 22 : 24,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: compact ? 12 : 18),
                                    Text(
                                      'Bienvenido de nuevo',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: compact ? 18 : 21,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, compact ? -48 : -60),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        13,
                        0,
                        13,
                        compact
                            ? math.max(media.padding.bottom, 16) + 16
                            : math.max(media.padding.bottom, 24) + 30,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _buildFormCard(context, compact: compact),
                        ),
                      ),
                    ),
                  ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context, {required bool compact}) {
    final textScale = MediaQuery.textScalerOf(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        compact ? 18 : 20,
        compact ? 16 : 22,
        compact ? 18 : 20,
        compact ? 12 : 16,
      ),
      decoration: BoxDecoration(
        color: HulpColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1C3C3027),
            blurRadius: 25,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Correo electrónico', style: _labelStyle),
            SizedBox(height: compact ? 6 : 9),
            _LoginTextField(
              controller: correoController,
              focusNode: correoFocusNode,
              validator: correoValidator,
              hintText: 'Correo electrónico',
              icon: Icons.mail_outline_rounded,
              compact: compact,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => passwordFocusNode.requestFocus(),
            ),
            SizedBox(height: compact ? 14 : 21),
            Text('Contraseña', style: _labelStyle),
            SizedBox(height: compact ? 6 : 9),
            _LoginTextField(
              controller: passwordController,
              focusNode: passwordFocusNode,
              validator: passwordValidator,
              hintText: 'Contraseña',
              icon: Icons.key_outlined,
              compact: compact,
              obscureText: !passwordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => onSignIn(),
              suffix: IconButton(
                onPressed: onTogglePassword,
                tooltip: passwordVisible
                    ? 'Ocultar contraseña'
                    : 'Mostrar contraseña',
                icon: Icon(
                  passwordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 21,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: HulpColors.brand,
                  padding: EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: compact ? 4 : 8,
                  ),
                  minimumSize: Size(0, compact ? 36 : 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  '¿Olvidaste tu contraseña?',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: HulpColors.brand,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 16 : 25),
            FilledButton(
              onPressed: loginLoading ? null : onSignIn,
              style: FilledButton.styleFrom(
                backgroundColor: HulpColors.brand,
                disabledBackgroundColor: HulpColors.brandDark,
                foregroundColor: Colors.white,
                minimumSize: Size.fromHeight(compact ? 44 : 48),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: const StadiumBorder(),
              ),
              child: loginLoading
                  ? const SizedBox(
                      height: 21,
                      width: 21,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Iniciar sesión',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            if (showAppleSignIn) ...[
              SizedBox(height: compact ? 12 : 20),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Flexible(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Otras opciones',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: HulpColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              SizedBox(height: compact ? 10 : 14),
              OutlinedButton(
                onPressed: appleLoading ? null : onAppleSignIn,
                style: OutlinedButton.styleFrom(
                  foregroundColor: HulpColors.textPrimary,
                  minimumSize: Size.fromHeight(compact ? 44 : 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: HulpColors.borderStrong),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    appleLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.apple, size: 23),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Continuar con Apple',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: onRegister,
                style: TextButton.styleFrom(
                  foregroundColor: HulpColors.textPrimary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: compact ? 2 : 4,
                    ),
                ),
                child: Text.rich(
                  TextSpan(
                    text: '¿No tienes una cuenta? ',
                    children: [
                      TextSpan(
                        text: 'Regístrate',
                        style: GoogleFonts.inter(
                          color: HulpColors.brand,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: HulpColors.brand,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  textScaler: textScale,
                  style: GoogleFonts.inter(
                    color: HulpColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle get _labelStyle => GoogleFonts.inter(
        color: HulpColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      );
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.focusNode,
    required this.validator,
    required this.hintText,
    required this.icon,
    required this.compact,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FormFieldValidator<String>? validator;
  final String hintText;
  final IconData icon;
  final bool compact;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(23),
          borderSide: BorderSide(color: color, width: width),
        );

    return AnimatedBuilder(
      animation: focusNode,
      builder: (context, _) => TextFormField(
        controller: controller,
        focusNode: focusNode,
        validator: validator,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        onFieldSubmitted: onSubmitted,
        cursorColor: HulpColors.brand,
        style: GoogleFonts.inter(
          color: HulpColors.textPrimary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.inter(
            color: HulpColors.textMuted,
            fontSize: 16,
          ),
          prefixIcon: Icon(
            icon,
            color: focusNode.hasFocus ? HulpColors.brand : HulpColors.textMuted,
            size: 23,
          ),
          suffixIcon: suffix,
          filled: true,
          fillColor: HulpColors.surface,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: compact ? 12 : 16,
          ),
          enabledBorder: border(HulpColors.borderStrong, 1),
          focusedBorder: border(HulpColors.brand, 2),
          errorBorder: border(HulpColors.error, 1),
          focusedErrorBorder: border(HulpColors.error, 2),
          errorMaxLines: 3,
        ),
      ),
    );
  }
}

class _LoginHeroPainter extends CustomPainter {
  const _LoginHeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 390, size.height / 370);
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      Path()
        ..moveTo(-30, 160)
        ..cubicTo(75, 143, 49, 65, 156, 37)
        ..cubicTo(203, 25, 228, -8, 239, -22),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(190, 395)
        ..cubicTo(211, 317, 287, 309, 310, 237)
        ..cubicTo(326, 189, 371, 171, 420, 163),
      line,
    );

    _drawWrench(canvas, line);
    _drawHardHat(canvas, line);
    _drawBriefcase(canvas, line);
    _drawRoller(canvas, line);
    canvas.restore();
  }

  void _drawWrench(Canvas canvas, Paint line) {
    canvas.save();
    canvas.translate(19, 39);
    canvas.rotate(-0.72);
    canvas.drawPath(
      Path()
        ..moveTo(9, 76)
        ..lineTo(9, 29)
        ..cubicTo(-5, 15, 3, -1, 19, -6)
        ..lineTo(19, 10)
        ..lineTo(31, 14)
        ..lineTo(42, 6)
        ..cubicTo(49, 24, 38, 35, 31, 37)
        ..lineTo(31, 76)
        ..cubicTo(31, 91, 9, 91, 9, 76)
        ..close(),
      line,
    );
    canvas.drawCircle(const Offset(20, 76), 3, line);
    canvas.restore();
  }

  void _drawHardHat(Canvas canvas, Paint line) {
    canvas.save();
    canvas.translate(298, 59);
    canvas.rotate(0.22);
    canvas.drawPath(
      Path()
        ..moveTo(3, 44)
        ..cubicTo(6, 20, 19, 6, 38, 3)
        ..lineTo(38, 28)
        ..lineTo(47, 28)
        ..lineTo(47, 2)
        ..cubicTo(69, 8, 81, 24, 83, 44)
        ..lineTo(3, 44)
        ..close(),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 43, 86, 9),
        const Radius.circular(4),
      ),
      line,
    );
    canvas.restore();
  }

  void _drawBriefcase(Canvas canvas, Paint line) {
    canvas.save();
    canvas.translate(8, 232);
    canvas.rotate(0.08);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 17, 73, 44),
        const Radius.circular(6),
      ),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(20, 17)
        ..lineTo(20, 8)
        ..cubicTo(20, 4, 24, 3, 28, 3)
        ..lineTo(48, 3)
        ..cubicTo(52, 3, 55, 5, 55, 9)
        ..lineTo(55, 17)
        ..moveTo(0, 34)
        ..lineTo(73, 34)
        ..moveTo(33, 33)
        ..lineTo(33, 41)
        ..lineTo(43, 41)
        ..lineTo(43, 33),
      line,
    );
    canvas.restore();
  }

  void _drawRoller(Canvas canvas, Paint line) {
    canvas.save();
    canvas.translate(321, 220);
    canvas.rotate(-0.42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 61, 24),
        const Radius.circular(6),
      ),
      line,
    );
    canvas.drawPath(
      Path()
        ..moveTo(61, 12)
        ..lineTo(72, 12)
        ..lineTo(72, 51)
        ..moveTo(65, 51)
        ..lineTo(79, 51)
        ..lineTo(79, 80)
        ..lineTo(65, 80)
        ..close(),
      line,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LoginHeroPainter oldDelegate) => false;
}
