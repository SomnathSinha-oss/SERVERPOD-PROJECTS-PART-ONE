import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

import '../controllers/quant_pod_controller.dart';
import '../theme/quant_theme.dart';

/// Strategy preset builder and catalog tab.
class StrategiesView extends StatelessWidget {
  const StrategiesView({
    super.key,
    required this.controller,
    required this.onOpenNewStrategyDialog,
    required this.onEditStrategyDialog,
  });

  final QuantPodController controller;
  final VoidCallback onOpenNewStrategyDialog;
  final ValueChanged<StrategyRule> onEditStrategyDialog;

  @override
  Widget build(BuildContext context) {
    final strategies = controller.strategies;
    final activeId = controller.selectedStrategy?.id;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            decoration: QuantDecorations.panel(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'STRATEGY RULE BUILDER (${strategies.length})',
                      style: QuantTypography.tableHeader.copyWith(
                        color: QuantColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Configure deterministic Dart simulation rules for market OHLCV and operational series.',
                      style: QuantTypography.sans(
                        fontSize: 12,
                        color: QuantColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: onOpenNewStrategyDialog,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('+ New Strategy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900 ? 2 : 1;
              final cardWidth =
                  (constraints.maxWidth - ((cols - 1) * 12)) / cols;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: strategies
                    .map((strategy) {
                      final isSelected = strategy.id == activeId;
                      final ruleType = StrategyRuleType.fromId(
                        strategy.ruleType,
                      );
                      final params = CsvBacktestEngine.decodeParams(
                        strategy.paramsJson,
                      );

                      return SizedBox(
                        width: cardWidth,
                        child: Container(
                          decoration: QuantDecorations.panel(
                            color: isSelected
                                ? QuantColors.slate
                                : QuantColors.charcoal,
                            borderColor: isSelected
                                ? QuantColors.cyan
                                : QuantColors.border,
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: QuantDecorations.pill(
                                      backgroundColor: QuantColors.cyanDim,
                                      borderColor: QuantColors.cyanBorder,
                                    ),
                                    child: Text(
                                      ruleType.label.toUpperCase(),
                                      style: QuantTypography.badge.copyWith(
                                        fontSize: 10,
                                        color: QuantColors.cyan,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (isSelected)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: QuantDecorations.pill(
                                        backgroundColor: QuantColors.emeraldDim,
                                        borderColor: QuantColors.emeraldBorder,
                                      ),
                                      child: Text(
                                        'ACTIVE',
                                        style: QuantTypography.badge.copyWith(
                                          fontSize: 10,
                                          color: QuantColors.emerald,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                strategy.name,
                                style: QuantTypography.panelTitle.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              if (strategy.description != null) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  strategy.description!,
                                  style: QuantTypography.sans(
                                    fontSize: 12,
                                    color: QuantColors.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: <Widget>[
                                  _ParamPill(
                                    label: 'FAST',
                                    value: '${params['fastPeriod'] ?? 5}',
                                  ),
                                  _ParamPill(
                                    label: 'SLOW',
                                    value: '${params['slowPeriod'] ?? 20}',
                                  ),
                                  _ParamPill(
                                    label: 'SL',
                                    value: '${params['stopLossPct'] ?? 3.0}%',
                                  ),
                                  _ParamPill(
                                    label: 'TP',
                                    value: '${params['takeProfitPct'] ?? 8.0}%',
                                  ),
                                  _ParamPill(
                                    label: 'FEE',
                                    value: '${params['feeBps'] ?? 10} bps',
                                  ),
                                  _ParamPill(
                                    label: 'CAP',
                                    value:
                                        '\$${strategy.initialCapital.toStringAsFixed(0)}',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        onEditStrategyDialog(strategy),
                                    icon: const Icon(
                                      Icons.tune_rounded,
                                      size: 14,
                                    ),
                                    label: const Text('Edit'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    onPressed: () {
                                      controller.selectStrategy(strategy);
                                      controller.selectTab(
                                        QuantWorkspaceTab.studio,
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: QuantColors.emerald,
                                      foregroundColor: QuantColors.obsidian,
                                    ),
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Use in Studio'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              );
            },
          ),
        ],
      ),
    );
  }
}

enum _CompareSortKey {
  executedAt,
  totalReturnPct,
  sharpeRatio,
  maxDrawdownPct,
}

/// Run History & Side-by-Side Comparison tab.
class RunCompareView extends StatefulWidget {
  const RunCompareView({
    super.key,
    required this.controller,
  });

  final QuantPodController controller;

  @override
  State<RunCompareView> createState() => _RunCompareViewState();
}

class _RunCompareViewState extends State<RunCompareView> {
  _CompareSortKey _sortKey = _CompareSortKey.executedAt;
  bool _ascending = false;

  void _setSort(_CompareSortKey key) {
    setState(() {
      if (_sortKey == key) {
        _ascending = !_ascending;
      } else {
        _sortKey = key;
        _ascending = key == _CompareSortKey.maxDrawdownPct;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final runs = _sortedRuns(widget.controller.runs);
    final datasetsById = <String, CsvDataset>{
      for (final d in widget.controller.datasets)
        if (d.id != null) d.id!.uuid: d,
    };
    final strategiesById = <String, StrategyRule>{
      for (final s in widget.controller.strategies)
        if (s.id != null) s.id!.uuid: s,
    };
    final activeRunId = widget.controller.activeRun?.id;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            decoration: QuantDecorations.panel(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'RUN HISTORY & STRATEGY COMPARISON (${runs.length})',
                      style: QuantTypography.tableHeader.copyWith(
                        color: QuantColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Compare saved backtest executions side by side and load any run into the studio.',
                      style: QuantTypography.sans(
                        fontSize: 12,
                        color: QuantColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    _SortChip(
                      label: 'Sort: Return %',
                      selected: _sortKey == _CompareSortKey.totalReturnPct,
                      onTap: () => _setSort(_CompareSortKey.totalReturnPct),
                    ),
                    _SortChip(
                      label: 'Sort: Sharpe',
                      selected: _sortKey == _CompareSortKey.sharpeRatio,
                      onTap: () => _setSort(_CompareSortKey.sharpeRatio),
                    ),
                    _SortChip(
                      label: 'Sort: Max DD',
                      selected: _sortKey == _CompareSortKey.maxDrawdownPct,
                      onTap: () => _setSort(_CompareSortKey.maxDrawdownPct),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: QuantDecorations.panel(),
            child: runs.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Text(
                        'No backtest runs recorded yet. Press R or click Run Backtest.',
                        style: QuantTypography.mono(
                          fontSize: 12,
                          color: QuantColors.textMuted,
                        ),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: constraints.maxWidth,
                          ),
                          child: DataTable(
                            columnSpacing: 18,
                            horizontalMargin: 14,
                            columns: const <DataColumn>[
                              DataColumn(label: Text('RUN')),
                              DataColumn(label: Text('DATASET')),
                              DataColumn(label: Text('STRATEGY')),
                              DataColumn(
                                label: Text('FINAL EQUITY'),
                                numeric: true,
                              ),
                              DataColumn(
                                label: Text('RETURN %'),
                                numeric: true,
                              ),
                              DataColumn(
                                label: Text('MAX DD %'),
                                numeric: true,
                              ),
                              DataColumn(
                                label: Text('SHARPE'),
                                numeric: true,
                              ),
                              DataColumn(
                                label: Text('WIN RATE'),
                                numeric: true,
                              ),
                              DataColumn(
                                label: Text('TRADES'),
                                numeric: true,
                              ),
                              DataColumn(label: Text('ACTION')),
                            ],
                            rows: runs
                                .map((run) {
                                  final ds = datasetsById[run.datasetId.uuid];
                                  final strat =
                                      strategiesById[run.strategyId.uuid];
                                  final isCurrent = run.id == activeRunId;
                                  final retColor = QuantTypography.pnlColor(
                                    run.totalReturnPct,
                                  );
                                  final sign = run.totalReturnPct >= 0
                                      ? '+'
                                      : '';

                                  return DataRow(
                                    selected: isCurrent,
                                    cells: <DataCell>[
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: QuantDecorations.pill(
                                            backgroundColor: isCurrent
                                                ? QuantColors.cyanDim
                                                : QuantColors.slate,
                                            borderColor: isCurrent
                                                ? QuantColors.cyanBorder
                                                : QuantColors.border,
                                          ),
                                          child: Text(
                                            run.runCode,
                                            style: QuantTypography.badge
                                                .copyWith(
                                                  color: isCurrent
                                                      ? QuantColors.cyan
                                                      : QuantColors.textPrimary,
                                                ),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          ds?.symbol ?? 'Dataset',
                                          style: QuantTypography.mono(
                                            fontSize: 12,
                                            color: QuantColors.cyan,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          strat?.name ?? 'Strategy',
                                          style: QuantTypography.sans(
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '\$${run.finalEquity.toStringAsFixed(0)}',
                                          style: QuantTypography.price,
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '$sign${run.totalReturnPct.toStringAsFixed(2)}%',
                                          style: QuantTypography.price.copyWith(
                                            color: retColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '-${run.maxDrawdownPct.toStringAsFixed(2)}%',
                                          style: QuantTypography.price.copyWith(
                                            color: QuantColors.crimson,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          run.sharpeRatio.toStringAsFixed(2),
                                          style: QuantTypography.price.copyWith(
                                            color: run.sharpeRatio >= 1
                                                ? QuantColors.emerald
                                                : QuantColors.amber,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '${run.winRatePct.toStringAsFixed(1)}%',
                                          style: QuantTypography.price,
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          '${run.totalTrades}',
                                          style: QuantTypography.price,
                                        ),
                                      ),
                                      DataCell(
                                        OutlinedButton(
                                          onPressed: () => widget.controller
                                              .loadBacktestRun(run),
                                          child: Text(
                                            isCurrent ? 'Loaded' : 'Load',
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                })
                                .toList(growable: false),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<BacktestRun> _sortedRuns(List<BacktestRun> source) {
    final copy = List<BacktestRun>.from(source);
    copy.sort((a, b) {
      final cmp = switch (_sortKey) {
        _CompareSortKey.executedAt => a.executedAt.compareTo(b.executedAt),
        _CompareSortKey.totalReturnPct => a.totalReturnPct.compareTo(
          b.totalReturnPct,
        ),
        _CompareSortKey.sharpeRatio => a.sharpeRatio.compareTo(b.sharpeRatio),
        _CompareSortKey.maxDrawdownPct => a.maxDrawdownPct.compareTo(
          b.maxDrawdownPct,
        ),
      };
      return _ascending ? cmp : -cmp;
    });
    return copy;
  }
}

class _ParamPill extends StatelessWidget {
  const _ParamPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: QuantDecorations.pill(
        backgroundColor: QuantColors.obsidian,
        borderColor: QuantColors.border,
      ),
      child: Text(
        '$label: $value',
        style: QuantTypography.mono(
          fontSize: 11,
          color: QuantColors.textSecondary,
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: QuantDecorations.pill(
          backgroundColor: selected ? QuantColors.cyanDim : QuantColors.slate,
          borderColor: selected ? QuantColors.cyan : QuantColors.border,
        ),
        child: Text(
          label,
          style: QuantTypography.mono(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? QuantColors.cyan : QuantColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Modal dialog for creating or editing a [StrategyRule] preset with validation.
class StrategyEditorDialog extends StatefulWidget {
  const StrategyEditorDialog({
    super.key,
    required this.controller,
    this.existing,
  });

  final QuantPodController controller;
  final StrategyRule? existing;

  @override
  State<StrategyEditorDialog> createState() => _StrategyEditorDialogState();
}

class _StrategyEditorDialogState extends State<StrategyEditorDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _fastController;
  late final TextEditingController _slowController;
  late final TextEditingController _stopLossController;
  late final TextEditingController _takeProfitController;
  late final TextEditingController _feeController;
  late final TextEditingController _capitalController;
  late final TextEditingController _positionPctController;

  late String _ruleType;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final params = existing != null
        ? CsvBacktestEngine.decodeParams(existing.paramsJson)
        : <String, dynamic>{};

    _ruleType = existing?.ruleType ?? StrategyRuleType.smaCrossover.id;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
    _fastController = TextEditingController(
      text: '${params['fastPeriod'] ?? 5}',
    );
    _slowController = TextEditingController(
      text: '${params['slowPeriod'] ?? 20}',
    );
    _stopLossController = TextEditingController(
      text: '${params['stopLossPct'] ?? 3.0}',
    );
    _takeProfitController = TextEditingController(
      text: '${params['takeProfitPct'] ?? 8.0}',
    );
    _feeController = TextEditingController(
      text: '${params['feeBps'] ?? 10}',
    );
    _capitalController = TextEditingController(
      text: (existing?.initialCapital ?? 100000.0).toStringAsFixed(0),
    );
    _positionPctController = TextEditingController(
      text: (existing?.positionSizePct ?? 100.0).toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _fastController.dispose();
    _slowController.dispose();
    _stopLossController.dispose();
    _takeProfitController.dispose();
    _feeController.dispose();
    _capitalController.dispose();
    _positionPctController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final fast = int.parse(_fastController.text.trim());
    final slow = int.parse(_slowController.text.trim());
    final stopLoss = double.parse(_stopLossController.text.trim());
    final takeProfit = double.parse(_takeProfitController.text.trim());
    final fee = double.parse(_feeController.text.trim());
    final capital = double.parse(_capitalController.text.trim());
    final positionPct = double.parse(_positionPctController.text.trim());

    final params = <String, dynamic>{
      'fastPeriod': fast,
      'slowPeriod': slow,
      'stopLossPct': stopLoss,
      'takeProfitPct': takeProfit,
      'feeBps': fee,
      if (_ruleType ==
          StrategyRuleType.rsiMeanReversion.id) ...<String, dynamic>{
        'oversold': 32,
        'overbought': 68,
      },
    };

    await widget.controller.saveStrategyRule(
      existingId: widget.existing?.id,
      name: _nameController.text.trim(),
      ruleType: _ruleType,
      params: params,
      initialCapital: capital,
      positionSizePct: math.min(100.0, math.max(5.0, positionPct)),
      description: _descController.text.trim(),
    );

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Dialog(
      backgroundColor: QuantColors.charcoal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.tune_rounded,
                        color: QuantColors.cyan,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEdit ? 'Edit Strategy Rule' : 'New Strategy Rule',
                        style: QuantTypography.panelTitle.copyWith(
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close (Esc)',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Strategy Name',
                      hintText: 'e.g. Momentum Crossover 8/21',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Strategy name is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _ruleType,
                    isExpanded: true,
                    dropdownColor: QuantColors.slate,
                    decoration: const InputDecoration(labelText: 'Rule Engine'),
                    items: StrategyRuleType.values
                        .map(
                          (type) => DropdownMenuItem<String>(
                            value: type.id,
                            child: Text(
                              type.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value != null) setState(() => _ruleType = value);
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _fastController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Fast Period',
                          ),
                          validator: (v) {
                            final n = int.tryParse(v?.trim() ?? '');
                            if (n == null || n < 2 || n > 100) {
                              return '2..100';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _slowController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Slow Period',
                          ),
                          validator: (v) {
                            final slow = int.tryParse(v?.trim() ?? '');
                            final fast =
                                int.tryParse(_fastController.text.trim()) ?? 0;
                            if (slow == null || slow <= fast || slow > 250) {
                              return 'Must be > Fast (<=250)';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _stopLossController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Stop Loss %',
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val <= 0 || val > 90) {
                              return '0.1..90';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _takeProfitController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Take Profit %',
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val <= 0 || val > 500) {
                              return '0.1..500';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _feeController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Fee (bps)',
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val < 0 || val > 500) {
                              return '0..500';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _capitalController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Initial Capital (\$)',
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val < 100) {
                              return '>= 100';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _positionPctController,
                          keyboardType: TextInputType.number,
                          style: QuantTypography.mono(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Position Size %',
                          ),
                          validator: (v) {
                            final val = double.tryParse(v?.trim() ?? '');
                            if (val == null || val < 5 || val > 100) {
                              return '5..100';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Hypothesis (Optional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: QuantColors.emerald,
                          foregroundColor: QuantColors.obsidian,
                        ),
                        icon: const Icon(Icons.save_rounded, size: 16),
                        label: Text(_saving ? 'Saving...' : 'Save Strategy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
