/// Calcula los importes que se muestran y guardan para un ítem del recibo.
({double cantidad, double precioUnitario, double total})? calcularImportesItem({
  required bool esMaterial,
  required String cantidad,
  required String precio,
}) {
  double? numero(String texto) {
    final valor = texto.trim();
    if (!RegExp(r'^(?:\d+(?:[.,]\d+)?|[.,]\d+)$').hasMatch(valor)) {
      return null;
    }
    final numero = double.tryParse(valor.replaceAll(',', '.'));
    return numero != null && numero.isFinite ? numero : null;
  }

  final unidades = esMaterial ? numero(cantidad) : 1.0;
  final valorUnitario = numero(precio);
  if (unidades == null ||
      unidades <= 0 ||
      valorUnitario == null ||
      valorUnitario < 0) {
    return null;
  }
  final total = unidades * valorUnitario;
  if (!total.isFinite) return null;
  return (cantidad: unidades, precioUnitario: valorUnitario, total: total);
}
