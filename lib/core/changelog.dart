/// Historial de versiones de la app (Ajustes > Acerca de).
///
/// Se actualiza a mano con cada entrega: una entrada nueva aquí Y la misma
/// entrada en `CHANGELOG.md`, en la raíz del proyecto -- mismo contenido en
/// los dos sitios, uno para leer dentro de la app y otro para verlo desde
/// fuera (o en el propio repositorio). Va de más reciente a más antigua.
library;

/// Convierte la version tecnica de pubspec/Android (p. ej. "1.6.0" o
/// "1.6.1") en el formato que se muestra en la app y en el changelog:
/// sin el ".0" final cuando la entrega no trae ningun arreglo despues
/// de la version con novedades (p. ej. "1.6"), o con el tercer numero
/// tal cual cuando si es un arreglo sobre esa misma version (p. ej.
/// "1.6.1"). El numero de build (`+N`) nunca se muestra aqui.
String displayVersion(String pubspecVersion) {
  final base = pubspecVersion.split('+').first;
  final parts = base.split('.');
  if (parts.length == 3 && parts[2] == '0') {
    return '${parts[0]}.${parts[1]}';
  }
  return base;
}

class ChangelogEntry {
  const ChangelogEntry({
    required this.version,
    required this.date,
    required this.changes,
  });

  final String version;
  final String date;
  final List<String> changes;
}

const appChangelog = <ChangelogEntry>[
  ChangelogEntry(
    version: '1.11',
    date: '29/10/2026',
    changes: [
      'Ahora se puede editar la fecha de cualquier movimiento (en '
          '"Editar movimiento", junto al importe) -- incluso moviendolo '
          'a otro mes, por si se te olvido apuntar un gasto el mismo '
          'dia. Al guardar, si cambia de mes, un aviso confirma a cual '
          'se ha movido. Unico limite: no se puede poner una fecha '
          'futura.',
      'Los movimientos que genera un recurrente (nomina, '
          'suscripciones...) se pueden cambiar de dia, pero solo dentro '
          'de su mismo mes: moverlos a otro mes podia hacer que se '
          'duplicaran o que faltara el del mes siguiente.',
    ],
  ),
  ChangelogEntry(
    version: '1.10',
    date: '28/10/2026',
    changes: [
      'Ahora se puede fijar un % de caprichos propio para un mes '
          'concreto (icono de lapiz junto al % sobre la bolsa de '
          'caprichos, en Inicio), sin que afecte a ningun otro mes -- a '
          'diferencia de cambiar el % global en Ajustes, que podia dejar '
          'un mes anterior en numeros rojos si ya habia gastado mas '
          'caprichos de los que el % nuevo le dejaria.',
      'El margen de caprichos tambien se puede fijar como una cantidad '
          'fija en euros al mes en vez de un % (nuevo interruptor en '
          'Ajustes > Margen de caprichos), recortada a 0 en un mes en '
          'perdidas igual que el %, y con el mismo icono de lapiz de '
          'Inicio para fijar una cantidad propia de un mes concreto.',
    ],
  ),
  ChangelogEntry(
    version: '1.9',
    date: '08/10/2026',
    changes: [
      'En Evolucion del ahorro, debajo del grafico de cambio mes a mes, '
          'ahora hay otro con el % de ahorro de cada mes (lo ganado entre '
          'lo que entro ese mes), con dos tarjetas para ver de un vistazo '
          'tu mes de mas y de menos ahorro.',
      'El aviso de sobrante de caprichos al cambiar de mes pasa de dos a '
          'tres opciones: guardarlo en el ahorro general (nueva), '
          'moverlo a una hucha, o acumularlo con los caprichos del mes '
          'que viene -- las tres muestran ahora un mensaje confirmando '
          'cuanto se movio y a donde.',
      'En Evolucion del ahorro tambien se puede ver, en vez del % de '
          'ahorro, el % de sueldo utilizado cada mes (el complementario: '
          'cuanto de lo que entro se acabo gastando) -- nuevo interruptor '
          'en Ajustes > Personalizacion que decide cual de los dos se '
          'muestra, ya que son complementarios y no tiene sentido ver '
          'los dos a la vez.',
    ],
  ),
  ChangelogEntry(
    version: '1.8',
    date: '24/09/2026',
    changes: [
      'Nuevo buscador de movimientos (icono de lupa en Movimientos): '
          'busca por texto de la nota en todo el historial, no solo en '
          'el mes que estas mirando, y agrupa los resultados por mes.',
      'La bolsa de caprichos disponible en Inicio ahora descuenta los '
          'gastos fijos recurrentes de este mes que todavia no han '
          'llegado a su dia (p. ej. una suscripcion del dia 22 vista '
          'desde el dia 15), para no dar por libre un dinero que en '
          'realidad ya esta comprometido -- con una linea debajo '
          'explicando cuanto se ha reservado.',
      'Ahora se pueden editar los recurrentes (nomina, suscripciones...) '
          'y las huchas de ahorro (nombre y meta) sin tener que '
          'borrarlos y crearlos de nuevo.',
      'En Evolucion del ahorro, debajo de la linea de ahorro acumulado '
          'ahora hay un grafico con el cambio de cada mes respecto al '
          'anterior, con el importe de cada mes escrito junto a su punto '
          '(azul si ganaste mas, rojo si ganaste menos o perdiste), con '
          'dos tarjetas nuevas para ver de un vistazo cual fue tu mejor y '
          'tu peor mes.',
    ],
  ),
  ChangelogEntry(
    version: '1.7.2',
    date: '21/09/2026',
    changes: [
      'Guardar la copia de seguridad ya no abre el panel de compartir '
          'de Android: ahora se elige directamente la carpeta donde '
          'guardarla (Descargas, Drive, una tarjeta SD...), para poder '
          'encontrarla despues con mas facilidad.',
      'Nuevo bloqueo opcional de la app con PIN (Ajustes > Bloqueo de '
          'la app): pide el PIN al abrir la app o al volver de segundo '
          'plano, con la huella o la cara como atajo mas rapido si el '
          'movil lo soporta.',
    ],
  ),
  ChangelogEntry(
    version: '1.7.1',
    date: '20/09/2026',
    changes: [
      'El tutorial guiado de Inicio pasa de señalar dos botones a ser un '
          'asistente que configura la app de verdad: ayuda a poner el '
          'saldo inicial, dar de alta la nómina (si cobras una) y '
          'ajustar el margen de caprichos.',
      'El asistente termina destacando las huchas de ahorro, la '
          'gráfica de evolución del ahorro y los recurrentes (gastos e '
          'ingresos que se repiten cada mes, trimestre o año), y '
          'después sigue con el mismo repaso guiado de la bolsa de '
          'caprichos y el botón de apuntar un gasto.',
      'Repetir el tutorial desde Ajustes ya no vuelve a pedir la '
          'nómina si ya la tenías configurada -- solo la enseña, para no '
          'crear una segunda por error.',
    ],
  ),
  ChangelogEntry(
    version: '1.7',
    date: '20/09/2026',
    changes: [
      'Tutorial guiado para quien abre la app por primera vez: señala la '
          'bolsa de caprichos y el botón de apuntar un gasto, con un paso '
          'a paso sencillo de "siguiente"/"saltar".',
      'Nuevo botón "Repetir tutorial" en Ajustes > Personalización, por '
          'si quieres volver a verlo.',
    ],
  ),
  ChangelogEntry(
    version: '1.6.1',
    date: '20/09/2026',
    changes: [
      'Nuevo formato de numero de version: una entrega con novedades se '
          'muestra como, por ejemplo, "1.6", y un arreglo sobre esa misma '
          'entrega se muestra como "1.6.1" (antes se veia siempre con tres '
          'numeros y el numero de build, tipo "1.6.0+7").',
    ],
  ),
  ChangelogEntry(
    version: '1.6',
    date: '19/09/2026',
    changes: [
      'Arreglado: el widget de la bolsa de caprichos se quedaba siempre '
          'en verde aunque el mes estuviera en negativo.',
      'El widget muestra ahora también una barra de progreso, igual que '
          'en Inicio, con lo gastado del margen disponible.',
    ],
  ),
  ChangelogEntry(
    version: '1.5',
    date: '19/09/2026',
    changes: [
      'Widget de pantalla de inicio del teléfono con la bolsa de '
          'caprichos disponible -- se actualiza al abrir la app y al '
          'tocarlo abre la app.',
    ],
  ),
  ChangelogEntry(
    version: '1.4',
    date: '19/09/2026',
    changes: [
      'Nueva pantalla "Acerca de" en Ajustes, con la versión instalada y '
          'este historial de cambios.',
    ],
  ),
  ChangelogEntry(
    version: '1.3',
    date: '19/09/2026',
    changes: [
      'Comparativa entre meses en el resumen de categorías de "Evolución '
          'del ahorro": cada categoría muestra si subió o bajó respecto al '
          'mes/ciclo anterior.',
    ],
  ),
  ChangelogEntry(
    version: '1.2',
    date: '01/09/2026',
    changes: [
      '"Mes de nómina a nómina": ajuste opcional en Ajustes > '
          'Personalización para que el "mes" de la app vaya de un día de '
          'cobro a otro en vez de por calendario.',
      'Resumen de ingresos y gastos por categoría, integrado en la '
          'pantalla "Evolución del ahorro".',
      'Arreglado: "Ahorro total" contaba dinero de nóminas o recurrentes '
          'que todavía no habían llegado.',
      'Arreglado: el aviso de mover el sobrante de caprichos a una hucha '
          'no aparecía si no tenías ninguna hucha creada.',
      'Arreglado: podían aparecer nóminas fantasma al activar "mes de '
          'nómina a nómina" con el día de cobro igual al día de inicio de '
          'mes.',
    ],
  ),
  ChangelogEntry(
    version: '1.1',
    date: '29/08/2026',
    changes: [
      'Huchas de ahorro: crear, meter/sacar dinero, meta opcional, '
          'aportación automática, pagar un gasto con una hucha, borrar '
          'una hucha.',
      'Ingresos puntuales, sin necesidad de crear un recurrente.',
      'Navegar a meses anteriores desde Inicio y Movimientos.',
      'Copia de seguridad y restaurar la base de datos.',
      'Aviso para mover el sobrante de caprichos del mes a una hucha.',
      'Ocultar y borrar categorías sin usar.',
      'Gráfica de evolución del ahorro.',
      'Margen de caprichos personalizable, y ajuste de si el ahorro '
          'total incluye las huchas.',
      'Varios arreglos de errores e interfaz (aportaciones a huchas '
          'duplicadas, avisos que parecían no desaparecer, compilación en '
          'Windows).',
    ],
  ),
  ChangelogEntry(
    version: '1.0',
    date: 'agosto 2026',
    changes: [
      'Primera versión: gastos e ingresos, categorías, accesos rápidos, '
          'recurrentes, saldo inicial, resumen mensual en Inicio, ajuste '
          'de cuadre, papelera con deshacer.',
    ],
  ),
];
