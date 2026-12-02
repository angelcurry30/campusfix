import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduce fallos del servicio sin exponer consultas, claves o detalles internos.
String dataErrorMessage(Object error, String fallback) {
  if (error is TimeoutException) {
    return 'La operación tardó demasiado. Actualiza los reportes antes de volver a intentarlo.';
  }
  if (error is PostgrestException) {
    return switch (error.code) {
      'PGRST116' => 'El reporte ya no está disponible. Actualiza la lista.',
      '23503' =>
        'Una opción del catálogo cambió. Actualiza los datos y vuelve a intentarlo.',
      '23514' ||
      '22001' ||
      '23502' => 'Revisa los campos obligatorios y la longitud de los textos.',
      '42501' => 'No tienes permiso para completar esta operación.',
      _ => fallback,
    };
  }
  return fallback;
}
