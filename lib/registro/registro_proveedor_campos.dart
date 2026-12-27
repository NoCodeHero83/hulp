import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/hulp_colors.dart';
import '/index.dart';
import 'hoja_vida_registro.dart';
import 'registro_proveedor_datos.dart';
import 'registro_resumen_ui.dart';

class FotoPerfilRegistroProveedor extends StatelessWidget {
  const FotoPerfilRegistroProveedor({
    super.key,
    required this.url,
    required this.cargando,
    required this.agregar,
  });

  final String url;
  final bool cargando;
  final VoidCallback agregar;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    const avatarVacio = ColoredBox(
      color: HulpColors.border,
      child: Center(
        child: Icon(Icons.person, size: 50, color: Color(0xFF9B9A97)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'Foto de perfil ',
                  children: [
                    TextSpan(text: '*', style: TextStyle(color: tema.error)),
                  ],
                ),
                style: tema.labelMedium,
              ),
            ),
            OutlinedButton.icon(
              onPressed: cargando ? null : agregar,
              style: OutlinedButton.styleFrom(
                foregroundColor: tema.primary,
                backgroundColor: HulpColors.brandSoft,
                textStyle:
                    tema.labelMedium.copyWith(fontWeight: FontWeight.w600),
                side: BorderSide(color: tema.primary.withValues(alpha: 0.35)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Agregar foto'),
            ),
          ],
        ),
        Center(
          child: ClipOval(
            child: SizedBox.square(
              dimension: 96,
              child: url.isEmpty
                  ? avatarVacio
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => avatarVacio,
                    ),
            ),
          ),
        ),
        if (cargando)
          const LinearProgressIndicator(
              semanticsLabel: 'Cargando foto de perfil'),
        Text(
          'La foto es obligatoria para continuar.',
          textAlign: TextAlign.center,
          style: tema.bodySmall,
        ),
      ],
    );
  }
}

class IdentidadRegistroProveedor extends StatelessWidget {
  const IdentidadRegistroProveedor({
    super.key,
    required this.datos,
    required this.tipoDocumento,
  });

  final RegistroProveedorDatos datos;
  final String? tipoDocumento;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (requiereCedulaRegistro(tipoDocumento)) ...[
          _FechaRegistro(
            titulo: 'Fecha de expedición de la cédula',
            valor: datos.expedicion,
            alCambiar: (valor) => datos.expedicion = valor,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text('Foto de la cédula *', style: tema.labelMedium),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Expanded(
                    child: _AdjuntoRegistro(
                      accion: 'Frente',
                      archivo: datos.frente,
                      soloImagen: true,
                      alCambiar: (valor) => datos.frente = valor,
                    ),
                  ),
                  Expanded(
                    child: _AdjuntoRegistro(
                      accion: 'Reverso',
                      archivo: datos.reverso,
                      soloImagen: true,
                      alCambiar: (valor) => datos.reverso = valor,
                    ),
                  ),
                ],
              ),
              Text(
                'Foto clara, sin reflejos y con los cuatro bordes visibles.',
                style: tema.bodySmall,
              ),
            ],
          ),
        ],
        _FechaRegistro(
          titulo: 'Fecha de nacimiento',
          valor: datos.nacimiento,
          alCambiar: (valor) => datos.nacimiento = valor,
          ayuda: 'Debes tener al menos 18 años.',
        ),
      ],
    );
  }
}

class EmergenciaRegistroProveedor extends StatelessWidget {
  const EmergenciaRegistroProveedor({super.key, required this.datos});

  final RegistroProveedorDatos datos;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return _BloqueRegistro(
      titulo: 'Contacto de emergencia',
      children: [
        Text(
          'A quién llamamos si te pasa algo durante un servicio.',
          style: tema.bodySmall,
        ),
        CampoTextoRegistroProveedor(
          estiloRegistro: true,
          titulo: 'Nombre completo *',
          valorInicial: datos.contacto,
          pista: 'Ej. María Rojas',
          alCambiar: (valor) => datos.contacto = valor,
          validator: _validarTextoRegistro,
        ),
        _campoConEtiqueta(
          context,
          'Parentesco *',
          DropdownButtonFormField<String>(
            initialValue: datos.parentesco,
            decoration: _decoracionCompacta(context, estiloRegistro: true)
                .copyWith(hintText: 'Selecciona'),
            dropdownColor: tema.secondaryBackground,
            style: tema.bodyLarge.copyWith(color: tema.primaryText),
            isExpanded: true,
            items: [
              for (final opcion in parentescosEmergencia)
                DropdownMenuItem(value: opcion, child: Text(opcion)),
            ],
            onChanged: (valor) => datos.parentesco = valor,
            validator: (valor) =>
                valor == null ? 'Selecciona el parentesco.' : null,
          ),
        ),
        CampoTextoRegistroProveedor(
          estiloRegistro: true,
          titulo: 'Teléfono *',
          valorInicial: datos.telefono,
          pista: 'Distinto a tu número',
          teclado: TextInputType.phone,
          alCambiar: (valor) => datos.telefono = valor,
          validator: _validarTextoRegistro,
        ),
      ],
    );
  }
}

class BancoRegistroProveedor extends StatefulWidget {
  const BancoRegistroProveedor({super.key, required this.datos});
  final RegistroProveedorDatos datos;

  @override
  State<BancoRegistroProveedor> createState() => _BancoRegistroProveedorState();
}

class CampoTextoRegistroProveedor extends StatelessWidget {
  const CampoTextoRegistroProveedor({
    super.key,
    required this.titulo,
    this.controller,
    this.focusNode,
    this.validator,
    this.teclado,
    this.soloLectura = false,
    this.ayuda,
    this.pista,
    this.valorInicial,
    this.alCambiar,
    this.maximoDigitos,
    this.documento = false,
    this.soloLetrasYNumeros = false,
    this.capitalizacion = TextCapitalization.none,
    this.estiloRegistro = false,
  });

  final String titulo;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FormFieldValidator<String>? validator;
  final TextInputType? teclado;
  final bool soloLectura;
  final String? ayuda;
  final String? pista;
  final String? valorInicial;
  final ValueChanged<String>? alCambiar;
  final int? maximoDigitos;
  final bool documento;
  final bool soloLetrasYNumeros;
  final TextCapitalization capitalizacion;
  final bool estiloRegistro;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return _campoConEtiqueta(
      context,
      titulo,
      TextFormField(
        controller: controller,
        focusNode: focusNode,
        validator: validator,
        keyboardType: teclado,
        textCapitalization: capitalizacion,
        readOnly: soloLectura,
        initialValue: valorInicial,
        inputFormatters: maximoDigitos != null
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(maximoDigitos!),
              ]
            : !documento
                ? null
                : [
                    FilteringTextInputFormatter.allow(
                      RegExp(soloLetrasYNumeros ? r'[a-zA-Z0-9]' : r'[0-9]'),
                    ),
                  ],
        onChanged: alCambiar,
        cursorColor: tema.primary,
        style: estiloRegistro ? tema.bodyLarge : tema.bodyMedium,
        decoration: _decoracionCompacta(context, estiloRegistro: estiloRegistro)
            .copyWith(
          helperText: ayuda,
          hintText: pista,
        ),
      ),
    );
  }
}

class _BancoRegistroProveedorState extends State<BancoRegistroProveedor> {
  static const _relaciones = [
    'Cónyuge o pareja',
    'Padre o madre',
    'Hermano(a)',
    'Hijo(a)',
    'Otro familiar',
    'Amigo(a)',
    'Otro',
  ];

  @override
  Widget build(BuildContext context) {
    final datos = widget.datos;
    final tema = FlutterFlowTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            _AdjuntoRegistro(
              titulo: 'Certificado bancario',
              accion: 'Subir PDF o foto',
              archivo: datos.certificado,
              alCambiar: (valor) => datos.certificado = valor,
            ),
            Text(
              'Lo descargas desde la app de tu banco, Nequi o Daviplata.',
              style: tema.bodySmall,
            ),
          ],
        ),
        FormField<bool>(
          initialValue: datos.cuentaPropia,
          validator: (valor) => valor == null ? 'Selecciona Sí o No.' : null,
          builder: (campo) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text('¿La cuenta está a tu nombre? *',
                      style: tema.titleSmall),
                  RadioGroup<bool>(
                    groupValue: campo.value,
                    onChanged: (valor) {
                      campo.didChange(valor);
                      setState(() {
                        datos.cuentaPropia = valor;
                        if (valor == true) {
                          datos.cedulaTitular = null;
                          datos.relacionTitular = '';
                        }
                      });
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final propia in [true, false])
                          SizedBox(
                            width:
                                44 + MediaQuery.textScalerOf(context).scale(22),
                            child: RadioListTile<bool>(
                              value: propia,
                              title: Text(propia ? 'Sí' : 'No',
                                  style: tema.bodyMedium),
                              activeColor: HulpColors.brand,
                              contentPadding: EdgeInsets.zero,
                              horizontalTitleGap: 4,
                              minLeadingWidth: 28,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (campo.errorText case final error?)
                Text(error, style: tema.bodySmall.copyWith(color: tema.error)),
            ],
          ),
        ),
        if (datos.cuentaPropia == false)
          _BloqueRegistro(
            children: [
              Text(
                'Como la cuenta está a nombre de otra persona, necesitamos los datos del titular.',
                style: tema.bodySmall,
              ),
              _AdjuntoRegistro(
                titulo: 'Cédula del titular',
                accion: 'Subir foto',
                archivo: datos.cedulaTitular,
                soloImagen: true,
                alCambiar: (valor) => datos.cedulaTitular = valor,
              ),
              _campoConEtiqueta(
                context,
                'Relación con el titular *',
                DropdownButtonFormField<String>(
                  initialValue: datos.relacionTitular.isEmpty
                      ? null
                      : datos.relacionTitular,
                  decoration: _decoracionCompacta(context)
                      .copyWith(hintText: 'Selecciona'),
                  dropdownColor: tema.secondaryBackground,
                  style: tema.bodyMedium.copyWith(color: tema.primaryText),
                  isExpanded: true,
                  items: [
                    if (datos.relacionTitular.isNotEmpty &&
                        !_relaciones.contains(datos.relacionTitular))
                      DropdownMenuItem(
                        value: datos.relacionTitular,
                        child: Text(datos.relacionTitular),
                      ),
                    for (final opcion in _relaciones)
                      DropdownMenuItem(value: opcion, child: Text(opcion)),
                  ],
                  onChanged: (valor) => datos.relacionTitular = valor ?? '',
                  validator: (valor) =>
                      valor == null ? 'Selecciona la relación.' : null,
                ),
              ),
            ],
          ),
        _BloqueRegistro(
          titulo: 'Seguridad social',
          children: [
            _texto(context, 'EPS', datos.eps, (valor) => datos.eps = valor,
                pista: 'Ej. Sura'),
            _texto(context, 'ARL', datos.arl, (valor) => datos.arl = valor,
                pista: 'Ej. Positiva'),
            _texto(context, 'Fondo de pensiones', datos.pension,
                (valor) => datos.pension = valor,
                pista: 'Ej. Porvenir'),
          ],
        ),
        _BloqueRegistro(
          titulo: 'Autorizaciones',
          fondo: HulpColors.brandSoft,
          children: [
            CheckboxListTile(
              value: datos.autorizaDatos,
              onChanged: (valor) =>
                  setState(() => datos.autorizaDatos = valor == true),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title:
                  const Text('Autorizo el tratamiento de mis datos personales '
                      'conforme a la Ley 1581 de 2012 y a la Política de '
                      'Tratamiento de Datos de Hulp. *'),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (context) => const PoliticasDePrivacidadWidget(
                      desdeRegistro: true,
                    ),
                  ),
                ),
                child: const Text('Política de Tratamiento de Datos'),
              ),
            ),
            CheckboxListTile(
              value: datos.autorizaAntecedentes,
              onChanged: (valor) =>
                  setState(() => datos.autorizaAntecedentes = valor == true),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                  'Autorizo de manera previa, expresa e informada '
                  'a Hulp S.A.S. a consultar, directamente o a través de '
                  'terceros, mis antecedentes judiciales, disciplinarios y '
                  'fiscales y mi presencia en listas restrictivas, para '
                  'validar mi perfil y garantizar la seguridad de los clientes. *'),
            ),
            Text(
              'Ambas son obligatorias para enviar tu registro.',
              style: FlutterFlowTheme.of(context).bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

class ResumenRegistroProveedor extends StatelessWidget {
  const ResumenRegistroProveedor(
      {super.key, required this.datos, required this.tipo});
  final RegistroProveedorDatos datos;
  final String? tipo;

  @override
  Widget build(BuildContext context) {
    final campos = <String, String?>{
      'Fecha de nacimiento': fechaRegistro(datos.nacimiento),
      if (requiereCedulaRegistro(tipo)) ...{
        'Fecha de expedición': fechaRegistro(datos.expedicion),
        'Frente de la cédula': datos.frente?.nombre,
        'Reverso de la cédula': datos.reverso?.nombre,
      },
      'Contacto de emergencia': datos.contacto,
      'Parentesco': datos.parentesco,
      'Teléfono de emergencia': datos.telefono,
      'Certificado bancario': datos.certificado?.nombre,
      'Cuenta a tu nombre': datos.cuentaPropia == null
          ? null
          : (datos.cuentaPropia! ? 'Sí' : 'No'),
      if (datos.cuentaPropia == false) ...{
        'Cédula del titular': datos.cedulaTitular?.nombre,
        'Relación con el titular': datos.relacionTitular,
      },
      if (datos.eps.trim().isNotEmpty) 'EPS': datos.eps,
      if (datos.arl.trim().isNotEmpty) 'ARL': datos.arl,
      if (datos.pension.trim().isNotEmpty) 'Fondo de pensiones': datos.pension,
      'Tratamiento de datos': datos.autorizaDatos ? 'Autorizado' : 'Pendiente',
      'Consulta de antecedentes':
          datos.autorizaAntecedentes ? 'Autorizada' : 'Pendiente',
    };
    final entradas = campos.entries.toList();
    return TarjetaResumenRegistro(
      children: [
        Text('Documentos y autorizaciones',
            style: FlutterFlowTheme.of(context)
                .titleSmall
                .copyWith(color: FlutterFlowTheme.of(context).primaryText)),
        const SizedBox(height: 8),
        for (var i = 0; i < entradas.length; i++)
          FilaResumenRegistro(
            etiqueta: entradas[i].key,
            separador: i < entradas.length - 1,
            valor: Text(
              entradas[i].value?.trim().isNotEmpty == true
                  ? entradas[i].value!
                  : 'Pendiente',
              style: FlutterFlowTheme.of(context)
                  .bodyMedium
                  .copyWith(color: FlutterFlowTheme.of(context).primaryText),
            ),
          ),
      ],
    );
  }
}

class _BloqueRegistro extends StatelessWidget {
  const _BloqueRegistro({this.titulo, this.fondo, required this.children});
  final String? titulo;
  final Color? fondo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondo ?? tema.secondaryBackground,
        border: fondo == null ? Border.all(color: tema.bordesTextField) : null,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (titulo case final encabezado?)
            Text(encabezado,
                style: tema.titleSmall.copyWith(color: tema.primaryText)),
          ...children,
        ],
      ),
    );
  }
}

class _AdjuntoRegistro extends StatelessWidget {
  const _AdjuntoRegistro({
    this.titulo,
    required this.accion,
    required this.archivo,
    required this.alCambiar,
    this.soloImagen = false,
  });

  final String? titulo;
  final String accion;
  final HojaVidaRegistro? archivo;
  final ValueChanged<HojaVidaRegistro> alCambiar;
  final bool soloImagen;

  @override
  Widget build(BuildContext context) {
    return FormField<HojaVidaRegistro>(
      initialValue: archivo,
      validator: (valor) => valor == null ? 'Adjunta este archivo.' : null,
      builder: (campo) {
        Future<void> elegir() async {
          try {
            final valor =
                await HojaVidaRegistro.seleccionar(soloImagen: soloImagen);
            if (valor == null || !campo.mounted) return;
            alCambiar(valor);
            campo.didChange(valor);
          } on FormatException catch (error) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.message)),
            );
          }
        }

        final nombre = campo.value?.nombre;
        final tema = FlutterFlowTheme.of(context);
        return Column(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (titulo case final etiqueta?)
              Text('$etiqueta *', style: tema.labelMedium),
            OutlinedButton(
              onPressed: elegir,
              style: OutlinedButton.styleFrom(
                backgroundColor: HulpColors.brandSoft,
                foregroundColor: HulpColors.brand,
                side:
                    BorderSide(color: HulpColors.brand.withValues(alpha: 0.2)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                minimumSize: const Size(0, 84),
                padding: const EdgeInsets.all(12),
              ),
              child: !soloImagen
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(nombre == null
                            ? Icons.file_upload_outlined
                            : Icons.check),
                        Text(nombre ?? accion, textAlign: TextAlign.center),
                      ],
                    )
                  : Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              Icon(soloImagen
                                  ? Icons.badge_outlined
                                  : Icons.file_upload_outlined),
                              Text(accion,
                                  textAlign: TextAlign.center,
                                  style: tema.labelMedium.copyWith(
                                      color: HulpColors.brand,
                                      fontWeight: FontWeight.w600)),
                              if (nombre != null)
                                Text(nombre,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        if (nombre != null)
                          const Positioned(
                            top: 0,
                            right: 0,
                            child: Icon(Icons.check_circle, size: 18),
                          ),
                      ],
                    ),
            ),
            if (campo.errorText case final error?)
              Text(error, style: tema.bodySmall.copyWith(color: tema.error)),
          ],
        );
      },
    );
  }
}

class _FechaRegistro extends StatelessWidget {
  const _FechaRegistro({
    required this.titulo,
    required this.valor,
    required this.alCambiar,
    this.ayuda,
  });
  final String titulo;
  final DateTime? valor;
  final ValueChanged<DateTime> alCambiar;
  final String? ayuda;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return FormField<DateTime>(
      initialValue: valor,
      validator: (valor) => valor == null ? 'Selecciona la fecha.' : null,
      builder: (campo) {
        final seleccionada = campo.value;
        final mensaje = campo.errorText ?? ayuda;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            _campoConEtiqueta(
              context,
              '$titulo *',
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  textStyle: tema.bodyLarge,
                  backgroundColor: HulpColors.inputSurface,
                  foregroundColor: seleccionada == null
                      ? tema.secondaryText
                      : tema.primaryText,
                  side: BorderSide(
                      color: campo.hasError ? tema.error : HulpColors.border),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(0, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onPressed: () async {
                  final hoy = DateTime.now();
                  final fecha = await showDatePicker(
                    context: context,
                    initialDate:
                        seleccionada ?? DateTime(hoy.year - 18, hoy.month, 1),
                    firstDate: DateTime(1900),
                    lastDate: hoy,
                    initialDatePickerMode: DatePickerMode.year,
                  );
                  if (fecha == null || !campo.mounted) return;
                  alCambiar(fecha);
                  campo.didChange(fecha);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(seleccionada == null
                        ? 'dd/mm/aaaa'
                        : DateFormat('dd/MM/yyyy').format(seleccionada)),
                    const Icon(Icons.calendar_today_outlined, size: 18),
                  ],
                ),
              ),
            ),
            if (mensaje != null)
              Text(mensaje,
                  style: tema.bodySmall.copyWith(
                    color: campo.hasError ? tema.error : tema.secondaryText,
                  )),
          ],
        );
      },
    );
  }
}

Widget _campoConEtiqueta(BuildContext context, String titulo, Widget campo) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      ExcludeSemantics(
        child: Text(titulo, style: FlutterFlowTheme.of(context).labelMedium),
      ),
      Semantics(label: titulo, child: campo),
    ],
  );
}

InputDecoration _decoracionCompacta(BuildContext context,
        {bool estiloRegistro = false}) =>
    _decoracion(context, null).copyWith(
      isDense: true,
      fillColor: HulpColors.inputSurface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(estiloRegistro ? 12 : 22),
        borderSide: const BorderSide(color: HulpColors.border),
      ),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(estiloRegistro ? 12 : 22)),
    );

InputDecoration _decoracion(BuildContext context, String? titulo) {
  final tema = FlutterFlowTheme.of(context);
  return InputDecoration(
    labelText: titulo,
    filled: true,
    fillColor: tema.secondaryBackground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: tema.bordesTextField),
    ),
  );
}

String? _validarTextoRegistro(String? valor) =>
    valor?.trim().isNotEmpty == true ? null : 'Completa este campo.';

Widget _texto(
  BuildContext context,
  String titulo,
  String valor,
  ValueChanged<String> alCambiar, {
  required String pista,
}) =>
    TextFormField(
      initialValue: valor,
      decoration: _decoracion(context, titulo).copyWith(
        hintText: pista,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      onChanged: alCambiar,
    );
