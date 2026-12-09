/// Every route path of the app, in one place.
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/inicio';
  static const hardware = '/hardware';
  static const sensors = '/sensores';
  static const system = '/sistema';

  // A device test opens over the tabs (no bottom bar); `:test` is its slug.
  static const deviceTestPattern = '$system/testes/:test';
  static String deviceTest(String slug) => '$system/testes/$slug';

  // Settings opens over the tabs (no bottom bar); its pages are nested.
  static const settings = '/configuracoes';
  static const help = '$settings/ajuda';
  static const terms = '$settings/termos';
  static const privacy = '$settings/privacidade';
  static const about = '$settings/sobre';

  // Hardware details, nested under the hardware tab so the bar stays.
  static const cpu = '$hardware/cpu';
  static const cpuCores = '$cpu/nucleos';
  static const gpu = '$hardware/gpu';
  static const memory = '$hardware/memoria';
  static const storage = '$hardware/armazenamento';
  static const battery = '$hardware/bateria';
  static const display = '$hardware/tela';
  static const camera = '$hardware/camera';
  static const thermal = '$hardware/termico';
}
