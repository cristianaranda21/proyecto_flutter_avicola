import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui.dart';

enum _OperacionTipo { gasto, ingreso }

class FinanzasPage extends StatefulWidget {
  const FinanzasPage({super.key});

  @override
  State<FinanzasPage> createState() => _FinanzasPageState();
}

class _FinanzasPageState extends State<FinanzasPage> {
  AppState get _state => AppState.instance;
  String _filtroTipo = 'Todos'; // 'Todos', 'Ingresos', 'Gastos'
  final _busquedaGalponController = TextEditingController();
  String _busquedaGalpon = '';
  bool _checkedArguments = false;
  bool _transferDialogOpened = false;
  final _historialKey = GlobalKey();
  final _transferDetailsKey = GlobalKey();
  Clasificacion? _clasificacionTransferida;

  @override
  void dispose() {
    _busquedaGalponController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedArguments) {
      _checkedArguments = true;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['soloIngresos'] == true) {
        _filtroTipo = 'Ingresos';
        final clasificacionId = args['clasificacionId'];
        if (clasificacionId is String) {
          for (final clasificacion in _state.clasificaciones) {
            if (clasificacion.id == clasificacionId) {
              _clasificacionTransferida = clasificacion;
              break;
            }
          }
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              _transferDialogOpened ||
              _clasificacionTransferida == null) {
            return;
          }
          _transferDialogOpened = true;
          _showAddDialog(context, clasificacion: _clasificacionTransferida);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _state.ensureSeeded();

    return AppShell(
      currentRoute: AppRoutes.finanzas,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeader(
                  title: 'Control de Finanzas Avícolas',
                  subtitle:
                      'Monitorea ingresos, gastos y costos de producción por todos los galpones.',
                  action: wide ? _registrarButton() : null,
                ),
                const SizedBox(height: 24),
                wide
                    ? Row(children: [Expanded(child: _summaryCards())])
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _summaryCards(),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _registrarButton(),
                          ),
                        ],
                      ),
                if (_clasificacionTransferida != null) ...[
                  const SizedBox(height: 20),
                  _clasificacionCard(
                    clasificacion: _clasificacionTransferida,
                    key: _transferDetailsKey,
                  ),
                ],
                const SizedBox(height: 24),
                _financialCharts(),
                const SizedBox(height: 24),
                if (_clasificacionTransferida == null) _clasificacionCard(),
                const SizedBox(height: 24),
                _historialCard(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _registrarButton() {
    return Builder(
      builder: (ctx) => ElevatedButton.icon(
        onPressed: () => _showAddDialog(ctx),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Registrar Operación'),
      ),
    );
  }

  Widget _summaryCards() {
    final cards = [
      (
        'Ingresos de Ventas',
        Formatters.currency(_state.ingresosVentas),
        AppColors.success,
      ),
      (
        'Gastos Operativos',
        Formatters.currency(_state.gastosOperativos),
        AppColors.danger,
      ),
      (
        'Utilidad Neta',
        Formatters.currency(_state.utilidadNeta),
        AppColors.emerald900,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                _summaryCard(cards[i]),
                if (i < cards.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }
        return Row(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              Expanded(child: _summaryCard(cards[i])),
              if (i < cards.length - 1) const SizedBox(width: 16),
            ],
          ],
        );
      },
    );
  }

  Widget _summaryCard((String, String, Color) c) {
    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.$1, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 8),
          Text(
            c.$2,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: c.$3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _flujoCard() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    const months = [
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    final incomeByMonth = List<double>.filled(12, 0);
    final expenseByMonth = List<double>.filled(12, 0);
    for (final t in _state.transacciones) {
      final d = _parse(t.fecha);
      final monthIndex = d == null ? 0 : d.month - 1;
      if (t.isIngreso) {
        incomeByMonth[monthIndex] += t.monto;
      } else {
        expenseByMonth[monthIndex] += t.monto;
      }
    }
    final maxValue = [
      ...incomeByMonth,
      ...expenseByMonth,
    ].fold<double>(0, (a, b) => a > b ? a : b);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Flujo de Efectivo Mensual',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth = compact ? 480.0 : constraints.maxWidth;
              return SizedBox(
                height: 150,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: chartWidth,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 12; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _bar(
                                        incomeByMonth[i],
                                        maxValue,
                                        AppColors.success,
                                        compact: compact,
                                      ),
                                      const SizedBox(width: 3),
                                      _bar(
                                        expenseByMonth[i],
                                        maxValue,
                                        AppColors.danger,
                                        compact: compact,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    months[i],
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _state.transacciones.isEmpty
                      ? 'Viabilidad Financiera: Sin movimientos registrados'
                      : 'Viabilidad Financiera: ${_state.viabilidad.toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _financialCharts() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 1100) {
          return Column(
            children: [
              _flujoCard(),
              const SizedBox(height: 24),
              _expenseDistributionCard(),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _flujoCard()),
            const SizedBox(width: 24),
            Expanded(child: _expenseDistributionCard()),
          ],
        );
      },
    );
  }

  Widget _bar(double value, double max, Color color, {required bool compact}) {
    final h = max == 0 ? 2.0 : (100 * (value / max)).clamp(2.0, 100.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: h),
      duration: const Duration(milliseconds: 700),
      builder: (context, height, _) => Container(
        width: compact ? 7 : 10,
        height: height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _expenseDistributionCard() {
    final gastos = _state.gastoPorCategoria;
    final totalGastos = _state.gastosOperativos;
    final categories = [
      CategoriaFinanciera.alimentos,
      CategoriaFinanciera.salud,
      CategoriaFinanciera.infraestructura,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 520
            ? 1
            : constraints.maxWidth < 900
            ? 2
            : categories.length;
        return SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Distribución de Gastos',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 4),
              const Text(
                'Calculado dinámicamente desde tus registros',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 8,
                childAspectRatio: switch (columns) {
                  1 => 1.5,
                  2 => 1.25,
                  _ => 0.95,
                },
                children: [
                  for (final cat in categories)
                    _expenseCategoryIndicator(
                      cat,
                      gastos[cat] ?? 0,
                      totalGastos == 0
                          ? 0
                          : (gastos[cat] ?? 0) / totalGastos * 100,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Viabilidad Financiera:',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      totalGastos == 0
                          ? 'Sin gastos registrados'
                          : 'Flujo de caja ${_state.viabilidad >= 0 ? 'saludable' : 'en déficit'} · ${_state.viabilidad.toStringAsFixed(0)}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _expenseCategoryIndicator(
    CategoriaFinanciera category,
    double amount,
    double percentage,
  ) {
    final color = switch (category) {
      CategoriaFinanciera.alimentos => AppColors.success,
      CategoriaFinanciera.salud => AppColors.danger,
      CategoriaFinanciera.infraestructura => AppColors.warning,
      CategoriaFinanciera.ventaHuevos => AppColors.info,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percentage.clamp(0, 100)),
          duration: const Duration(milliseconds: 700),
          builder: (context, value, _) => SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 7,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 7,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  '${value.toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          category.label.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          Formatters.currency(amount),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ],
    );
  }

  Widget _clasificacionCard({Clasificacion? clasificacion, Key? key}) {
    final vendidos = clasificacion == null
        ? _state.panalesVendidos
        : {
            for (final tipo in Clasificacion.tipoKeys)
              tipo: (clasificacion.tipos[tipo] ?? 0) ~/ 30,
          };
    return SectionCard(
      key: key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Clasificación (Tipo)',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          if (clasificacion != null) ...[
            const SizedBox(height: 8),
            Text(
              'Ingreso de ${clasificacion.fecha} · ${clasificacion.galpon}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    for (var i = 0; i < Clasificacion.tipoKeys.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _clasificacionMobileCard(
                        Clasificacion.tipoKeys[i],
                        vendidos,
                      ),
                    ],
                  ],
                );
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('TIPO')),
                    DataColumn(label: Text('PANAL VENDIDO')),
                    DataColumn(label: Text('PRECIO PANAL')),
                    DataColumn(label: Text('TOTAL INGRESOS')),
                  ],
                  rows: [
                    for (final k in Clasificacion.tipoKeys)
                      DataRow(
                        cells: [
                          DataCell(
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: kEggTypeColors[k],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tipo $k',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text('${vendidos[k] ?? 0} pnl')),
                          DataCell(
                            Text(
                              Formatters.currency(
                                Clasificacion.precios[k] ?? 0,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              Formatters.currency(
                                (vendidos[k] ?? 0) *
                                    (Clasificacion.precios[k] ?? 0),
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _clasificacionMobileCard(String tipo, Map<String, int> vendidos) {
    final cantidad = vendidos[tipo] ?? 0;
    final precio = Clasificacion.precios[tipo] ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: kEggTypeColors[tipo],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tipo $tipo',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$cantidad pnl',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Precio panal',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              Text(Formatters.currency(precio)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total ingresos',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              Text(
                Formatters.currency(cantidad * precio),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _historialCard() {
    final allItems = _state.transacciones;
    final items = allItems.where((t) {
      final coincideTipo =
          _filtroTipo == 'Todos' ||
          (_filtroTipo == 'Ingresos' && t.isIngreso) ||
          (_filtroTipo == 'Gastos' && !t.isIngreso);
      final coincideGalpon =
          _busquedaGalpon.isEmpty ||
          t.galpon.toLowerCase().contains(_busquedaGalpon.toLowerCase());
      return coincideTipo && coincideGalpon;
    }).toList();

    return SectionCard(
      key: _historialKey,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Historial Financiero',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _busquedaGalponController,
                  onChanged: (value) {
                    setState(() => _busquedaGalpon = value.trim());
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar por galpón...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _busquedaGalpon.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: () {
                              _busquedaGalponController.clear();
                              setState(() => _busquedaGalpon = '');
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              message:
                  'No hay registros financieros que coincidan con la búsqueda.',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 700) {
                  return Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _transaccionMobileCard(items[i]),
                      ],
                    ],
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('FECHA / GALPÓN')),
                      DataColumn(label: Text('CONCEPTO')),
                      DataColumn(label: Text('CATEGORÍA')),
                      DataColumn(label: Text('MONTO')),
                      DataColumn(label: Text('ESTADO')),
                      DataColumn(label: Text('ACCIONES')),
                    ],
                    rows: [
                      for (final t in items)
                        DataRow(
                          cells: [
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    t.hora.isEmpty
                                        ? t.fecha
                                        : '${t.fecha} · ${t.hora}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    t.galpon,
                                    style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(t.concepto)),
                            DataCell(
                              StatusChip(
                                label: t.categoria.label,
                                color: t.isIngreso
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                            DataCell(_montoText(t)),
                            DataCell(
                              StatusChip(
                                label: t.estado,
                                color: t.estado == 'Completado'
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [_editButton(t), _deleteButton(t)],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _transaccionMobileCard(TransaccionFinanciera t) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.concepto,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${t.fecha}${t.hora.isEmpty ? '' : ' · ${t.hora}'} • ${t.galpon}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [_editButton(t), _deleteButton(t)],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(
                label: t.categoria.label,
                color: t.isIngreso ? AppColors.success : AppColors.warning,
              ),
              StatusChip(
                label: t.estado,
                color: t.estado == 'Completado'
                    ? AppColors.success
                    : AppColors.warning,
              ),
              _montoText(t),
            ],
          ),
        ],
      ),
    );
  }

  Widget _montoText(TransaccionFinanciera t) {
    return Text(
      '${t.isIngreso ? '+' : '-'}${Formatters.currency(t.monto)}',
      style: TextStyle(
        fontWeight: FontWeight.w800,
        color: t.isIngreso ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Widget _deleteButton(TransaccionFinanciera t) {
    return IconButton(
      tooltip: 'Eliminar',
      icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
      onPressed: () async {
        final pageContext = context;
        final ok = await confirmDialog(
          pageContext,
          title: 'Eliminar transacción',
          message:
              '¿Estás seguro de eliminar la operación "${t.concepto}" (${Formatters.currency(t.monto)})?',
        );
        if (!ok || !pageContext.mounted) return;
        _state.removeTransaccion(t.id);
        showAppToast(
          pageContext,
          title: '¡Registro eliminado!',
          message: 'La transacción se ha eliminado correctamente.',
          isDelete: true,
        );
      },
    );
  }

  Widget _editButton(TransaccionFinanciera t) {
    return IconButton(
      tooltip: 'Editar operación',
      icon: const Icon(Icons.edit_outlined, size: 20),
      onPressed: () => _showAddDialog(context, transaccion: t),
    );
  }

  DateTime? _parse(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  Future<void> _showAddDialog(
    BuildContext context, {
    Clasificacion? clasificacion,
    TransaccionFinanciera? transaccion,
  }) async {
    final state = AppState.instance;
    final concepto = TextEditingController(
      text:
          transaccion?.concepto ??
          (clasificacion == null ? '' : 'Venta de huevos'),
    );
    final galponInicial = transaccion?.galpon ?? clasificacion?.galpon;
    String? galpon = galponInicial == 'Ninguno'
        ? 'Ninguno'
        : state.galpones.contains(galponInicial)
        ? galponInicial
        : state.galpones.first;
    String? ubicacionSeleccionada = galpon == 'Ninguno'
        ? 'none'
        : 'galpon:$galpon';
    final ubicacionesDisponibles = <String>[
      'none',
      for (final value in state.galpones) 'galpon:$value',
    ];
    final monto = TextEditingController(
      text:
          (transaccion?.monto ?? clasificacion?.totalDinero)?.toString() ?? '',
    );
    final fecha = TextEditingController(
      text: transaccion?.fecha ?? clasificacion?.fecha ?? Formatters.today(),
    );
    final cantidad = TextEditingController(
      text: transaccion?.cantidad.toString() ?? '0',
    );
    final precioUnitario = TextEditingController(
      text: transaccion?.precioUnitario.toString() ?? '0',
    );
    var operacionTipo = transaccion != null
        ? (transaccion.isIngreso
              ? _OperacionTipo.ingreso
              : _OperacionTipo.gasto)
        : clasificacion == null
        ? _OperacionTipo.gasto
        : _OperacionTipo.ingreso;
    CategoriaFinanciera categoria =
        transaccion?.categoria ??
        (clasificacion == null
            ? CategoriaFinanciera.alimentos
            : CategoriaFinanciera.ventaHuevos);
    String estado = transaccion?.estado ?? 'Completado';
    var saved = false;

    void actualizarMonto(StateSetter setDialogState) {
      final cantidadValue =
          double.tryParse(cantidad.text.trim().replaceAll(',', '.')) ?? 0;
      final precioValue =
          double.tryParse(precioUnitario.text.trim().replaceAll(',', '.')) ?? 0;
      setDialogState(() {
        monto.text = (cantidadValue * precioValue).toStringAsFixed(
          (cantidadValue * precioValue) % 1 == 0 ? 0 : 2,
        );
      });
    }

    await showFormDialog(
      context,
      title: transaccion == null ? 'Registrar Operación' : 'Editar Operación',
      child: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Fecha de la operación', required: true),
            InkWell(
              onTap: () async {
                final parts = fecha.text.split('/');
                final initialDate = parts.length == 3
                    ? DateTime.tryParse(
                            '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}',
                          ) ??
                          DateTime.now()
                    : DateTime.now();
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: initialDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setDialogState(() {
                    fecha.text =
                        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                  });
                }
              },
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InputDecorator(
                decoration: const InputDecoration(),
                child: Row(
                  children: [
                    Expanded(child: Text(fecha.text)),
                    const Icon(Icons.calendar_today_outlined, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final stackFields = constraints.maxWidth < 520;
                final tipoField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Tipo', required: true),
                    DropdownButtonFormField<_OperacionTipo>(
                      initialValue: operacionTipo,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: _OperacionTipo.gasto,
                          child: Text('Gasto (Egreso)'),
                        ),
                        DropdownMenuItem(
                          value: _OperacionTipo.ingreso,
                          child: Text('Ingreso'),
                        ),
                      ],
                      onChanged: clasificacion == null
                          ? (value) => setDialogState(() {
                              final tipoAnterior = operacionTipo;
                              operacionTipo = value ?? operacionTipo;
                              categoria =
                                  operacionTipo == _OperacionTipo.ingreso
                                  ? CategoriaFinanciera.ventaHuevos
                                  : CategoriaFinanciera.alimentos;
                              final conceptoAnterior =
                                  tipoAnterior == _OperacionTipo.ingreso
                                  ? 'Venta de huevos'
                                  : '';
                              if (concepto.text.trim().isEmpty ||
                                  concepto.text.trim() == conceptoAnterior) {
                                concepto.text =
                                    operacionTipo == _OperacionTipo.ingreso
                                    ? 'Venta de huevos'
                                    : '';
                              }
                            })
                          : null,
                    ),
                  ],
                );
                final galponField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Galpón relacionado'),
                    DropdownButtonFormField<String>(
                      initialValue: ubicacionSeleccionada,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(
                          value: 'none',
                          child: Text('Ninguno'),
                        ),
                        for (final value in state.galpones)
                          DropdownMenuItem(
                            value: 'galpon:$value',
                            child: Text(value),
                          ),
                      ],
                      onChanged: clasificacion == null
                          ? (value) => setDialogState(() {
                              ubicacionSeleccionada = value;
                              if (value == 'none') {
                                galpon = 'Ninguno';
                              } else if (value != null &&
                                  value.startsWith('galpon:')) {
                                galpon = value.substring('galpon:'.length);
                              }
                            })
                          : null,
                    ),
                  ],
                );
                if (stackFields) {
                  return Column(
                    children: [
                      tipoField,
                      const SizedBox(height: 14),
                      galponField,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: tipoField),
                    const SizedBox(width: 14),
                    Expanded(child: galponField),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            const FieldLabel('Categoría de la operación', required: true),
            DropdownButtonFormField<CategoriaFinanciera>(
              initialValue: categoria,
              isExpanded: true,
              items: [
                for (final c
                    in operacionTipo == _OperacionTipo.ingreso
                        ? const [CategoriaFinanciera.ventaHuevos]
                        : const [
                            CategoriaFinanciera.alimentos,
                            CategoriaFinanciera.salud,
                            CategoriaFinanciera.infraestructura,
                          ])
                  DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: clasificacion == null
                  ? (value) =>
                        setDialogState(() => categoria = value ?? categoria)
                  : null,
            ),
            if (clasificacion != null) ...[
              const SizedBox(height: 14),
              const FieldLabel('Detalle de venta por clasificación'),
              _clasificacionSaleTable(clasificacion),
            ],
            const SizedBox(height: 14),
            const FieldLabel('Concepto de la operación', required: true),
            TextField(controller: concepto, readOnly: clasificacion != null),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(
                  ctx,
                ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: Theme.of(ctx).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DETALLES DEL GASTO E INSUMOS',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cantidadField = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FieldLabel('Cantidad'),
                          TextField(
                            controller: cantidad,
                            readOnly: clasificacion != null,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => actualizarMonto(setDialogState),
                          ),
                        ],
                      );
                      final precioField = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FieldLabel('Precio unitario (\$)'),
                          TextField(
                            controller: precioUnitario,
                            readOnly: clasificacion != null,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => actualizarMonto(setDialogState),
                          ),
                        ],
                      );
                      if (constraints.maxWidth < 520) {
                        return Column(
                          children: [
                            cantidadField,
                            const SizedBox(height: 12),
                            precioField,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: cantidadField),
                          const SizedBox(width: 14),
                          Expanded(child: precioField),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final montoField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Monto total (\$)', required: true),
                    TextField(
                      controller: monto,
                      readOnly: clasificacion != null,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(prefixText: '\$ '),
                    ),
                  ],
                );
                final estadoField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Estado de la operación'),
                    DropdownButtonFormField<String>(
                      initialValue: estado,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: 'Completado',
                          child: Text('Completado'),
                        ),
                        DropdownMenuItem(
                          value: 'Pendiente',
                          child: Text('Pendiente'),
                        ),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => estado = value ?? estado),
                    ),
                  ],
                );
                if (constraints.maxWidth < 520) {
                  return Column(
                    children: [
                      montoField,
                      const SizedBox(height: 14),
                      estadoField,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: montoField),
                    const SizedBox(width: 14),
                    Expanded(child: estadoField),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      onSave: () {
        if (!context.mounted) return;
        final value = double.tryParse(monto.text.trim()) ?? 0;
        if (value <= 0 ||
            concepto.text.trim().isEmpty ||
            galpon == null ||
            !ubicacionesDisponibles.contains(ubicacionSeleccionada)) {
          showAppSnackBar(
            context,
            'Ingresa un concepto, una ubicación y un monto válidos',
            error: true,
          );
          return;
        }
        if (transaccion != null) {
          state.updateTransaccion(
            TransaccionFinanciera(
              id: transaccion.id,
              fecha: fecha.text.trim(),
              galpon: galpon!,
              concepto: concepto.text.trim(),
              categoria: categoria,
              monto: value,
              estado: estado,
              hora: transaccion.hora,
              clasificacionId: transaccion.clasificacionId,
              cantidad:
                  double.tryParse(cantidad.text.trim().replaceAll(',', '.')) ??
                  0,
              precioUnitario:
                  double.tryParse(
                    precioUnitario.text.trim().replaceAll(',', '.'),
                  ) ??
                  0,
            ),
          );
        } else if (clasificacion != null) {
          state.transferClasificacionToFinanzas(clasificacion);
        } else {
          state.addTransaccion(
            TransaccionFinanciera(
              id: state.nextTransaccionId(),
              fecha: fecha.text.trim(),
              galpon: galpon!,
              concepto: concepto.text.trim(),
              categoria: categoria,
              monto: value,
              estado: estado,
              cantidad:
                  double.tryParse(cantidad.text.trim().replaceAll(',', '.')) ??
                  0,
              precioUnitario:
                  double.tryParse(
                    precioUnitario.text.trim().replaceAll(',', '.'),
                  ) ??
                  0,
            ),
          );
        }
        saved = true;
        showAppToast(
          context,
          title: '¡Registro guardado!',
          message: 'Operación registrada correctamente.',
        );
      },
    );

    if (!saved || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final historialContext = _historialKey.currentContext;
      if (historialContext == null) return;
      Scrollable.ensureVisible(
        historialContext,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Widget _clasificacionSaleTable(Clasificacion clasificacion) {
    final tipos = Clasificacion.tipoKeys
        .where((tipo) => (clasificacion.tipos[tipo] ?? 0) > 0)
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('TIPO')),
          DataColumn(label: Text('HUEVOS')),
          DataColumn(label: Text('PANALES')),
          DataColumn(label: Text('EN RESERVA')),
          DataColumn(label: Text('PRECIO PANAL')),
          DataColumn(label: Text('SUBTOTAL')),
        ],
        rows: [
          for (final tipo in tipos)
            DataRow(
              cells: [
                DataCell(Text('Tipo $tipo')),
                DataCell(Text('${clasificacion.tipos[tipo]} uds')),
                DataCell(Text('${clasificacion.tipos[tipo]! ~/ 30}')),
                DataCell(Text('${clasificacion.tipos[tipo]! % 30} uds')),
                DataCell(
                  Text(Formatters.currency(Clasificacion.precios[tipo] ?? 0)),
                ),
                DataCell(
                  Text(
                    Formatters.currency(
                      (clasificacion.tipos[tipo]! ~/ 30) *
                          (Clasificacion.precios[tipo] ?? 0),
                    ),
                  ),
                ),
              ],
            ),
          DataRow(
            cells: [
              const DataCell(
                Text('TOTAL', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              DataCell(Text('${clasificacion.produccionHoy} uds')),
              DataCell(Text('${clasificacion.totalPanales}')),
              DataCell(Text('${clasificacion.sobrantesSiguiente} uds')),
              const DataCell(Text('')),
              DataCell(
                Text(
                  Formatters.currency(clasificacion.totalDinero),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
