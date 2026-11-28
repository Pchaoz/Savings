# Changelog

Historial de versiones de la app, de más reciente a más antigua. Se
actualiza con cada entrega (misma información que Ajustes > Acerca de,
dentro de la propia app). A partir de la 1.6.1, una entrega con
novedades se numera "X.Y" (p. ej. "1.6") y un arreglo sobre esa misma
entrega se numera "X.Y.Z" (p. ej. "1.6.1") -- antes siempre se veían
tres números más el número de build (p. ej. "1.6.0+7").

## [1.8] - 2026-09-24

### Añadido
- Buscador de movimientos: un icono de lupa en Movimientos abre una
  barra de búsqueda que busca por texto de la nota en todo el
  historial (no solo en el mes que estás mirando), con los resultados
  agrupados por mes, del más reciente al más antiguo.
- La bolsa de caprichos disponible en Inicio ahora descuenta los
  gastos fijos recurrentes de este mes que todavía no han llegado a su
  día (por ejemplo, una suscripción del día 22 vista desde el día 15),
  para no dar por libre un dinero que en realidad ya está comprometido
  — con una línea debajo explicando cuánto se ha reservado.
- Ahora se pueden editar los recurrentes (nómina, suscripciones...) y
  las huchas de ahorro (nombre y meta) sin tener que borrarlos y
  crearlos de nuevo.
- En Evolución del ahorro, debajo de la línea de ahorro acumulado
  ahora hay un gráfico con el cambio de cada mes respecto al
  anterior, con el importe de cada mes escrito junto a su punto
  (azul si ganaste más, rojo si ganaste menos o perdiste), con dos
  tarjetas nuevas para ver de un vistazo cuál fue tu mejor y tu peor
  mes.

## [1.11] - 2026-10-29

### Añadido
- Ahora se puede editar la fecha de cualquier movimiento (en "Editar
  movimiento", junto al importe) -- incluso moviéndolo a otro mes, por
  si se te olvidó apuntar un gasto el mismo día. Al guardar, si cambia
  de mes, un aviso confirma a cuál se ha movido. Único límite: no se
  puede poner una fecha futura.
- Los movimientos que genera un recurrente (nómina, suscripciones...)
  se pueden cambiar de día, pero solo dentro de su mismo mes: moverlos
  a otro mes podía hacer que se duplicaran o que faltara el del mes
  siguiente.

## [1.10] - 2026-10-28

### Añadido
- Ahora se puede fijar un % de caprichos propio para un mes concreto
  (icono de lápiz junto al % que aparece sobre la bolsa de caprichos,
  en Inicio), sin que afecte a ningún otro mes -- a diferencia de
  cambiar el % global en Ajustes, que recalculaba todos los meses por
  igual y podía dejar un mes anterior en números rojos si ya había
  gastado más caprichos de los que el % nuevo le dejaría.
- El margen de caprichos también se puede fijar como una cantidad fija
  en €/mes en vez de un % (nuevo interruptor en Ajustes > Margen de
  caprichos) -- para quien prefiera un número fijo a un porcentaje
  variable. Se recorta a 0 en un mes en pérdidas, igual que el %, y el
  mismo icono de lápiz de Inicio permite fijar una cantidad propia
  para un mes concreto, igual que ya pasaba con el %.

## [1.9] - 2026-10-08

### Añadido
- En Evolución del ahorro, debajo del gráfico de cambio mes a mes,
  ahora hay otro con el % de ahorro de cada mes (lo ganado entre lo
  que entró ese mes), con dos tarjetas para ver de un vistazo tu mes
  de más y de menos ahorro.
- El aviso de sobrante de caprichos al cambiar de mes pasa de dos a
  tres opciones: guardarlo en el ahorro general (nueva), moverlo a una
  hucha, o acumularlo con los caprichos del mes que viene -- las tres
  muestran ahora un mensaje confirmando cuánto se movió y a dónde.
- En Evolución del ahorro también se puede ver, en vez del % de
  ahorro, el % de sueldo utilizado cada mes (el complementario:
  cuánto de lo que entró se acabó gastando) -- nuevo interruptor en
  Ajustes > Personalización ("Evolución: % de sueldo utilizado") que
  decide cuál de los dos se muestra, ya que son complementarios y no
  tiene sentido ver los dos a la vez.

## [1.7.2] - 2026-09-21

### Añadido
- Bloqueo opcional de la app con PIN (Ajustes > Bloqueo de la app):
  pide el PIN al abrir la app o al volver de segundo plano, con la
  huella o la cara como atajo mas rapido si el movil lo soporta.

### Cambiado
- Guardar la copia de seguridad ya no abre el panel de compartir de
  Android: ahora se elige directamente la carpeta donde guardarla
  (Descargas, Drive, una tarjeta SD...), para poder encontrarla
  despues con mas facilidad.

## [1.7.1] - 2026-09-20

### Cambiado
- El tutorial guiado de Inicio pasa de señalar dos botones a ser un
  asistente que configura la app de verdad: saldo inicial, nómina (si
  cobras una) y margen de caprichos, además de destacar las huchas de
  ahorro, la gráfica de evolución del ahorro y los recurrentes (gastos
  e ingresos que se repiten cada mes, trimestre o año) antes del
  repaso guiado de siempre.
- "Repetir tutorial" (Ajustes > Personalización) ya no vuelve a pedir
  la nómina si ya había una configurada -- evita crear una segunda por
  error.

## [1.7] - 2026-09-20

### Añadido
- Tutorial guiado en Inicio para quien abre la app por primera vez:
  señala la bolsa de caprichos y el botón de apuntar un gasto, con un
  paso a paso de "siguiente"/"saltar". Hecho a mano, sin librerías de
  terceros, igual que el widget de pantalla de inicio.
- Botón "Repetir tutorial" en Ajustes > Personalización.

## [1.6.1] - 2026-09-20

### Cambiado
- Nuevo formato de número de versión (ver nota de arriba). Solo afecta
  a cómo se muestra la versión; no cambia ningún comportamiento de la
  app.

## [1.6] - 2026-09-19

### Añadido
- El widget de la bolsa de caprichos muestra ahora también una barra de
  progreso, igual que en Inicio, con lo gastado del margen disponible.

### Corregido
- El widget se quedaba siempre en verde aunque el mes estuviera en
  negativo; ahora sigue el mismo verde/rojo que "A CAPRICHOS" en Inicio.

## [1.5] - 2026-09-19

### Añadido
- Widget de pantalla de inicio del teléfono con la bolsa de caprichos
  disponible. Se actualiza al abrir la app (o mientras la tengas
  abierta y algo cambie), y tocarlo abre la app.

## [1.4] - 2026-09-19

### Añadido
- Nueva pantalla "Acerca de" en Ajustes, con la versión instalada y este
  historial de cambios.

## [1.3] - 2026-09-19

### Añadido
- Comparativa entre meses en el resumen de categorías de "Evolución del
  ahorro": cada categoría muestra si subió o bajó respecto al mes/ciclo
  anterior.

## [1.2] - 2026-09-01

### Añadido
- "Mes de nómina a nómina": ajuste opcional en Ajustes > Personalización
  para que el "mes" de la app vaya de un día de cobro a otro en vez de
  por calendario.
- Resumen de ingresos y gastos por categoría, integrado en la pantalla
  "Evolución del ahorro".

### Corregido
- "Ahorro total" contaba dinero de nóminas o recurrentes que todavía no
  habían llegado.
- El aviso de mover el sobrante de caprichos a una hucha no aparecía si
  no tenías ninguna hucha creada.
- Podían aparecer nóminas fantasma al activar "mes de nómina a nómina"
  con el día de cobro igual al día de inicio de mes.

## [1.1] - 2026-08-29

### Añadido
- Huchas de ahorro: crear, meter/sacar dinero, meta opcional, aportación
  automática, pagar un gasto con una hucha, borrar una hucha.
- Ingresos puntuales, sin necesidad de crear un recurrente.
- Navegar a meses anteriores desde Inicio y Movimientos.
- Copia de seguridad y restaurar la base de datos.
- Aviso para mover el sobrante de caprichos del mes a una hucha.
- Ocultar y borrar categorías sin usar.
- Gráfica de evolución del ahorro.
- Margen de caprichos personalizable, y ajuste de si el ahorro total
  incluye las huchas.

### Corregido
- Aportaciones automáticas a huchas que a veces se duplicaban la primera
  vez.
- Avisos (SnackBar) que parecían quedarse en pantalla al borrar o
  restaurar varios movimientos seguidos.
- Problema de compilación en Windows con el compilador incremental de
  Kotlin.
- Varios arreglos menores de interfaz (barra de navegación tapando
  botones, desbordamientos con el teclado).

## [1.0] - 2026-08

### Añadido
- Primera versión: gastos e ingresos, categorías, accesos rápidos,
  recurrentes, saldo inicial, resumen mensual en Inicio, ajuste de
  cuadre, papelera con deshacer.
