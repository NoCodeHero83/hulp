import 'package:flutter/material.dart';

bool get usaEstadosSprint3Cliente => true;

String etiquetaEstadoSprint3Cliente(String? estado) => switch (estado) {
      'entrantes' => 'Pendiente',
      'confirmado' => 'Confirmado',
      'aceptadas' || 'iniciadas' => 'Aceptado',
      'en camino' => 'En camino',
      'en proceso' => 'En curso',
      'finalizadas' => 'Finalizado',
      'cancelada' || 'canceladas' => 'Cancelado',
      'reagendada' || 'reagendadas' => 'Reagendada',
      _ => 'Estado desconocido',
    };

bool coincideFiltroEstadoSprint3(String? estado, String filtro) {
  final etiqueta = etiquetaEstadoSprint3Cliente(estado);
  if (filtro == 'Activa') return etiqueta == 'En camino';
  if (filtro == 'Finalizado' && etiqueta == 'Reagendada') return true;
  return etiqueta == filtro;
}

Color fondoEstadoSprint3Cliente(String? estado) => switch (estado) {
      'confirmado' => const Color(0xFFD9EEE2),
      'aceptadas' || 'iniciadas' => const Color(0xFFDAE7F6),
      'en camino' => const Color(0xFFE9E0F6),
      'en proceso' => const Color(0xFFFFE9CC),
      'finalizadas' => const Color(0xFF2D664F),
      'cancelada' || 'canceladas' || 'reagendada' || 'reagendadas' =>
        const Color(0xFFF9DCDF),
      _ => const Color(0xFFDFDFDF),
    };

Color textoEstadoSprint3Cliente(String? estado) => switch (estado) {
      'confirmado' => const Color(0xFF214E3D),
      'aceptadas' || 'iniciadas' => const Color(0xFF234875),
      'en camino' => const Color(0xFF4C3276),
      'en proceso' => const Color(0xFFED8600),
      'finalizadas' => const Color(0xFFFFFFFF),
      'cancelada' || 'canceladas' || 'reagendada' || 'reagendadas' =>
        const Color(0xFFBC1021),
      _ => const Color(0xFF606060),
    };
