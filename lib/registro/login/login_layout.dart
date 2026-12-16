import 'dart:math' as math;

import '/flutter_flow/hulp_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Vista del login. La autenticación y la navegación siguen en LoginWidget.
class LoginLayout extends StatelessWidget {
  const LoginLayout({
    super.key,
    required this.emailController,
    required this.emailFocusNode,
    required this.emailValidator,
    required this.passwordController,
    required this.passwordFocusNode,
    required this.passwordValidator,
    required this.passwordVisible,
    required this.signingIn,
    required this.onTogglePassword,
    required this.onForgotPassword,
    required this.onSignIn,
    required this.onRegister,
    required this.onGoogleSignIn,
    required this.onAppleSignIn,
    required this.onFacebookSignIn,
    required this.onGuest,
    required this.showApple,
    required this.showFacebook,
    required this.version,
  });

  final TextEditingController emailController;
  final FocusNode emailFocusNode;
  final FormFieldValidator<String>? emailValidator;
  final TextEditingController passwordController;
  final FocusNode passwordFocusNode;
  final FormFieldValidator<String>? passwordValidator;
  final bool passwordVisible;
  final bool signingIn;
  final VoidCallback onTogglePassword;
  final VoidCallback onForgotPassword;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onGoogleSignIn;
  final VoidCallback onAppleSignIn;
  final VoidCallback onFacebookSignIn;
  final VoidCallback onGuest;
  final bool showApple;
  final bool showFacebook;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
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
            final availableHeight = constraints.maxHeight;
            final compact = availableHeight < 820 || textScale > 1.05;
            final heroHeight = keyboardOpen
                ? 205.0
                : compact
                    ? (availableHeight * .29).clamp(195.0, 230.0)
                    : (availableHeight * .36).clamp(285.0, 380.0);

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: availableHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: heroHeight),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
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
                                  child: CustomPaint(painter: _HousePainter()),
                                ),
                              ),
                              Positioned(
                                bottom: -43,
                                left: -42,
                                child: Container(
                                  width: 122,
                                  height: 122,
                                  decoration: const BoxDecoration(
                                    color: HulpColors.warning,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: -45,
                                right: -62,
                                child: Container(
                                  width: 122,
                                  height: 122,
                                  decoration: const BoxDecoration(
                                    color: HulpColors.background,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  20,
                                  media.padding.top +
                                      (keyboardOpen || compact ? 24 : 48),
                                  20,
                                  compact || keyboardOpen ? 20 : 64,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 17,
                                          vertical: compact ? 7 : 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(27),
                                        ),
                                        child: Text(
                                          'Hulp',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            color: Colors.black,
                                            fontSize: compact ? 36 : 38,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -2.5,
                                            height: 1.15,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: compact ? 9 : 15),
                                      Text(
                                        'App de usuarios',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 25,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: compact ? 3 : 6),
                                      Text(
                                        'Bienvenido de nuevo',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w400,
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
                      offset: Offset(0, compact ? -24 : -33),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          15,
                          0,
                          15,
                          math.max(media.padding.bottom, 20) +
                              (compact ? 12 : 22),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: _formCard(context, compact: compact),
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

  Widget _formCard(BuildContext context, {required bool compact}) {
    final body = GoogleFonts.inter(color: HulpColors.textPrimary);
    final signInTextStyle = GoogleFonts.inter(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    );
    return Container(
      width: double.infinity,
      padding:
          EdgeInsets.fromLTRB(21, compact ? 17 : 25, 21, compact ? 15 : 21),
      decoration: BoxDecoration(
        color: HulpColors.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A453B32),
            blurRadius: 28,
            offset: Offset(0, 13),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(
            context,
            controller: emailController,
            focusNode: emailFocusNode,
            validator: emailValidator,
            hint: 'Correo electrónico',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            compact: compact,
          ),
          SizedBox(height: compact ? 8 : 13),
          _field(
            context,
            controller: passwordController,
            focusNode: passwordFocusNode,
            validator: passwordValidator,
            hint: 'Contraseña',
            icon: Icons.lock_outline,
            obscureText: !passwordVisible,
            autofillHints: const [AutofillHints.password],
            compact: compact,
            suffix: IconButton(
              tooltip:
                  passwordVisible ? 'Ocultar contraseña' : 'Mostrar contraseña',
              onPressed: onTogglePassword,
              icon: Icon(
                passwordVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          SizedBox(height: compact ? 5 : 9),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onForgotPassword,
              child: Text(
                '¿Olvidaste tu contraseña?',
                textAlign: TextAlign.right,
                style: GoogleFonts.inter(
                  color: HulpColors.brand,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: signingIn ? null : onSignIn,
              style: FilledButton.styleFrom(
                backgroundColor: HulpColors.brand,
                foregroundColor: Colors.white,
                disabledBackgroundColor: HulpColors.brand,
                disabledForegroundColor: Colors.white,
                minimumSize: const Size.fromHeight(51),
                shape: const StadiumBorder(),
              ),
              child: signingIn
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox.square(
                          dimension: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('Ingresando…', style: signInTextStyle),
                      ],
                    )
                  : Text('Iniciar sesión', style: signInTextStyle),
            ),
          ),
          SizedBox(height: compact ? 6 : 10),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 3,
            children: [
              Text('¿No tienes una cuenta?',
                  style: body.copyWith(fontSize: 14)),
              TextButton(
                onPressed: onRegister,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Regístrate',
                  style: GoogleFonts.inter(
                    color: HulpColors.brand,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 18),
          Stack(
            alignment: Alignment.center,
            children: [
              const Divider(color: HulpColors.borderStrong),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Otras opciones',
                  textAlign: TextAlign.center,
                  style:
                      body.copyWith(fontSize: 13, color: HulpColors.textMuted),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 18),
          _secondaryButton(
            label: 'Iniciar sesión con Google',
            icon: const _GoogleMark(),
            onPressed: onGoogleSignIn,
            compact: compact,
          ),
          if (showApple) ...[
            SizedBox(height: compact ? 6 : 9),
            _secondaryButton(
              label: 'Iniciar sesión con Apple',
              icon: const Icon(Icons.apple, size: 23),
              onPressed: onAppleSignIn,
              compact: compact,
            ),
          ],
          if (showFacebook) ...[
            SizedBox(height: compact ? 6 : 9),
            _secondaryButton(
              label: 'Iniciar sesión con Facebook',
              icon: const Icon(Icons.facebook_outlined, size: 23),
              onPressed: onFacebookSignIn,
              compact: compact,
            ),
          ],
          SizedBox(height: compact ? 6 : 9),
          _secondaryButton(
            label: 'Explorar Hulp como invitado',
            icon: const Icon(Icons.person_outline, size: 23),
            onPressed: onGuest,
            compact: compact,
          ),
          SizedBox(height: compact ? 10 : 17),
          Text(
            version == null ? '' : 'Versión $version',
            textAlign: TextAlign.center,
            style: body.copyWith(fontSize: 12, color: HulpColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required TextEditingController controller,
    required FocusNode focusNode,
    required FormFieldValidator<String>? validator,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    Widget? suffix,
    required bool compact,
  }) {
    return AnimatedBuilder(
      animation: focusNode,
      builder: (context, _) {
        final iconColor =
            focusNode.hasFocus ? HulpColors.brand : HulpColors.textMuted;
        final border = OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: HulpColors.borderStrong),
        );
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          obscureText: obscureText,
          style: GoogleFonts.inter(color: HulpColors.textPrimary, fontSize: 16),
          cursorColor: HulpColors.brand,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: HulpColors.textMuted,
              fontSize: 16,
            ),
            filled: true,
            fillColor: HulpColors.surface,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: compact ? 14 : 17),
            prefixIcon: Icon(icon, color: iconColor, size: 24),
            suffixIcon: suffix,
            suffixIconColor: iconColor,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: HulpColors.brand, width: 1.5),
            ),
            errorBorder: border.copyWith(
              borderSide: const BorderSide(color: HulpColors.error),
            ),
            focusedErrorBorder: border.copyWith(
              borderSide: const BorderSide(color: HulpColors.error, width: 1.5),
            ),
          ),
        );
      },
    );
  }

  Widget _secondaryButton({
    required String label,
    required Widget icon,
    required VoidCallback onPressed,
    required bool compact,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: HulpColors.textPrimary,
          side: const BorderSide(color: HulpColors.textMuted),
          minimumSize: Size.fromHeight(compact ? 46 : 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(width: 26, child: Center(child: icon)),
            const SizedBox(width: 9),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const SweepGradient(
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: const Text(
        'G',
        style: TextStyle(
          color: Colors.white,
          fontSize: 23,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _HousePainter extends CustomPainter {
  const _HousePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .27)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final curve = Path()
      ..moveTo(size.width * .13, size.height)
      ..cubicTo(
        size.width * .38,
        size.height * .67,
        size.width * .56,
        size.height * .88,
        size.width * .74,
        size.height * .82,
      );
    canvas.drawPath(curve, paint);

    canvas.save();
    canvas.translate(0, size.height * .11);
    final house = Path()
      ..moveTo(size.width * .74, size.height * .75)
      ..lineTo(size.width * .74, size.height * .61)
      ..lineTo(size.width * .87, size.height * .47)
      ..lineTo(size.width, size.height * .61)
      ..moveTo(size.width * .77, size.height * .58)
      ..lineTo(size.width * .77, size.height * .8)
      ..lineTo(size.width * .97, size.height * .8)
      ..lineTo(size.width * .97, size.height * .58);
    canvas.drawPath(house, paint);
    for (final x in [.84, .90]) {
      for (final y in [.67, .73]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width * x, size.height * y, 7, 7),
            const Radius.circular(1),
          ),
          paint..style = PaintingStyle.fill,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
