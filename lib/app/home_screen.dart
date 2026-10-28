/// Pantalla de Inicio (doc 04 + doc 07): además de la bolsa de caprichos,
/// el panorama completo de dinero — ahorro total, lo ganado, patrimonio
/// total y en qué se ha ido el dinero fijo/variable, con flechas arriba
/// para mirar cualquier mes anterior (`selectedYearMonthProvider`,
/// compartido con Movimientos). El botón de "+" para apuntar un
/// movimiento solo aparece en el mes en curso — no tiene sentido apuntar
/// nada "en agosto" con la fecha de hoy si ya estamos en septiembre.
///
/// Los colores respetan la regla del documento de tokens: el verde es
/// solo de la bolsa de caprichos, el ahorro va en azul (C.calm), y solo se
/// tiñe de "gasto" (C.spend) lo que de verdad resta ahorro (un mes en
/// pérdidas).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/money.dart';
import '../core/theme/tokens.dart';
import '../core/treat_widget_bridge.dart';
import '../data/database.dart';
import '../domain/engine/month_calculator.dart' show kDefaultTreatRate;
import '../domain/models/models.dart';
import 'add_expense_screen.dart';
import 'coach_mark_overlay.dart';
import 'movements_screen.dart';
import 'onboarding_screen.dart';
import 'pockets_screen.dart';
import 'providers.dart';
import 'savings_chart_screen.dart';
import 'settings_screen.dart';

const _monthNames = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

String _formatYearMonth(String yearMonth) {
  final parts = yearMonth.split('-');
  final month = int.parse(parts[1]);
  return '${_monthNames[month - 1]} ${parts[0]}';
}

final _treatBagCardKey = GlobalKey();
final _pocketsButtonKey = GlobalKey();
final _chartButtonKey = GlobalKey();
final _addExpenseButtonKey = GlobalKey();
bool _tutorialTriggeredThisSession = false;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedYearMonth = ref.watch(selectedYearMonthProvider);
    final appSettings = ref.watch(appSettingsProvider).value;
    final isCurrentMonth = selectedYearMonth ==
        currentYearMonth(monthStartDay: appSettings?.monthStartDay ?? 1);
    final monthResult = ref.watch(monthResultProvider(selectedYearMonth));
    // % de caprichos de ESTE mes en concreto (pedido por Pol el
    // 28/10/2026): si no tiene uno propio puesto, sigue el % global de
    // Ajustes -- ver `monthTreatRateProvider` y
    // `SavingsRepository.monthTreatRateFor`.
    final monthTreatRateOverride =
        ref.watch(monthTreatRateProvider(selectedYearMonth)).value;
    final effectiveTreatRate =
        monthTreatRateOverride ?? (appSettings?.defaultTreatRate ?? kDefaultTreatRate);
    // Caprichos con cantidad FIJA en vez de % (retomado el 28/10/2026,
    // propuesto el 08/10/2026): interruptor global, mismo patron de
    // mes-propio-o-global que el % de arriba -- ver
    // `monthTreatFixedCentsProvider`/`SavingsRepository.monthTreatFixedCentsFor`.
    final useFixedTreatAmount = appSettings?.useFixedTreatAmount ?? false;
    final monthTreatFixedOverride =
        ref.watch(monthTreatFixedCentsProvider(selectedYearMonth)).value;
    final effectiveTreatFixedCents =
        monthTreatFixedOverride ?? (appSettings?.defaultTreatFixedCents ?? 0);
    final treatRateLabel = useFixedTreatAmount
        ? formatCents(effectiveTreatFixedCents)
        : '${(effectiveTreatRate * 100).round()} %';
    // Solo tiene sentido "lo que aun no ha llegado" mirando el mes en
    // curso -- ver `pendingFixedExpensesProvider`.
    final pendingFixedExpenses =
        isCurrentMonth ? ref.watch(pendingFixedExpensesProvider).value ?? 0 : 0;
    // Widget de pantalla de inicio (bolsa de caprichos disponible): solo
    // se manda al lado nativo cuando se esta mirando el mes en curso (un
    // mes pasado no representa "lo que tienes disponible ahora"), y solo
    // cuando el dato cambia de verdad -- `ref.listen` no dispara en cada
    // rebuild, a diferencia de llamarlo a mano dentro del `.when(data: ...)`.
    // Se resta lo reservado (ver arriba), igual que en la tarjeta de
    // Inicio, para que el widget y la app enseñen siempre el mismo numero.
    ref.listen<AsyncValue<MonthResult>>(monthResultProvider(selectedYearMonth), (previous, next) {
      if (!isCurrentMonth) return;
      final result = next.value;
      if (result == null) return;
      final displayClosing = result.bagClosingCents - pendingFixedExpenses;
      final displayAvailable = result.bagAvailableCents - pendingFixedExpenses;
      TreatWidgetBridge.updateAmount(
        amountText: formatCents(displayClosing),
        overspent: displayClosing < 0,
        spentRatio: displayAvailable <= 0 ? 1.0 : result.bagSpentCents / displayAvailable,
      );
    });
    final showPocketsInTotal = appSettings?.showPocketsInTotal ?? true;
    final totalPockets = ref.watch(totalPocketsCentsProvider).value ?? 0;
    final pendingSweep = ref.watch(pendingTreatSweepProvider).value;
    final forceShowTutorial = ref.watch(forceShowTutorialProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings'),
        actions: [
          IconButton(
            key: _pocketsButtonKey,
            icon: const Icon(Icons.savings_outlined),
            tooltip: 'Huchas de ahorro',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PocketsScreen()),
            ),
          ),
          IconButton(
            key: _chartButtonKey,
            icon: const Icon(Icons.show_chart),
            tooltip: 'Evolución del ahorro',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SavingsChartScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Movimientos',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MovementsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ajustes',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: monthResult.when(
          data: (r) {
            // Con huchas: el saldo de las huchas es SIEMPRE el de ahora
            // (no hay historico por mes), asi que mezclarlo con el cierre
            // de un mes pasado daria una cifra falsa. Se resta / se enseña
            // solo mirando el mes en curso; un mes anterior enseña siempre
            // su cierre real, sin ajustar.
            final totalAhorro = (isCurrentMonth && !showPocketsInTotal)
                ? r.closingBalanceCents - totalPockets
                : r.closingBalanceCents;
            final alreadySeenTutorial = appSettings?.hasSeenTutorial ?? true;
            if (isCurrentMonth &&
                (forceShowTutorial ||
                    (!alreadySeenTutorial && !_tutorialTriggeredThisSession))) {
              _tutorialTriggeredThisSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (!context.mounted) return;
                if (forceShowTutorial) {
                  ref.read(forceShowTutorialProvider.notifier).consume();
                }
                // El asistente (`OnboardingScreen`) configura de verdad los
                // datos -- saldo inicial, nómina, margen de caprichos --;
                // el coachmark de después solo señala dónde está cada cosa
                // en la pantalla. "Saltar tutorial" dentro del asistente
                // corta también el coachmark: ya ha dicho que no quiere
                // nada de esto (ver doc onboarding_screen.dart).
                final completed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => const OnboardingScreen(),
                    fullscreenDialog: true,
                  ),
                );
                if (!context.mounted) return;
                if (completed == false) {
                  await ref.read(repositoryProvider).setHasSeenTutorial(true);
                  ref.invalidate(appSettingsProvider);
                  return;
                }
                showCoachMarks(
                  context: context,
                  steps: [
                    CoachMarkStep(
                      targetKey: _treatBagCardKey,
                      title: 'Tu bolsa de caprichos',
                      message: 'Cada mes, de lo que te sobra tras pagar gastos '
                          'fijos y variables, se aparta aquí automáticamente '
                          'un margen — el dinero que puedes gastar en cosas '
                          'no esenciales sin tocar tu ahorro real.',
                    ),
                    CoachMarkStep(
                      targetKey: _pocketsButtonKey,
                      title: 'Huchas de ahorro',
                      message: 'Aquí puedes crear huchas con nombre propio '
                          'para ahorrar con una meta concreta, sin que '
                          'cuente como gastado.',
                    ),
                    CoachMarkStep(
                      targetKey: _chartButtonKey,
                      title: 'Evolución del ahorro',
                      message: 'Y aquí, una gráfica de cómo ha ido tu ahorro '
                          'mes a mes.',
                    ),
                    CoachMarkStep(
                      targetKey: _addExpenseButtonKey,
                      title: 'Apunta un gasto o ingreso',
                      message: 'Toca aquí para apuntar algo nuevo. Se guarda '
                          'con la fecha de hoy y se descuenta al momento de '
                          'la categoría que elijas.',
                    ),
                  ],
                  onDone: () async {
                    await ref.read(repositoryProvider).setHasSeenTutorial(true);
                    ref.invalidate(appSettingsProvider);
                  },
                );
              });
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        tooltip: 'Mes anterior',
                        onPressed: () => ref.read(selectedYearMonthProvider.notifier).shift(-1),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_formatYearMonth(selectedYearMonth).toUpperCase(), style: T.eyebrow),
                          if (!isCurrentMonth)
                            GestureDetector(
                              onTap: () => ref.read(selectedYearMonthProvider.notifier).resetToCurrent(),
                              child: const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text('Volver al mes actual', style: T.meta),
                              ),
                            ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        tooltip: 'Mes siguiente',
                        onPressed: isCurrentMonth
                            ? null
                            : () => ref.read(selectedYearMonthProvider.notifier).shift(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isCurrentMonth && pendingSweep != null) ...[
                    _TreatSweepBanner(
                      amountCents: pendingSweep.$1,
                      previousYearMonth: pendingSweep.$2,
                      hasPockets: pendingSweep.$3,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _TreatBagCard(
                    key: _treatBagCardKey,
                    result: r,
                    reservedCents: pendingFixedExpenses,
                    rateLabel: treatRateLabel,
                    onEditRate: () => _openMonthTreatRateSheet(
                      context,
                      ref,
                      selectedYearMonth,
                      useFixedAmount: useFixedTreatAmount,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Patrimonio total: ${formatCents(r.netWorthCents)}', style: T.meta),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'AHORRO TOTAL',
                          value: formatCents(totalAhorro),
                          color: C.calm,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'GANADO',
                          value: formatCentsSigned(r.savedCents),
                          color: r.savedCents >= 0 ? C.calm : C.spend,
                        ),
                      ),
                    ],
                  ),
                  if (isCurrentMonth) ...[
                    const SizedBox(height: 8),
                    Text(
                      'En huchas: ${formatCents(totalPockets)}'
                      '${showPocketsInTotal ? '' : ' (aparte del ahorro total)'}',
                      style: T.meta,
                    ),
                  ],
                  const SizedBox(height: 16),
                  _BreakdownCard(result: r),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error: $e', style: T.body),
          ),
        ),
      ),
      floatingActionButton: isCurrentMonth
          ? FloatingActionButton(
              key: _addExpenseButtonKey,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              ),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

/// La caja tintada de verde que mencionaba el documento de tokens ("la
/// unica superficie tenida de la pantalla de inicio") pero que hasta
/// ahora no se usaba. Muestra el importe grande de siempre más, debajo,
/// una barra de cuánto llevas gastado del presupuesto disponible.
class _TreatBagCard extends StatelessWidget {
  const _TreatBagCard({
    super.key,
    required this.result,
    this.reservedCents = 0,
    this.rateLabel,
    this.onEditRate,
  });

  final MonthResult result;

  /// Gastos fijos recurrentes de este mes que aun no han llegado a su dia
  /// (ver `pendingFixedExpensesProvider`) -- se resta aqui, solo para lo
  /// que se MUESTRA, sin tocar `result` (el motor sigue calculando con
  /// dinero real de verdad). 0 en cualquier mes que no sea el actual.
  final int reservedCents;

  /// El margen de caprichos que se esta usando ESTE mes (propio o, en
  /// su defecto, el global de Ajustes), ya formateado -- "10 %" en modo
  /// porcentaje o "50,00 €" en modo cantidad fija (pedido por Pol el
  /// 28/10/2026, modo cantidad fija retomado el mismo dia). Null
  /// mientras `appSettingsProvider` todavia no ha cargado.
  final String? rateLabel;

  /// Abre la hoja para fijar (o quitar) el margen propio de este mes.
  /// Null si todavia no se sabe el margen (ver [rateLabel]) -- no tiene
  /// sentido ofrecer editar algo que ni se ha podido mostrar.
  final VoidCallback? onEditRate;

  @override
  Widget build(BuildContext context) {
    final displayClosing = result.bagClosingCents - reservedCents;
    final displayAvailable = result.bagAvailableCents - reservedCents;
    final ratio = displayAvailable <= 0
        ? 1.0
        : (result.bagSpentCents / displayAvailable).clamp(0.0, 1.0);
    final overspent = displayClosing < 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: C.goTint,
        border: Border.all(color: C.goEdge),
        borderRadius: BorderRadius.circular(R.container),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('A CAPRICHOS', style: T.eyebrow),
              if (rateLabel != null && onEditRate != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onEditRate,
                  borderRadius: BorderRadius.circular(R.container),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(rateLabel!, style: T.eyebrow),
                        const SizedBox(width: 2),
                        const Icon(Icons.edit, size: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            formatCents(displayClosing),
            key: const Key('bagAmount'),
            style: T.hero.copyWith(color: overspent ? C.spend : C.go),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: C.raised,
              color: overspent ? C.spend : C.go,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gastado ${formatCents(result.bagSpentCents)} de '
            '${formatCents(displayAvailable)} disponibles',
            style: T.meta,
          ),
          if (reservedCents > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Reservado por gastos fijos pendientes: ${formatCents(reservedCents)}',
              style: T.meta,
            ),
          ],
        ],
      ),
    );
  }
}

/// Una cifra secundaria con su etiqueta, para el ahorro total y lo
/// ganado este mes. No es un `Card` con sombra a propósito — encaja
/// mejor con el resto de la app, que no usa elevación.
class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(R.container),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.eyebrow),
          const SizedBox(height: 6),
          Text(value, style: T.amountLarge.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Desglose de gastos fijos y variables del mes — no tocan la bolsa de
/// caprichos, pero son la parte del Excel que más se mira para saber en
/// qué se ha ido el dinero.
class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.result});

  final MonthResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(R.container),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('GASTOS DEL MES', style: T.eyebrow),
          const SizedBox(height: 12),
          _BreakdownRow(label: 'Ingresos', value: formatCentsSigned(result.incomeCents)),
          const SizedBox(height: 8),
          _BreakdownRow(label: 'Fijos', value: formatCentsSigned(-result.fixedCents)),
          const SizedBox(height: 8),
          _BreakdownRow(label: 'Variables', value: formatCentsSigned(-result.variableCents)),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: T.body),
        Text(value, style: T.amount),
      ],
    );
  }
}

/// Aviso de "cambio de mes" (ver `pendingTreatSweepProvider`): solo
/// aparece si el mes anterior cerro con algo sin gastar en la bolsa de
/// caprichos y todavia no se ha contestado este mes. Nunca mueve nada
/// sin que el usuario lo confirme aqui mismo.
///
/// **Bug corregido el 01/09/2026**: hasta ahora, sin ninguna hucha
/// creada todavia, este aviso no aparecia nunca (se suprimia entero) --
/// asi que si borrabas tu unica hucha, o todavia no habias creado
/// ninguna, no habia forma de enterarte de que tenias sobrante
/// esperando. Ahora, sin huchas, aparece igual pero invitando a crear
/// una primero en vez de ofrecer el selector.
class _TreatSweepBanner extends ConsumerStatefulWidget {
  const _TreatSweepBanner({
    required this.amountCents,
    required this.previousYearMonth,
    required this.hasPockets,
  });

  final int amountCents;
  final String previousYearMonth;
  final bool hasPockets;

  @override
  ConsumerState<_TreatSweepBanner> createState() => _TreatSweepBannerState();
}

/// **Bug corregido el 08/10/2026**: los tres botones de abajo no se
/// desactivaban mientras se procesaba la pulsacion, asi que un doble
/// toque (facil de hacer si el dialogo de confirmacion tarda un
/// instante en aparecer) disparaba la accion DOS veces -- por ejemplo,
/// "Guardar en ahorro general" dos veces crea dos movimientos
/// "Trasladado al ahorro general" y resta el doble de la bolsa de
/// caprichos. `_busy` bloquea los tres botones en cuanto se pulsa
/// cualquiera de ellos, hasta que esa accion termina de verdad
/// (incluido el dialogo de "Entendido").
class _TreatSweepBannerState extends ConsumerState<_TreatSweepBanner> {
  bool _busy = false;

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPocketPicker(BuildContext context, WidgetRef ref) async {
    final pockets = await ref.read(pocketsProvider.future);
    if (!context.mounted) return;

    final chosen = await showModalBottomSheet<PocketRow>(
      context: context,
      backgroundColor: C.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(R.container)),
      ),
      builder: (_) => _PocketPickerSheet(pockets: pockets, amountCents: widget.amountCents),
    );
    if (chosen == null || !context.mounted) return;

    await ref.read(repositoryProvider).sweepTreatBagToPocket(
          pocketId: chosen.id,
          amountCents: widget.amountCents,
          pocketName: chosen.name,
        );

    ref.invalidate(monthResultProvider);
    ref.invalidate(monthMovementsProvider);
    ref.invalidate(pocketBalancesProvider);
    ref.invalidate(pocketMovementsProvider(chosen.id));
    ref.invalidate(totalPocketsCentsProvider);
    ref.invalidate(appSettingsProvider);
    ref.invalidate(pendingTreatSweepProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${formatCents(widget.amountCents)} movidos a "${chosen.name}".')),
      );
    }
  }

  Future<void> _showResultDialog(BuildContext context, String message) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToGeneralSavings(BuildContext context, WidgetRef ref) async {
    await ref.read(repositoryProvider).sweepTreatBagToSavings(amountCents: widget.amountCents);

    ref.invalidate(monthResultProvider);
    ref.invalidate(monthMovementsProvider);
    ref.invalidate(appSettingsProvider);
    ref.invalidate(pendingTreatSweepProvider);

    if (context.mounted) {
      await _showResultDialog(
        context,
        '${formatCents(widget.amountCents)} guardados en tu ahorro general.',
      );
    }
  }

  Future<void> _accumulate(BuildContext context, WidgetRef ref) async {
    final monthStartDay = ref.read(appSettingsProvider).value?.monthStartDay ?? 1;
    await ref
        .read(repositoryProvider)
        .dismissTreatSweepPrompt(currentYearMonth(monthStartDay: monthStartDay));
    ref.invalidate(appSettingsProvider);
    ref.invalidate(pendingTreatSweepProvider);

    if (context.mounted) {
      await _showResultDialog(
        context,
        '${formatCents(widget.amountCents)} acumulados para el próximo mes de caprichos.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: C.calm.withValues(alpha: 0.10),
        border: Border.all(color: C.calm.withValues(alpha: 0.28)),
        borderRadius: BorderRadius.circular(R.container),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Te sobraron ${formatCents(widget.amountCents)} de caprichos en '
            '${_formatYearMonth(widget.previousYearMonth)}. ¿Qué quieres hacer con '
            'ese dinero?',
            style: T.body,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy ? null : () => _guard(() => _saveToGeneralSavings(context, ref)),
              child: const Text('Guardar en ahorro general'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : widget.hasPockets
                      ? () => _guard(() => _openPocketPicker(context, ref))
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PocketsScreen()),
                          ),
              child: Text(widget.hasPockets ? 'Mover a una hucha' : 'Crear hucha'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _busy ? null : () => _guard(() => _accumulate(context, ref)),
              child: const Text('Acumular para el próximo mes'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Elegir a que hucha mandar el sobrante. Solo lista: no permite crear
/// una hucha nueva desde aqui a proposito, para no complicar un flujo que
/// deberia ser de un par de toques -- si Pol no tiene todavia la hucha
/// que quiere, la crea desde Ajustes y el aviso le sigue esperando
/// (no se marca como contestado hasta que elige algo o pulsa "Seguir
/// acumulando").
class _PocketPickerSheet extends ConsumerWidget {
  const _PocketPickerSheet({required this.pockets, required this.amountCents});

  final List<PocketRow> pockets;
  final int amountCents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(pocketBalancesProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mover ${formatCents(amountCents)} a...', style: T.amountLarge),
            const SizedBox(height: 8),
            for (final pocket in pockets)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.savings_outlined, color: C.calm),
                title: Text(pocket.name),
                subtitle: Text(formatCents(balancesAsync.value?[pocket.id] ?? 0)),
                onTap: () => Navigator.of(context).pop(pocket),
              ),
          ],
        ),
      ),
    );
  }
}

/// Abre la hoja para fijar (o quitar) el % de caprichos propio de
/// [yearMonth] -- pedido por Pol el 28/10/2026 (ver nota en
/// `_TreatBagCard` y `SavingsRepository.setMonthTreatRate`).
Future<void> _openMonthTreatRateSheet(
  BuildContext context,
  WidgetRef ref,
  String yearMonth, {
  required bool useFixedAmount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: C.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(R.container)),
    ),
    builder: (_) => useFixedAmount
        ? _MonthTreatFixedAmountSheet(yearMonth: yearMonth)
        : _MonthTreatRateSheet(yearMonth: yearMonth),
  );
}

/// Hoja para fijar el % de caprichos SOLO de [yearMonth] -- a diferencia
/// de la de Ajustes > Margen de caprichos (`_TreatRateSheet` en
/// `settings_screen.dart`), que cambia el valor por defecto de TODOS los
/// meses que no tengan ya uno propio. Pedido por Pol el 28/10/2026: subir
/// el % global para un mes en el que cobró más dejaba en números rojos
/// cualquier mes anterior que ya hubiera gastado más caprichos de los
/// que el % nuevo (más bajo que el que tenía puesto antes) le dejaría --
/// fijar un % propio de un mes concreto no toca ningún otro mes, porque
/// `Months.treatRate` ya se lee con prioridad sobre el global en la
/// cadena de cálculo (`SavingsRepository.monthResult`).
///
/// El campo vacío significa "sin % propio, usa el global" -- a propósito
/// distinto de la hoja de Ajustes, donde vacío es "vuelve al 10 % de
/// fábrica": aquí "vacío" tiene que poder significar "seguir el % global
/// que sea en cada momento", no un número fijo.
class _MonthTreatRateSheet extends ConsumerStatefulWidget {
  const _MonthTreatRateSheet({required this.yearMonth});

  final String yearMonth;

  @override
  ConsumerState<_MonthTreatRateSheet> createState() => _MonthTreatRateSheetState();
}

class _MonthTreatRateSheetState extends ConsumerState<_MonthTreatRateSheet> {
  final _controller = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double? _parsePercent(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    final normalized = trimmed.replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null || value < 0) return null;
    return value / 100;
  }

  Future<void> _save() async {
    final rate = _parsePercent(_controller.text);
    setState(() => _saving = true);

    await ref.read(repositoryProvider).setMonthTreatRate(
          yearMonth: widget.yearMonth,
          rate: rate,
        );
    ref.invalidate(monthTreatRateProvider);
    ref.invalidate(monthResultProvider);

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final overrideAsync = ref.watch(monthTreatRateProvider(widget.yearMonth));
    final globalPercent =
        ((ref.watch(appSettingsProvider).value?.defaultTreatRate ?? kDefaultTreatRate) * 100)
            .round();

    overrideAsync.whenData((override) {
      if (!_prefilled) {
        _prefilled = true;
        if (override != null) {
          _controller.text = (override * 100).round().toString();
        }
      }
    });

    final hasOwnRate = overrideAsync.value != null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '% DE CAPRICHOS DE ${_formatYearMonth(widget.yearMonth).toUpperCase()}',
              style: T.eyebrow,
            ),
            const SizedBox(height: 8),
            Text(
              'Solo cambia este mes -- los demás siguen con su propio % '
              'o con el global ($globalPercent % ahora mismo). Déjalo en '
              'blanco para que este mes también siga el global.',
              style: T.meta,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: T.amountLarge,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(suffixText: '%'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: !_saving ? _save : null,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Guardar'),
              ),
            ),
            if (hasOwnRate) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: !_saving
                      ? () {
                          _controller.clear();
                          _save();
                        }
                      : null,
                  child: const Text('Quitar el % propio de este mes'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Igual que [_MonthTreatRateSheet] pero para el modo de cantidad fija
/// (`AppSettings.useFixedTreatAmount`, retomado el 28/10/2026): guarda en
/// centimos en `Months.treatFixedCents`. Mismo significado del campo
/// vacío que la hoja del %: "sin cantidad propia, sigue la global de
/// Ajustes" -- a diferencia de la hoja global equivalente
/// (`_TreatFixedAmountSheet` en `settings_screen.dart`), donde vacío
/// vuelve a 0.
class _MonthTreatFixedAmountSheet extends ConsumerStatefulWidget {
  const _MonthTreatFixedAmountSheet({required this.yearMonth});

  final String yearMonth;

  @override
  ConsumerState<_MonthTreatFixedAmountSheet> createState() =>
      _MonthTreatFixedAmountSheetState();
}

class _MonthTreatFixedAmountSheetState
    extends ConsumerState<_MonthTreatFixedAmountSheet> {
  final _controller = TextEditingController();
  bool _prefilled = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? _parseEuros(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    final normalized = trimmed.replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null || value < 0) return null;
    return (value * 100).round();
  }

  Future<void> _save() async {
    final cents = _parseEuros(_controller.text);
    setState(() => _saving = true);

    await ref.read(repositoryProvider).setMonthTreatFixedCents(
          yearMonth: widget.yearMonth,
          cents: cents,
        );
    ref.invalidate(monthTreatFixedCentsProvider);
    ref.invalidate(monthResultProvider);

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final overrideAsync = ref.watch(monthTreatFixedCentsProvider(widget.yearMonth));
    final globalLabel = formatCents(
      ref.watch(appSettingsProvider).value?.defaultTreatFixedCents ?? 0,
    );

    overrideAsync.whenData((override) {
      if (!_prefilled) {
        _prefilled = true;
        if (override != null && override > 0) {
          _controller.text = (override / 100).toStringAsFixed(2).replaceAll('.', ',');
        }
      }
    });

    final hasOwnAmount = overrideAsync.value != null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CAPRICHOS DE ${_formatYearMonth(widget.yearMonth).toUpperCase()}',
              style: T.eyebrow,
            ),
            const SizedBox(height: 8),
            Text(
              'Solo cambia este mes -- los demás siguen con su propia '
              'cantidad o con la global ($globalLabel ahora mismo). '
              'Déjalo en blanco para que este mes también siga la global.',
              style: T.meta,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: T.amountLarge,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(suffixText: '€'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: !_saving ? _save : null,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Guardar'),
              ),
            ),
            if (hasOwnAmount) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: !_saving
                      ? () {
                          _controller.clear();
                          _save();
                        }
                      : null,
                  child: const Text('Quitar la cantidad propia de este mes'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
