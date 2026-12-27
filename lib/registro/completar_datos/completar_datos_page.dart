import '/flutter_flow/nombre_completo.dart';
import '/components/encabezado_principal_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/tipo_documento.dart';
import '/registro/validaciones_usuario.dart';
import '/registro/login/login_widget.dart';
import '/registro/pages/home_page/home_page_widget.dart';

/// Pide los datos que faltan cuando alguien entra sin haberlos dado nunca.
///
/// Quien entra con Google, Apple o Facebook llega directo a la aplicación sin
/// pasar por el registro, así que se queda sin ficha en `usuarios`: al
/// 2026-08-27 eran 489 de las 512 cuentas de Google y las 7 de Apple. Sin
/// nombre ni teléfono no se les puede facturar ni un proveedor sabe a quién
/// va a atender.
///
/// Se comprueba en cada inicio de sesión —no solo en el primero— porque
/// también hay 18 cuentas de correo a las que les falta la ficha.
class CompletarDatosPage extends StatefulWidget {
  const CompletarDatosPage({super.key});

  static const String routeName = 'CompletarDatos';
  static const String routePath = '/completarDatos';

  @override
  State<CompletarDatosPage> createState() => _CompletarDatosPageState();
}

const _kPrimary = HulpColors.brand;
const _kAccent = HulpColors.brand;
const _kBg = HulpColors.inputSurface;
const _kBorde = HulpColors.border;
const _kError = HulpColors.error;
const _kTextPrimary = HulpColors.textPrimary;
const _kTextSecondary = HulpColors.textMuted;

/// Los que ya usa el registro normal. Se respetan tal cual para no añadir una
/// cuarta forma de escribir «Cédula de ciudadanía» a las que ya hay en la base.
const _tiposDocumento = <String>[
  'Cédula de ciudadanía',
  'Cédula de extranjería',
  'Pasaporte',
  'NIT',
];

class _CompletarDatosPageState extends State<CompletarDatosPage> {
  final _nombreCompleto = TextEditingController();
  final _documento = TextEditingController();
  final _telefono = TextEditingController();
  final _direccion = TextEditingController();

  String? _tipoDocumento;
  final _errores = <String, String>{};
  bool _guardando = false;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _precargar();
  }

  @override
  void dispose() {
    _nombreCompleto.dispose();
    _documento.dispose();
    _telefono.dispose();
    _direccion.dispose();
    super.dispose();
  }

  /// Rellena lo que ya se sabe: lo que haya en la ficha y, si no, el nombre
  /// que devuelve el proveedor con el que entró.
  Future<void> _precargar() async {
    try {
      final filas = await UsuariosTable().queryRows(
        queryFn: (q) => q.eqOrNull('id', currentUserUid),
      );
      final ficha = filas.firstOrNull;
      if (ficha != null) {
        _nombreCompleto.text = ficha.nombreVisible;
        _documento.text = ficha.numeroDocumento ?? '';
        _telefono.text = ficha.telefono ?? '';
        _direccion.text = ficha.direccion ?? '';
        final tipoDocumento = normalizarTipoDocumento(ficha.tipoDocumento);
        if (_tiposDocumento.contains(tipoDocumento)) {
          _tipoDocumento = tipoDocumento;
        }
      }

      if (_nombreCompleto.text.isEmpty) {
        final meta = SupaFlow.client.auth.currentUser?.userMetadata ?? {};
        final completo = [
          meta['full_name'],
          meta['name'],
          currentUserDisplayName
        ]
            .whereType<String>()
            .firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
        _nombreCompleto.text = nombreCompletoDePerfil(
          completo,
          meta['given_name']?.toString(),
          meta['family_name']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('No se pudo precargar la ficha: $e');
    }
    if (mounted) setState(() => _cargando = false);
  }

  bool _validar() {
    final errores = <String, String>{};
    final errorNombre = validarNombreCompleto(_nombreCompleto.text);
    if (errorNombre != null) errores['nombre_completo'] = errorNombre;
    // El documento es opcional: no hace falta para pedir un servicio, y Apple
    // rechaza pedir datos personales que la funcion principal no necesita
    // (guideline 5.1.1). Si se escribe, se comprueba que tenga sentido.
    final errorDocumento =
        validarNumeroDocumentoUsuario(_tipoDocumento, _documento.text);
    if (errorDocumento != null) errores['documento'] = errorDocumento;

    final errorTelefono = validarTelefonoUsuario(_telefono.text);
    if (errorTelefono != null) errores['telefono'] = errorTelefono;

    setState(() {
      _errores
        ..clear()
        ..addAll(errores);
    });
    return errores.isEmpty;
  }

  Future<void> _guardar() async {
    if (_guardando || !_validar()) return;
    setState(() => _guardando = true);

    final datos = {
      'nombre_completo': normalizarNombreCompleto(_nombreCompleto.text),
      'tipo_documento': _tipoDocumento,
      'numero_documento':
          _documento.text.trim().isEmpty ? null : _documento.text.trim(),
      'telefono': _telefono.text.trim(),
      'direccion': _direccion.text.trim(),
      'pais': 'Colombia',
      'codigo_pais': '+57',
      'correo_electronico': currentUserEmail,
      'rol': 'usuario',
      'usuario_externo': false,
    };

    try {
      final existentes = await UsuariosTable().queryRows(
        queryFn: (q) => q.eqOrNull('id', currentUserUid),
      );
      if (existentes.isEmpty) {
        await UsuariosTable().insert({...datos, 'id': currentUserUid});
      } else {
        await UsuariosTable().update(
          data: datos,
          matchingRows: (rows) => rows.eqOrNull('id', currentUserUid),
        );
      }
      if (!mounted) return;
      context.goNamedAuth(HomePageWidget.routeName, context.mounted);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No se pudieron guardar tus datos. Inténtalo otra vez.'),
          backgroundColor: _kError,
        ),
      );
      debugPrint('Error guardando la ficha: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Sin esto, el botón atrás de Android devuelve a la portada y la
      // pantalla vuelve a salir en bucle. Para salir se cierra sesión.
      canPop: false,
      child: Scaffold(
      backgroundColor: Colors.white,
      // El teclado se superpone en vez de encoger la pantalla.
      resizeToAvoidBottomInset: false,
      appBar: EncabezadoPrincipalWidget(
        titulo: 'Completa tus datos',
        accion: TextButton(
          onPressed: _guardando ? null : _cerrarSesion,
          child: Text(
            'Salir',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _kTextSecondary,
            ),
          ),
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: _kAccent))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nos faltan algunos datos para poder atender tus '
                            'solicitudes. Solo te lo pediremos una vez.',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: _kTextSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),
                            _campo('Nombre completo *', _nombreCompleto,
                                'nombre_completo',
                              capitalizar: true),
                          _desplegableTipoDocumento(),
                          _campo('Número de documento (opcional)', _documento,
                              'documento',
                              teclado: TextInputType.number,
                              obligatorio: false),
                          _campo('Teléfono', _telefono, 'telefono',
                              teclado: TextInputType.phone, prefijo: '+57 '),
                          _campo('Dirección (opcional)', _direccion, 'direccion',
                              obligatorio: false),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _guardando ? null : _guardar,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          backgroundColor: _kPrimary,
                          disabledBackgroundColor: _kPrimary.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _guardando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Guardar y continuar',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text(
          '¿Salir sin completar?',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Se cerrará tu sesión. Podrás volver a entrar cuando quieras, y te '
          'pediremos estos datos otra vez.',
          style: GoogleFonts.inter(fontSize: 14, color: _kTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: Text('Seguir aquí',
                style: GoogleFonts.inter(color: _kTextSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: Text('Salir', style: GoogleFonts.inter(color: _kError)),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;
    await authManager.signOut();
    if (!mounted) return;
    context.goNamedAuth(LoginWidget.routeName, context.mounted);
  }

  Widget _campo(
    String etiqueta,
    TextEditingController controlador,
    String clave, {
    TextInputType teclado = TextInputType.text,
    bool obligatorio = true,
    bool capitalizar = false,
    String? prefijo,
  }) {
    final error = _errores[clave];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            obligatorio ? '$etiqueta *' : etiqueta,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _kTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controlador,
            keyboardType: teclado,
            textCapitalization:
                capitalizar ? TextCapitalization.words : TextCapitalization.none,
            onChanged: (_) {
              if (error != null) setState(() => _errores.remove(clave));
            },
            style: GoogleFonts.inter(fontSize: 16, color: _kTextPrimary),
            decoration: InputDecoration(
              prefixText: prefijo,
              prefixStyle: GoogleFonts.inter(fontSize: 16, color: _kTextSecondary),
              filled: true,
              fillColor: _kBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: error != null ? _kError : _kBorde),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                    color: error != null ? _kError : _kAccent, width: 1.5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _kBorde),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 2),
              child: Text(
                error,
                style: GoogleFonts.inter(fontSize: 12, color: _kError),
              ),
            ),
        ],
      ),
    );
  }

  Widget _desplegableTipoDocumento() {
    final error = _errores['tipo'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tipo de documento (opcional)',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _kTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _kBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: error != null ? _kError : _kBorde),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _tipoDocumento,
                isExpanded: true,
                hint: Text(
                  'Selecciona',
                  style: GoogleFonts.inter(fontSize: 16, color: _kTextSecondary),
                ),
                icon: const Icon(Icons.keyboard_arrow_down, color: _kTextSecondary),
                style: GoogleFonts.inter(fontSize: 16, color: _kTextPrimary),
                dropdownColor: Colors.white,
                items: _tiposDocumento
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _tipoDocumento = v;
                  _errores.remove('tipo');
                }),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 2),
              child: Text(
                error,
                style: GoogleFonts.inter(fontSize: 12, color: _kError),
              ),
            ),
        ],
      ),
    );
  }
}

/// Decide si a esta cuenta le faltan datos para operar.
///
/// Se mira contra la base y no contra lo que diga el proveedor de identidad:
/// Google da nombre y correo, pero nunca documento ni teléfono.
Future<bool> faltanDatosDelUsuario() async {
  try {
    final filas = await UsuariosTable().queryRows(
      queryFn: (q) => q.eqOrNull('id', currentUserUid),
    );
    final ficha = filas.firstOrNull;
    if (ficha == null) return true;

    bool vacio(String? v) => v == null || v.trim().isEmpty;
    // El documento no entra en la cuenta: es opcional desde que Apple lo
    // observo (guideline 5.1.1). Si siguiera aqui, a quien no lo diera se le
    // volveria a mandar a esta pantalla en cada arranque.
    return vacio(ficha.nombreVisible) || vacio(ficha.telefono);
  } catch (e) {
    // Ante un fallo de red no se bloquea la entrada: es preferible dejar
    // pasar y volver a preguntar en el siguiente inicio de sesión.
    debugPrint('No se pudo comprobar la ficha del usuario: $e');
    return false;
  }
}
