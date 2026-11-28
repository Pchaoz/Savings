/// Pantalla para editar un movimiento ya existente (doc 08: "si
/// apuntaste mal el importe o la categoria, no elimines, edita"). Mismo
/// teclado y selector de categoria que "Nuevo gasto", pero pre-rellenado
/// y sin accesos rapidos (no tienen sentido al editar).
///
/// La fecha SI se puede tocar (pedido por Pol el 29/10/2026: "se me
/// olvido apuntar un gasto de ayer o antes de ayer con su fecha real"),
/// incluso moviendo el movimiento a otro mes -- la regla de oro de la
/// app (recalcular todo siempre) hace que esto sea seguro: el
/// patrimonio total nunca deja de ser saldo inicial + flujo real, mande
/// lo que mande este movimiento. Unico limite: no se puede poner una
/// fecha futura (un gasto ya pasado no puede ser "de mañana"). Si el mes
/// de origen ya habia resuelto su sobrante de caprichos con un numero
/// que deja de cuadrar, la bolsa de ese mes puede pasar a numeros rojos
/// -- a proposito, el mismo aviso honesto que ya existe para cualquier
/// sobregasto (ver `SavingsRepository.updateTransaction`).
///
/// Tampoco se llega nunca a esta pantalla desde una devolucion ni desde
/// un movimiento ya devuelto (movements_screen.dart no lo permite
/// deslizar).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/money.dart';
import '../core/theme/tokens.dart';
import '../data/database.dart';
import '../data/savings_repository.dart';
import 'providers.dart';

class EditMovementScreen extends ConsumerStatefulWidget {
  const EditMovementScreen({required this.movement, super.key});

  final MovementView movement;

  @override
  ConsumerState<EditMovementScreen> createState() => _EditMovementScreenState();
}

class _EditMovementScreenState extends ConsumerState<EditMovementScreen> {
  late final CentsInput _input;
  late final TextEditingController _noteController;
  late DateTime _date;
  CategoryRow? _selectedCategory;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.movement.transaction;
    _input = CentsInput(tx.amountCents.abs());
    _noteController = TextEditingController(text: tx.note ?? '');
    _date = tx.date;
  }

  /// Un movimiento generado por un recurrente solo se puede mover de dia
  /// dentro de su mismo mes (ver `SavingsRepository.cycleRangeFor` para
  /// el porque). Cualquier otro movimiento: cualquier dia hasta hoy.
  bool get _isRecurring => widget.movement.transaction.recurringTemplateId != null;

  /// Solo cambia el dia/mes/año -- conserva la hora original del
  /// movimiento (no importa para los calculos, que son por dia, pero
  /// evita reordenar sin querer el historial dentro del mismo dia).
  Future<void> _pickDate() async {
    final today = DateTime.now();
    var firstDate = DateTime(2000);
    var lastDate = today;
    if (_isRecurring) {
      final monthStartDay = ref.read(appSettingsProvider).value?.monthStartDay ?? 1;
      final yearMonth =
          SavingsRepository.yearMonthOf(widget.movement.transaction.date, monthStartDay);
      final (cycleStart, cycleEnd) =
          SavingsRepository.cycleRangeFor(yearMonth, monthStartDay);
      final cycleLast = cycleEnd.subtract(const Duration(days: 1));
      firstDate = cycleStart;
      if (cycleLast.isBefore(lastDate)) lastDate = cycleLast;
    }
    final picked = await showDatePicker(
      context: context,
      // Solo el dia (sin hora) en los tres, para que la comparacion de
      // rangos no dependa de a que hora se genero el movimiento.
      initialDate: DateUtils.dateOnly(_date),
      firstDate: DateUtils.dateOnly(firstDate),
      lastDate: DateUtils.dateOnly(lastDate),
      helpText: _isRecurring
          ? 'Recurrente: solo días de este mes'
          : 'Fecha del movimiento',
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _date.hour,
        _date.minute,
        _date.second,
      );
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _canSave => !_input.isEmpty && !_saving;

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _saving = true);

    final category = _selectedCategory ?? widget.movement.category;
    final note = _noteController.text.trim();
    final monthStartDay = ref.read(appSettingsProvider).value?.monthStartDay ?? 1;
    final originalYearMonth =
        SavingsRepository.yearMonthOf(widget.movement.transaction.date, monthStartDay);
    final newYearMonth = SavingsRepository.yearMonthOf(_date, monthStartDay);
    final movedMonth = newYearMonth != originalYearMonth;

    await ref.read(repositoryProvider).updateTransaction(
          transactionId: widget.movement.transaction.id,
          categoryId: category.id,
          amountCents: _input.cents,
          date: _date,
          note: note.isEmpty ? null : note,
        );

    ref.invalidate(monthResultProvider);
    ref.invalidate(monthMovementsProvider);

    // Si este gasto se pago con una hucha, `updateTransaction` tambien
    // corrigio el importe (y la fecha) del movimiento de esa hucha (ver
    // el repositorio) — hay que invalidar sus providers tambien para
    // que se note al volver atras.
    final pocketId = widget.movement.transaction.paidFromPocketId;
    if (pocketId != null) {
      ref.invalidate(pocketBalancesProvider);
      ref.invalidate(pocketMovementsProvider(pocketId));
      ref.invalidate(totalPocketsCentsProvider);
    }

    if (!mounted) return;
    // Capturado ANTES de cerrar la pantalla (no despues de `pop()`): el
    // `context` de este State deja de ser seguro de usar en cuanto esta
    // pantalla empieza a desmontarse, pero el `ScaffoldMessengerState`
    // de mas arriba (compartido con Movimientos) sigue siendo valido.
    final messenger = movedMonth ? ScaffoldMessenger.of(context) : null;
    Navigator.of(context).pop();
    // Aviso solo cuando de verdad cambia de mes (pedido por Pol el
    // 29/10/2026 al preguntarle por los limites de esta funcion): asi
    // queda claro que el movimiento ya no esta en el mes que se estaba
    // mirando, sin tener que ir a Movimientos a comprobarlo.
    messenger?.showSnackBar(
      SnackBar(content: Text('Movido a ${_formatYearMonth(newYearMonth)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(visibleCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Editar movimiento')),
      // SingleChildScrollView, no un Column a pantalla completa: al
      // enfocar "Descripcion" se abre el teclado del sistema y con todo
      // fijo no cabia (mismo "RenderFlex overflowed" que en "Nuevo
      // gasto"). Con esto la pantalla se desplaza en vez de desbordar.
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(R.container),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_formatDate(_date), style: T.meta),
                      const SizedBox(width: 4),
                      const Icon(Icons.edit, size: 14),
                    ],
                  ),
                ),
              ),
              if (_isRecurring)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Lo genera un recurrente: puedes cambiarle el día, '
                    'pero no moverlo a otro mes.',
                    style: T.meta,
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 8),
              Text(_input.display, style: T.hero, textAlign: TextAlign.center),
              const Text('EUR', style: T.eyebrow, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _noteController,
                  style: T.body,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Descripción (opcional)',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              categoriesAsync.when(
                // A diferencia de "Nuevo gasto", aqui SI se incluyen las
                // categorias de ingreso: puede que el movimiento a editar
                // sea uno (ej. corregir el importe de la nomina).
                data: (cats) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      // Si la categoria de este movimiento ya esta
                      // oculta (Ajustes > Categorias), la añadimos igual
                      // al final: si no, el chip seleccionado desaparece
                      // y parece que el movimiento se ha quedado sin
                      // categoria.
                      for (final cat in [
                        ...cats,
                        if (!cats.any((c) => c.id == widget.movement.category.id))
                          widget.movement.category,
                      ])
                        ChoiceChip(
                          label: Text(cat.name),
                          selected: (_selectedCategory?.id ?? widget.movement.category.id) ==
                              cat.id,
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        ),
                    ],
                  ),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text('Error: $e')),
                ),
              ),
              _EditKeypad(
                onDigit: (d) => setState(() => _input.pushDigit(d)),
                onDoubleZero: () => setState(() => _input.pushDoubleZero()),
                onBackspace: () => setState(() => _input.backspace()),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _canSave ? _save : null,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Guardar cambios'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _meses = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

String _formatDate(DateTime d) => '${d.day} de ${_meses[d.month - 1]}';

/// "2026-09" -> "septiembre 2026", para el aviso de "Movido a..." al
/// editar una fecha que cambia de mes (29/10/2026). Se duplica a
/// proposito en vez de compartir una funcion comun -- mismo convenio que
/// el resto de pantallas (ver `movements_screen.dart`,
/// `savings_chart_screen.dart`...).
String _formatYearMonth(String yearMonth) {
  final parts = yearMonth.split('-');
  final month = int.parse(parts[1]);
  return '${_meses[month - 1]} ${parts[0]}';
}

/// Identico al de "Nuevo gasto"; se duplica a proposito (es un widget
/// pequeño y privado) para no acoplar las dos pantallas entre si.
class _EditKeypad extends StatelessWidget {
  const _EditKeypad({
    required this.onDigit,
    required this.onDoubleZero,
    required this.onBackspace,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onDoubleZero;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    Widget key(String label, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Center(child: Text(label, style: T.amountLarge)),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          key('1', () => onDigit(1)),
          key('2', () => onDigit(2)),
          key('3', () => onDigit(3)),
        ]),
        Row(children: [
          key('4', () => onDigit(4)),
          key('5', () => onDigit(5)),
          key('6', () => onDigit(6)),
        ]),
        Row(children: [
          key('7', () => onDigit(7)),
          key('8', () => onDigit(8)),
          key('9', () => onDigit(9)),
        ]),
        Row(children: [
          key('00', onDoubleZero),
          key('0', () => onDigit(0)),
          key('⌫', onBackspace),
        ]),
      ],
    );
  }
}
