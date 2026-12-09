import 'package:material_ui/material_ui.dart';

import '../application/faq_item.dart';
import 'help_strings.dart';

/// [HelpStrings] in Spanish.
class HelpStringsEs extends HelpStrings {
  const HelpStringsEs();

  @override
  String get title => 'Centro de ayuda';

  @override
  String get heading => '¿Cómo podemos ayudar?';

  @override
  String get subtitle =>
      'Respuestas a las dudas más comunes. Toca una pregunta para leerla.';

  @override
  String get searchHint => 'Buscar en la ayuda';

  @override
  String get sectionTitle => 'Preguntas frecuentes';

  @override
  String get expandAll => 'Expandir todo';

  @override
  String get collapseAll => 'Contraer todo';

  @override
  String get emptyTitle => 'No se encontró nada';

  @override
  String get emptyMessage =>
      'Prueba con otras palabras o habla con el desarrollador.';

  @override
  String get contactTitle => '¿Aún tienes dudas?';

  @override
  String get contactBody => 'Habla con el desarrollador por correo.';

  @override
  String get contactButton => 'Contacto';

  @override
  String get linkedIn => 'LinkedIn';

  @override
  String get cannotOpen => 'No hay ninguna app disponible para abrir esto.';

  @override
  List<FaqItem> get faq => const [
    FaqItem(
      id: 'dash',
      icon: Icons.help_outline,
      keywords: ['guion', 'no disponible', 'sin valor'],
      question: '¿Por qué algunos valores aparecen como “—”?',
      answer:
          'No todos los dispositivos informan todas las lecturas. Cuando '
          'Android o el fabricante no entrega un valor, Spectra muestra “—” '
          'en lugar de inventar un número.',
    ),
    FaqItem(
      id: 'location',
      icon: Icons.location_on,
      keywords: ['permiso', 'ubicación', 'wi-fi', 'gps'],
      question: '¿Por qué la app pide acceso a la ubicación?',
      answer:
          'Android solo muestra el nombre de la red Wi-Fi a las apps con '
          'acceso a la ubicación. Spectra usa ese acceso solo para leer el '
          'nombre de la red, en tu dispositivo. No se envía nada fuera del '
          'teléfono.',
    ),
    FaqItem(
      id: 'phone',
      icon: Icons.smartphone,
      keywords: ['permiso', 'teléfono', 'operador', 'red móvil'],
      question: '¿Por qué la app pide acceso al teléfono?',
      answer:
          'Para mostrar el tipo de red móvil (2G, 3G, 4G o 5G), Android '
          'exige el permiso de teléfono. Spectra no lee llamadas, contactos '
          'ni tu número.',
    ),
    FaqItem(
      id: 'data',
      icon: Icons.cloud_off,
      keywords: ['privacidad', 'servidor', 'cuenta'],
      question: '¿Mis datos se envían a algún lugar?',
      answer:
          'No. Spectra no tiene cuenta ni servidor; todas las lecturas se '
          'quedan en tu dispositivo.',
    ),
    FaqItem(
      id: 'accuracy',
      icon: Icons.trending_up,
      keywords: ['precisión', 'estimación'],
      question: '¿Las lecturas son precisas?',
      answer:
          'Vienen directamente de Android y del fabricante. Algunos valores '
          'son estimaciones o cambian cada segundo, como la temperatura y la '
          'frecuencia de la CPU.',
    ),
    FaqItem(
      id: 'appearance',
      icon: Icons.settings,
      keywords: ['tema', 'idioma', 'oscuro', 'claro'],
      question: '¿Cómo cambio el tema o el idioma?',
      answer:
          'En Configuración, elige el tema (Claro, Oscuro o Sistema) y toca '
          'Idioma para cambiar el idioma de la app.',
    ),
    FaqItem(
      id: 'history',
      icon: Icons.history,
      keywords: ['histórico', 'segundo plano', 'notificación', 'gráfico'],
      question: '¿Qué es el historial en segundo plano?',
      answer:
          'En Android, Spectra registra CPU, GPU, memoria, batería y '
          'temperaturas cada 10 segundos y guarda los últimos 70 minutos, '
          'solo en tu dispositivo, para los gráficos de la pantalla de '
          'inicio. Una notificación avisa que el registro está activo y '
          'tiene el botón Detener. Lo activas o desactivas en Ajustes, en '
          'Datos.',
    ),
    FaqItem(
      id: 'ios',
      icon: Icons.info,
      keywords: ['iphone', 'apple'],
      question: '¿Por qué el iPhone muestra menos información?',
      answer:
          'iOS entrega menos datos del hardware a las apps. Por eso, en el '
          'iPhone, varias lecturas aparecen como “—”.',
    ),
  ];
}
