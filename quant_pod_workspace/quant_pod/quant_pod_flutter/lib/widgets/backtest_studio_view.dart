import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

import '../controllers/quant_pod_controller.dart';
import '../theme/quant_theme.dart';
import 'equity_chart_view.dart';

enum _TradeSortColumn {
  entryDate,
  exitDate,
  entryPrice,
  exitPrice,
  pnlAmount,
  pnlPct,
}

/// Main Backtest Studio workspace: KPI strip, equity/drawdown charts,
/// live parameter tuning strip, and sortable simulated trade ledger.
class BacktestStudioView extends StatefulWidget {
  const BacktestStudioView({
    super.key,
    required this.controller,
  });

  final QuantPodController controller;

  @override
  State<BacktestStudioView> createState() => _BacktestStudioViewState();
}

class _BacktestStudioViewState extends State<BacktestStudioView> {
  String? _boundStrategyKey;
  int _fastPeriod = 5;
  int _slowPeriod = 20;
  double _stopLossPct = 3.0;
  double _takeProfitPct = 8.0;
  double _feeBps = 10.0;
  double _initialCapital = 100000.0;

  late final TextEditingController _capitalController;
  late final TextEditingController _feeController;

  _TradeSortColumn _sortColumn = _TradeSortColumn.entryDate;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _capitalController = TextEditingController();
    _feeController = TextEditingController();
    _syncFromActiveStrategy();
  }

  @override
  void didUpdateWidget(covariant BacktestStudioView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFromActiveStrategy();
  }

  @override
  void dispose() {
    _capitalController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  void _syncFromActiveStrategy() {
    final strategy = widget.controller.selectedStrategy;
    if (strategy == null) return;
    final key = '${strategy.id?.uuid}:${strategy.updatedAt.toIso8601String()}';
    if (_boundStrategyKey == key) return;
    _boundStrategyKey = key;

    final params = CsvBacktestEngine.decodeParams(strategy.paramsJson);
    _fastPeriod = ((params['fastPeriod'] as num?)?.toInt() ?? 5).clamp(2, 60);
    _slowPeriod = ((params['slowPeriod'] as num?)?.toInt() ?? 20).clamp(
      _fastPeriod + 1,
      200,
    );
    _stopLossPct = ((params['stopLossPct'] as num?)?.toDouble() ?? 3.0).clamp(
      0.5,
      50.0,
    );
    _takeProfitPct = ((params['takeProfitPct'] as num?)?.toDouble() ?? 8.0)
        .clamp(0.5, 100.0);
    _feeBps = ((params['feeBps'] as num?)?.toDouble() ?? 10.0).clamp(
      0.0,
      100.0,
    );
    _initialCapital = strategy.initialCapital;

    _capitalController.text = _initialCapital.toStringAsFixed(0);
    _feeController.text = _feeBps.toStringAsFixed(0);
  }

  Future<void> _reRunWithTunedParams() async {
    final parsedCap = double.tryParse(
      _capitalController.text.replaceAll(',', '').trim(),
    );
    final parsedFee = double.tryParse(_feeController.text.trim());
    final effectiveCap = (parsedCap != null && parsedCap >= 100)
        ? parsedCap
        : _initialCapital;
    final effectiveFee =
        (parsedFee != null && parsedFee >= 0 && parsedFee <= 500)
        ? parsedFee
        : _feeBps;

    final current = widget.controller.selectedStrategy;
    final existingParams = current != null
        ? CsvBacktestEngine.decodeParams(current.paramsJson)
        : <String, dynamic>{};

    final merged = <String, dynamic>{
      ...existingParams,
      'fastPeriod': _fastPeriod,
      'slowPeriod': _slowPeriod,
      'stopLossPct': double.parse(_stopLossPct.toStringAsFixed(1)),
      'takeProfitPct': double.parse(_takeProfitPct.toStringAsFixed(1)),
      'feeBps': effectiveFee,
    };

    await widget.controller.runBacktest(
      overrideParams: merged,
      overrideInitialCapital: effectiveCap,
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncFromActiveStrategy();
    final run = widget.controller.activeRun;
    final dataset = widget.controller.selectedDataset;
    final strategy = widget.controller.selectedStrategy;
    final curve = widget.controller.activeEquityCurve;
    final trades = _sortedTrades(widget.controller.activeTrades);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KpiTelemetryStrip(run: run),
          const SizedBox(height: 14),
          EquityChartView(
            points: curve,
            runCode: run?.runCode ?? 'NO-RUN',
            symbol: dataset?.symbol ?? 'NO-DATA',
            height: 350,
          ),
          const SizedBox(height: 14),
          _buildParameterTuningStrip(strategy),
          const SizedBox(height: 14),
          _buildTradeLedgerPanel(trades),
        ],
      ),
    );
  }

  Widget _buildParameterTuningStrip(StrategyRule? strategy) {
    final ruleLabel = strategy == null
        ? 'No Strategy Selected'
        : StrategyRuleType.fromId(strategy.ruleType).label;

    return Container(
      decoration: QuantDecorations.panel(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'LIVE PARAMETER TUNING',
                style: QuantTypography.tableHeader.copyWith(
                  color: QuantColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: QuantDecorations.pill(
                  backgroundColor: QuantColors.cyanDim,
                  borderColor: QuantColors.cyanBorder,
                ),
                child: Text(
                  ruleLabel.toUpperCase(),
                  style: QuantTypography.badge.copyWith(
                    color: QuantColors.cyan,
                    fontSize: 10,
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: widget.controller.isRunningBacktest
                    ? null
                    : _reRunWithTunedParams,
                style: FilledButton.styleFrom(
                  backgroundColor: QuantColors.emerald,
                  foregroundColor: QuantColors.obsidian,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  textStyle: QuantTypography.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: QuantColors.obsidian,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                icon: const Icon(Icons.bolt_rounded, size: 16),
                label: Text(
                  widget.controller.isRunningBacktest ? 'RUNNING...' : 'Re-Run',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1280
                  ? 6
                  : constraints.maxWidth >= 680
                  ? 3
                  : 2;
              final itemWidth =
                  (constraints.maxWidth - ((cols - 1) * 12)) / cols;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: itemWidth,
                    child: _SliderTuneCard(
                      label: 'Fast Period',
                      valueText: '$_fastPeriod bars',
                      value: _fastPeriod.toDouble(),
                      min: 2,
                      max: 50,
                      divisions: 48,
                      accent: QuantColors.cyan,
                      onChanged: (v) {
                        setState(() {
                          _fastPeriod = v.round();
                          if (_slowPeriod <= _fastPeriod) {
                            _slowPeriod = _fastPeriod + 1;
                          }
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _SliderTuneCard(
                      label: 'Slow Period',
                      valueText: '$_slowPeriod bars',
                      value: _slowPeriod.toDouble(),
                      min: (_fastPeriod + 1).toDouble(),
                      max: 120,
                      divisions: math.max(1, 120 - (_fastPeriod + 1)),
                      accent: QuantColors.cyan,
                      onChanged: (v) {
                        setState(() => _slowPeriod = v.round());
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _SliderTuneCard(
                      label: 'Stop Loss %',
                      valueText: '${_stopLossPct.toStringAsFixed(1)}%',
                      value: _stopLossPct,
                      min: 0.5,
                      max: 25.0,
                      divisions: 49,
                      accent: QuantColors.crimson,
                      onChanged: (v) {
                        setState(() => _stopLossPct = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _SliderTuneCard(
                      label: 'Take Profit %',
                      valueText: '${_takeProfitPct.toStringAsFixed(1)}%',
                      value: _takeProfitPct,
                      min: 1.0,
                      max: 40.0,
                      divisions: 78,
                      accent: QuantColors.emerald,
                      onChanged: (v) {
                        setState(() => _takeProfitPct = v);
                      },
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _NumericInputCard(
                      label: 'Fee (bps)',
                      controller: _feeController,
                      suffix: 'bps',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _NumericInputCard(
                      label: 'Initial Capital',
                      controller: _capitalController,
                      prefix: '\$',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTradeLedgerPanel(List<SimulatedTrade> trades) {
    return Container(
      decoration: QuantDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: <Widget>[
                Text(
                  'SIMULATED TRADE LEDGER',
                  style: QuantTypography.tableHeader.copyWith(
                    color: QuantColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: QuantDecorations.pill(
                    backgroundColor: QuantColors.slate,
                    borderColor: QuantColors.border,
                  ),
                  child: Text(
                    '${trades.length} TRADES',
                    style: QuantTypography.mono(
                      fontSize: 10,
                      color: QuantColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Click headers to sort',
                  style: QuantTypography.labelMuted,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (trades.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Text(
                  'No simulated trades triggered under the current parameter configuration.',
                  style: QuantTypography.mono(
                    fontSize: 12,
                    color: QuantColors.textMuted,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      columnSpacing: 20,
                      horizontalMargin: 14,
                      sortAscending: _sortAscending,
                      sortColumnIndex: _sortColumnIndex(_sortColumn),
                      columns: <DataColumn>[
                        DataColumn(
                          label: const Text('ENTRY DATE'),
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.entryDate, asc),
                        ),
                        DataColumn(
                          label: const Text('EXIT DATE'),
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.exitDate, asc),
                        ),
                        const DataColumn(label: Text('SIDE')),
                        DataColumn(
                          label: const Text('ENTRY'),
                          numeric: true,
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.entryPrice, asc),
                        ),
                        DataColumn(
                          label: const Text('EXIT'),
                          numeric: true,
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.exitPrice, asc),
                        ),
                        const DataColumn(label: Text('QTY'), numeric: true),
                        DataColumn(
                          label: const Text('PNL'),
                          numeric: true,
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.pnlAmount, asc),
                        ),
                        DataColumn(
                          label: const Text('PNL %'),
                          numeric: true,
                          onSort: (_, asc) =>
                              _onSort(_TradeSortColumn.pnlPct, asc),
                        ),
                        const DataColumn(label: Text('EXIT REASON')),
                      ],
                      rows: trades
                          .map((trade) => _buildTradeRow(trade))
                          .toList(growable: false),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  DataRow _buildTradeRow(SimulatedTrade trade) {
    final pnlColor = QuantTypography.pnlColor(trade.pnlAmount);
    final sign = trade.pnlAmount > 0 ? '+' : '';
    final pctSign = trade.pnlPct > 0 ? '+' : '';

    return DataRow(
      cells: <DataCell>[
        DataCell(Text(trade.entryDate, style: QuantTypography.timestamp)),
        DataCell(Text(trade.exitDate, style: QuantTypography.timestamp)),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: QuantDecorations.pill(
              backgroundColor: trade.side == 'long'
                  ? QuantColors.cyanDim
                  : QuantColors.amberDim,
              borderColor: trade.side == 'long'
                  ? QuantColors.cyanBorder
                  : QuantColors.amberBorder,
            ),
            child: Text(
              trade.side.toUpperCase(),
              style: QuantTypography.badge.copyWith(
                fontSize: 10,
                color: trade.side == 'long'
                    ? QuantColors.cyan
                    : QuantColors.amber,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            trade.entryPrice.toStringAsFixed(2),
            style: QuantTypography.price,
          ),
        ),
        DataCell(
          Text(
            trade.exitPrice.toStringAsFixed(2),
            style: QuantTypography.price,
          ),
        ),
        DataCell(
          Text(
            trade.quantity.toStringAsFixed(2),
            style: QuantTypography.price.copyWith(
              color: QuantColors.textSecondary,
            ),
          ),
        ),
        DataCell(
          Text(
            '$sign\$${trade.pnlAmount.toStringAsFixed(2)}',
            style: QuantTypography.price.copyWith(
              color: pnlColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DataCell(
          Text(
            '$pctSign${trade.pnlPct.toStringAsFixed(2)}%',
            style: QuantTypography.price.copyWith(
              color: pnlColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DataCell(_ExitReasonBadge(reason: trade.exitReason)),
      ],
    );
  }

  void _onSort(_TradeSortColumn column, bool ascending) {
    setState(() {
      _sortColumn = column;
      _sortAscending = ascending;
    });
  }

  int _sortColumnIndex(_TradeSortColumn col) {
    return switch (col) {
      _TradeSortColumn.entryDate => 0,
      _TradeSortColumn.exitDate => 1,
      _TradeSortColumn.entryPrice => 3,
      _TradeSortColumn.exitPrice => 4,
      _TradeSortColumn.pnlAmount => 6,
      _TradeSortColumn.pnlPct => 7,
    };
  }

  List<SimulatedTrade> _sortedTrades(List<SimulatedTrade> source) {
    final copy = List<SimulatedTrade>.from(source);
    copy.sort((a, b) {
      final cmp = switch (_sortColumn) {
        _TradeSortColumn.entryDate => a.entryDate.compareTo(b.entryDate),
        _TradeSortColumn.exitDate => a.exitDate.compareTo(b.exitDate),
        _TradeSortColumn.entryPrice => a.entryPrice.compareTo(b.entryPrice),
        _TradeSortColumn.exitPrice => a.exitPrice.compareTo(b.exitPrice),
        _TradeSortColumn.pnlAmount => a.pnlAmount.compareTo(b.pnlAmount),
        _TradeSortColumn.pnlPct => a.pnlPct.compareTo(b.pnlPct),
      };
      return _sortAscending ? cmp : -cmp;
    });
    return copy;
  }
}

class _KpiTelemetryStrip extends StatelessWidget {
  const _KpiTelemetryStrip({required this.run});

  final BacktestRun? run;

  @override
  Widget build(BuildContext context) {
    final finalEq = run?.finalEquity ?? 0.0;
    final retPct = run?.totalReturnPct ?? 0.0;
    final maxDdPct = run?.maxDrawdownPct ?? 0.0;
    final sharpe = run?.sharpeRatio ?? 0.0;
    final winRate = run?.winRatePct ?? 0.0;
    final totalTrades = run?.totalTrades ?? 0;

    final cards = <Widget>[
      _KpiCard(
        label: 'FINAL EQUITY',
        value: run == null ? '--' : _fmtMoney(finalEq),
        valueColor: run == null
            ? QuantColors.textMuted
            : QuantTypography.pnlColor(finalEq - (run?.initialCapital ?? 0)),
      ),
      _KpiCard(
        label: 'TOTAL RETURN',
        value: run == null
            ? '--'
            : '${retPct >= 0 ? '+' : ''}${retPct.toStringAsFixed(2)}%',
        valueColor: run == null
            ? QuantColors.textMuted
            : QuantTypography.pnlColor(retPct),
      ),
      _KpiCard(
        label: 'MAX DRAWDOWN',
        value: run == null ? '--' : '-${maxDdPct.toStringAsFixed(2)}%',
        valueColor: run == null ? QuantColors.textMuted : QuantColors.crimson,
      ),
      _KpiCard(
        label: 'SHARPE RATIO',
        value: run == null ? '--' : sharpe.toStringAsFixed(2),
        valueColor: run == null
            ? QuantColors.textMuted
            : (sharpe >= 1.0
                  ? QuantColors.emerald
                  : sharpe >= 0
                  ? QuantColors.amber
                  : QuantColors.crimson),
      ),
      _KpiCard(
        label: 'WIN RATE',
        value: run == null ? '--' : '${winRate.toStringAsFixed(1)}%',
        valueColor: run == null
            ? QuantColors.textMuted
            : (winRate >= 50.0 ? QuantColors.emerald : QuantColors.amber),
      ),
      _KpiCard(
        label: 'TOTAL TRADES',
        value: run == null ? '--' : '$totalTrades',
        valueColor: run == null ? QuantColors.textMuted : QuantColors.cyan,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 960
            ? 6
            : width >= 560
            ? 3
            : 2;
        final cardWidth = (width - ((columns - 1) * 10)) / columns;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(growable: false),
        );
      },
    );
  }

  static String _fmtMoney(double value) {
    final fixed = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (var i = 0; i < fixed.length; i++) {
      final revIdx = fixed.length - i;
      buffer.write(fixed[i]);
      if (revIdx > 1 && revIdx % 3 == 1) buffer.write(',');
    }
    return '\$${buffer.toString()}';
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: QuantDecorations.panel(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: QuantTypography.tableHeader.copyWith(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: QuantTypography.kpiValue.copyWith(
              fontSize: 19,
              color: valueColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SliderTuneCard extends StatelessWidget {
  const _SliderTuneCard({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color accent;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      decoration: QuantDecorations.panel(
        color: QuantColors.slate,
        radius: 6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: QuantTypography.labelMuted,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                valueText,
                style: QuantTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: accent,
              inactiveTrackColor: QuantColors.border,
              thumbColor: accent,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _NumericInputCard extends StatelessWidget {
  const _NumericInputCard({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: QuantDecorations.panel(
        color: QuantColors.slate,
        radius: 6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label, style: QuantTypography.labelMuted),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: QuantTypography.mono(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              fillColor: QuantColors.obsidian,
              prefixText: prefix,
              suffixText: suffix,
              prefixStyle: QuantTypography.mono(
                fontSize: 12,
                color: QuantColors.textMuted,
              ),
              suffixStyle: QuantTypography.mono(
                fontSize: 11,
                color: QuantColors.textMuted,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExitReasonBadge extends StatelessWidget {
  const _ExitReasonBadge({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color fg, String text) = switch (reason) {
      'take_profit' => (
        QuantColors.emeraldDim,
        QuantColors.emeraldBorder,
        QuantColors.emerald,
        'TAKE PROFIT',
      ),
      'stop_loss' => (
        QuantColors.crimsonDim,
        QuantColors.crimsonBorder,
        QuantColors.crimson,
        'STOP LOSS',
      ),
      'end_of_data' => (
        QuantColors.amberDim,
        QuantColors.amberBorder,
        QuantColors.amber,
        'END OF DATA',
      ),
      _ => (
        QuantColors.cyanDim,
        QuantColors.cyanBorder,
        QuantColors.cyan,
        'SIGNAL',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: QuantDecorations.pill(
        backgroundColor: bg,
        borderColor: border,
      ),
      child: Text(
        text,
        style: QuantTypography.badge.copyWith(fontSize: 10, color: fg),
      ),
    );
  }
}
