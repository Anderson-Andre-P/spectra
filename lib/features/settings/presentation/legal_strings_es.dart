import 'package:material_ui/material_ui.dart';

import '../../../core/constants/contact.dart';
import 'legal_document.dart';
import 'legal_strings.dart';

/// [LegalStrings] in Spanish.
class LegalStringsEs extends LegalStrings {
  const LegalStringsEs();

  static const _meta = 'Versión 1.0 · Vigente desde el 9 de diciembre de 2026';
  static const _footer = '© 2026 ${Contact.owner}';

  @override
  LegalDocument get terms => const LegalDocument(
    title: 'Términos de uso y condiciones',
    meta: _meta,
    intro:
        'Estos términos rigen el uso de Spectra. Al instalar y usar la app, '
        'aceptas estos términos.',
    summaryTitle: 'En resumen',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Todo queda en el dispositivo',
        body: 'Spectra lee datos del hardware y del sistema solo en tu móvil.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Sin cuenta y sin servidor',
        body: 'No hay registro, anuncios ni análisis de uso.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Lecturas informativas',
        body: 'Algunos valores pueden variar o no existir en ciertos equipos.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Aceptación de estos términos',
        body:
            'Al instalar o usar Spectra, aceptas estos términos. Si no estás '
            'de acuerdo, desinstala la app.',
      ),
      LegalSection(
        title: 'Qué hace Spectra',
        body:
            'Spectra muestra información de tu dispositivo: hardware, '
            'sensores y sistema. Solo lee datos; no cambia ningún ajuste del '
            'móvil.',
      ),
      LegalSection(
        title: 'Uso permitido',
        body:
            'Usa la app con fines personales e informativos. No copies, '
            'modifiques ni redistribuyas la app sin autorización.',
      ),
      LegalSection(
        title: 'Precisión de las lecturas',
        body:
            'Las lecturas provienen de Android y del fabricante. Pueden variar '
            'o no existir en algunos equipos; cuando un valor no existe, la '
            'app muestra “—”.',
      ),
      LegalSection(
        title: 'Permisos',
        body:
            'Algunas lecturas piden acceso a la ubicación o al teléfono. La '
            'app explica el motivo antes de pedirlo, y puedes negar o revocar '
            'el acceso en los ajustes del sistema.',
      ),
      LegalSection(
        title: 'Sin cuenta y sin servidor',
        body:
            'Spectra no tiene registro, inicio de sesión ni servidor. Ninguna '
            'lectura sale de tu dispositivo.',
      ),
      LegalSection(
        title: 'Propiedad intelectual',
        body:
            'La app, el nombre Spectra y la interfaz pertenecen a '
            '${Contact.owner}. Las bibliotecas de terceros siguen sus propias '
            'licencias, listadas en Acerca de.',
      ),
      LegalSection(
        title: 'Limitación de responsabilidad',
        body:
            'La app se ofrece tal cual. No hay garantía de que toda lectura '
            'esté disponible o sea exacta, ni responsabilidad por decisiones '
            'tomadas con base en ellas.',
      ),
      LegalSection(
        title: 'Cambios en estos términos',
        body:
            'Estos términos pueden actualizarse. La versión vigente y la fecha '
            'están siempre en la parte superior de esta pantalla.',
      ),
      LegalSection(
        title: 'Contacto',
        body: '¿Dudas sobre estos términos? Escribe a ${Contact.email}.',
      ),
    ],
    questionsTitle: '¿Dudas sobre estos términos?',
    questionsLink: 'Escríbenos desde el Centro de ayuda.',
    footer: _footer,
  );

  @override
  LegalDocument get privacy => const LegalDocument(
    title: 'Política de privacidad',
    meta: _meta,
    intro:
        'Esta política explica qué datos lee Spectra, por qué y qué pasa con '
        'ellos. En una frase: nada sale de tu dispositivo.',
    summaryTitle: 'En resumen',
    summary: [
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Nada sale del móvil',
        body: 'Las lecturas se hacen y se muestran solo en tu dispositivo.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Ninguna recopilación',
        body: 'Sin cuenta, sin anuncios y sin análisis de uso.',
      ),
      LegalPoint(
        icon: Icons.check_circle,
        title: 'Tú decides',
        body: 'Los permisos son opcionales y puedes revocarlos cuando quieras.',
      ),
    ],
    sections: [
      LegalSection(
        title: 'Quién es el responsable',
        body:
            'Spectra es desarrollada y mantenida por ${Contact.owner}, '
            'responsable de esta política. Contacto: ${Contact.email}.',
      ),
      LegalSection(
        title: 'Datos que lee la app',
        body:
            'Información del dispositivo, como procesador, memoria, '
            'almacenamiento, batería, pantalla, cámaras, sensores, red y '
            'sistema. La lectura ocurre en el dispositivo, mientras usas la '
            'app y, en Android con el historial en segundo plano activado, '
            'cada 10 segundos aunque la app esté cerrada.',
      ),
      LegalSection(
        title: 'Datos que la app no recopila',
        body:
            'Spectra no recopila nombre, correo, contactos, mensajes, '
            'llamadas, fotos ni ubicación. No hay cuenta, anuncios ni '
            'herramientas de análisis.',
      ),
      LegalSection(
        title: 'Permisos y por qué',
        body:
            'Ubicación: Android solo informa el nombre de la red Wi-Fi a apps '
            'con este acceso. Teléfono: necesario para mostrar el tipo de red '
            'móvil (2G a 5G). Ambos son opcionales.',
      ),
      LegalSection(
        title: 'Almacenamiento',
        body:
            'La app guarda en el dispositivo tus preferencias, como tema e '
            'idioma. En Android, el historial en segundo plano registra CPU, '
            'GPU, memoria, batería y temperaturas cada 10 segundos y guarda '
            'los últimos 70 minutos en un archivo privado de la app, que '
            'ninguna otra app lee y que nunca sale del teléfono. Puedes '
            'desactivarlo en Ajustes, en Datos, o con el botón Detener de la '
            'notificación. El iPhone no guarda historial. Todo se borra al '
            'desinstalar la app.',
      ),
      LegalSection(
        title: 'Uso compartido',
        body:
            'Ningún dato se envía, vende ni comparte con terceros. La app no '
            'se comunica con servidores.',
      ),
      LegalSection(
        title: 'Menores',
        body:
            'La app no está dirigida a menores y no recopila datos de nadie, '
            'de ninguna edad.',
      ),
      LegalSection(
        title: 'Tus derechos',
        body:
            'Puedes negar o revocar permisos en cualquier momento en los '
            'ajustes del sistema y borrar las preferencias desinstalando la '
            'app.',
      ),
      LegalSection(
        title: 'Cambios',
        body:
            'Si esta política cambia, la nueva versión y la fecha aparecen en '
            'la parte superior de esta pantalla.',
      ),
      LegalSection(
        title: 'Contacto',
        body: '¿Dudas sobre privacidad? Escribe a ${Contact.email}.',
      ),
    ],
    questionsTitle: '¿Dudas sobre esta política?',
    questionsLink: 'Escríbenos desde el Centro de ayuda.',
    footer: _footer,
  );
}
