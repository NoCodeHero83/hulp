import '/flutter_flow/hulp_colors.dart';
import '/flutter_flow/hulp_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Encabezado exclusivo de Inicio; no altera el estilo de las subpantallas.
class InicioEncabezado extends StatelessWidget implements PreferredSizeWidget {
  const InicioEncabezado({
    super.key,
    required this.onSearch,
    required this.onNotifications,
    required this.notificationsEnabled,
    required this.twoRows,
  });

  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final bool notificationsEnabled;
  final bool twoRows;

  @override
  Size get preferredSize => Size.fromHeight(twoRows ? 112 : 74);

  @override
  Widget build(BuildContext context) {
    final title = Text(
      'Hulp',
      style: HulpTextStyles.header.copyWith(
        color: HulpColors.brand,
        fontSize: 24,
        fontWeight: FontWeight.w800,
      ),
    );
    final notification = Semantics(
      button: true,
      toggled: notificationsEnabled,
      label: notificationsEnabled
          ? 'Notificaciones activadas'
          : 'Notificaciones desactivadas',
      child: IconButton(
        tooltip: notificationsEnabled
            ? 'Desactivar notificaciones'
            : 'Activar notificaciones',
        onPressed: onNotifications,
        icon: Icon(
          notificationsEnabled
              ? Icons.notifications_none_outlined
              : Icons.notifications_off_outlined,
          color: HulpColors.textPrimary,
          size: 27,
        ),
      ),
    );
    final search = Semantics(
      button: true,
      label: 'Busca un servicio',
      child: Material(
        color: HulpColors.surface,
        shape: StadiumBorder(
          side: BorderSide(color: HulpColors.border, width: 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onSearch,
          child: SizedBox(
            height: 47,
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(Icons.search_rounded,
                    size: 24, color: HulpColors.textMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Busca un servicio...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HulpTextStyles.input.copyWith(
                      color: HulpColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: preferredSize.height,
      backgroundColor: HulpColors.background,
      foregroundColor: HulpColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: twoRows
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [title, const Spacer(), notification],
                  ),
                  search,
                ],
              )
            : Row(
                children: [
                  title,
                  const SizedBox(width: 14),
                  Expanded(child: search),
                  const SizedBox(width: 8),
                  notification,
                ],
              ),
      ),
    );
  }
}
