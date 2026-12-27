// REQ-001 — BookingSuccessPage
// UI fiel al mockup aprobado: SPEC_REQ-001_service-form.md §4
// Args se reciben vía BookingArgsStore (no GoRouter extra) para compatibilidad con FFParameters.

import '/components/encabezado_principal_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/registro/pages/historial/historial_widget.dart';
import 'booking_args_store.dart';

// ── Tokens de color (SPEC §1.1) ───────────────────────────────────────────────
const _kButton = HulpColors.brand;
const _kAccent = HulpColors.brand;
const _kBg = HulpColors.background;
const _kTextPrimary = HulpColors.textPrimary;
const _whatsappHulp = '573117640067';

class BookingSuccessPage extends StatefulWidget {
  const BookingSuccessPage({super.key});

  static const String routeName = 'bookingSuccess';
  static const String routePath = '/bookingSuccess';

  @override
  State<BookingSuccessPage> createState() => _BookingSuccessPageState();
}

class _BookingSuccessPageState extends State<BookingSuccessPage> {
  late final BookingSuccessArgsData? _args;

  @override
  void initState() {
    super.initState();
    _args = BookingArgsStore.consume();
  }

  String get _fechaLabel {
    if (_args == null) return '';
    const meses = [
      '',
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre'
    ];
    const dias = [
      '',
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo'
    ];
    final d = _args!.fecha;
    final dow = dias[d.weekday];
    return '${dow[0].toUpperCase()}${dow.substring(1)}, ${d.day} de ${meses[d.month]} de ${d.year}';
  }

  Future<void> _confirmarPorWhatsApp(BookingSuccessArgsData args) async {
    final mensaje = 'Hola, quiero confirmar mi solicitud ${args.solicitudId}: '
        '${args.serviceName}, $_fechaLabel a las ${args.hora}';
    // WhatsApp interpreta los espacios escapados como %20.
    final enlace =
        'https://wa.me/$_whatsappHulp?text=${Uri.encodeComponent(mensaje)}';
    try {
      await launchURL(enlace);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No pudimos abrir WhatsApp. Intenta de nuevo.')),
      );
    }
  }

  Widget _confirmacionPorWhatsApp(BookingSuccessArgsData args) {
    final fecha = DateFormat('EEE d/M', 'es').format(args.fecha);
    return Scaffold(
      backgroundColor: HulpColors.surface,
      appBar: EncabezadoPrincipalWidget.subpantalla(
        titulo: 'Hulp',
        alVolver: () => context.goNamed(HistorialWidget.routeName),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Center(
                child: SizedBox.square(
              dimension: 88,
              child: DecoratedBox(
                decoration: BoxDecoration(
                    color: Color(0xFFE2F3E8), shape: BoxShape.circle),
                child: Icon(Icons.check_rounded,
                    size: 39, color: Color(0xFF268451)),
              ),
            )),
            const SizedBox(height: 14),
            Text('Tu solicitud quedó registrada',
                textAlign: TextAlign.center,
                style: HulpTextStyles.inter(24,
                    weight: FontWeight.w700, height: 1.2)),
            const SizedBox(height: 14),
            Text('Confírmala por WhatsApp con Hulp.',
                textAlign: TextAlign.center,
                style:
                    HulpTextStyles.input.copyWith(color: HulpColors.textMuted)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F3),
                border: Border.all(color: HulpColors.border),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Solicitud ${args.solicitudId}',
                        style: HulpTextStyles.label),
                    const SizedBox(height: 3),
                    Text(args.serviceName, style: HulpTextStyles.section),
                    const SizedBox(height: 3),
                    Text('$fecha · ${args.hora}', style: HulpTextStyles.body),
                  ]),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 18),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: () => _confirmarPorWhatsApp(args),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF239D54),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle: HulpTextStyles.primaryAction,
                ),
                child: const Text('Confirmar por WhatsApp'),
              ),
              const SizedBox(height: 12),
              Text('Abre +57 311 7640067 con el mensaje ya escrito',
                  textAlign: TextAlign.center, style: HulpTextStyles.help),
            ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    // Fallback si se aterriza sin args (hot reload, navegación directa)
    if (args == null) {
      return Scaffold(
        backgroundColor: _kBg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline_rounded, size: 64, color: _kAccent),
              const SizedBox(height: 16),
              Text('No se encontró la solicitud',
                  style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _kTextPrimary)),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => context.go('/'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _kButton, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text('Volver al inicio',
                    style: GoogleFonts.inter(
                        color: _kButton,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
    }

    return _confirmacionPorWhatsApp(args);
  }
}
