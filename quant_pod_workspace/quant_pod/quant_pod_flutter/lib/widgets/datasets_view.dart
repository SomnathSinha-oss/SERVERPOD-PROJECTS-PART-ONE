import 'dart:convert';
import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

import '../controllers/quant_pod_controller.dart';
import '../services/web_file_helper.dart';
import '../theme/quant_theme.dart';

/// Dataset management and CSV inspector workspace tab.
class DatasetsView extends StatelessWidget {
  const DatasetsView({
    super.key,
    required this.controller,
    required this.onOpenUploadDialog,
  });

  final QuantPodController controller;
  final VoidCallback onOpenUploadDialog;

  @override
  Widget build(BuildContext context) {
    final datasets = controller.datasets;
    final active =
        controller.selectedDataset ??
        (datasets.isNotEmpty ? datasets.first : null);
    final preview = active == null
        ? null
        : controller.parseCsvPreview(active.rawCsvContent);
    final columns = _decodeColumns(active);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeaderBar(datasets.length),
          const SizedBox(height: 14),
          if (datasets.isEmpty)
            Container(
              decoration: QuantDecorations.panel(),
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.upload_file_rounded,
                      color: QuantColors.cyan,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No CSV datasets loaded yet.',
                      style: QuantTypography.panelTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Press Ctrl+U or click Upload CSV to inspect and backtest a local dataset.',
                      style: QuantTypography.sans(
                        fontSize: 12,
                        color: QuantColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            _buildDatasetCards(datasets, active),
            if (active != null && preview != null) ...<Widget>[
              const SizedBox(height: 14),
              _buildInspectorPanel(active, columns, preview),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderBar(int count) {
    return Container(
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
                'LOCAL CSV DATASET REPOSITORY ($count)',
                style: QuantTypography.tableHeader.copyWith(
                  color: QuantColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Upload market OHLCV or operational time-series CSV files for offline simulation.',
                style: QuantTypography.sans(
                  fontSize: 12,
                  color: QuantColors.textSecondary,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: onOpenUploadDialog,
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text('Upload / Paste CSV (Ctrl+U)'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatasetCards(List<CsvDataset> datasets, CsvDataset? active) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        final width = (constraints.maxWidth - ((cols - 1) * 12)) / cols;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: datasets
              .map((dataset) {
                final isSelected = dataset.id == active?.id;
                return SizedBox(
                  width: width,
                  child: InkWell(
                    onTap: () => controller.selectDataset(dataset),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      decoration: QuantDecorations.panel(
                        color: isSelected
                            ? QuantColors.slate
                            : QuantColors.charcoal,
                        borderColor: isSelected
                            ? QuantColors.cyan
                            : QuantColors.border,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: QuantDecorations.pill(
                                  backgroundColor: QuantColors.cyanDim,
                                  borderColor: QuantColors.cyanBorder,
                                ),
                                child: Text(
                                  dataset.symbol,
                                  style: QuantTypography.badge.copyWith(
                                    color: QuantColors.cyan,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              _TypeBadge(datasetType: dataset.datasetType),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dataset.name,
                            style: QuantTypography.panelTitle,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${dataset.rowCount} rows  •  ${dataset.dateRangeStart} -> ${dataset.dateRangeEnd}',
                            style: QuantTypography.mono(
                              fontSize: 11,
                              color: QuantColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        );
      },
    );
  }

  Widget _buildInspectorPanel(
    CsvDataset active,
    List<String> columns,
    ParsedCsvPreview preview,
  ) {
    final previewRows = preview.rows.take(15).toList(growable: false);

    return Container(
      decoration: QuantDecorations.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(14),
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'DATASET INSPECTOR: ${active.name}',
                          style: QuantTypography.tableHeader.copyWith(
                            color: QuantColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${previewRows.length} of ${active.rowCount} rows)',
                          style: QuantTypography.mono(
                            fontSize: 11,
                            color: QuantColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: columns
                          .map(
                            (col) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: QuantDecorations.pill(
                                backgroundColor: QuantColors.slate,
                                borderColor: QuantColors.border,
                              ),
                              child: Text(
                                col,
                                style: QuantTypography.mono(
                                  fontSize: 11,
                                  color: QuantColors.cyan,
                                ),
                              ),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: () {
                        controller.selectDataset(active);
                        controller.selectTab(QuantWorkspaceTab.studio);
                      },
                      icon: const Icon(
                        Icons.candlestick_chart_rounded,
                        size: 15,
                      ),
                      label: const Text('Open in Studio'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columnSpacing: 24,
                    horizontalMargin: 14,
                    columns: preview.headers
                        .map(
                          (header) => DataColumn(
                            label: Text(header.toUpperCase()),
                          ),
                        )
                        .toList(growable: false),
                    rows: previewRows
                        .map(
                          (row) => DataRow(
                            cells: List<DataCell>.generate(
                              preview.headers.length,
                              (idx) {
                                final value = idx < row.length ? row[idx] : '';
                                return DataCell(
                                  Text(
                                    value,
                                    style: QuantTypography.mono(fontSize: 12),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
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

  List<String> _decodeColumns(CsvDataset? dataset) {
    if (dataset == null) return const <String>[];
    try {
      final decoded = jsonDecode(dataset.columnsJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList(growable: false);
      }
    } catch (_) {}
    return const <String>[];
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.datasetType});

  final String datasetType;

  @override
  Widget build(BuildContext context) {
    final isMarket = datasetType == 'market_ohlcv';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: QuantDecorations.pill(
        backgroundColor: isMarket
            ? QuantColors.emeraldDim
            : QuantColors.amberDim,
        borderColor: isMarket
            ? QuantColors.emeraldBorder
            : QuantColors.amberBorder,
      ),
      child: Text(
        isMarket ? 'OHLCV' : 'OPS SERIES',
        style: QuantTypography.badge.copyWith(
          fontSize: 10,
          color: isMarket ? QuantColors.emerald : QuantColors.amber,
        ),
      ),
    );
  }
}

/// Modal dialog supporting both local `.csv` file upload and direct CSV paste.
class UploadCsvDialog extends StatefulWidget {
  const UploadCsvDialog({
    super.key,
    required this.controller,
  });

  final QuantPodController controller;

  @override
  State<UploadCsvDialog> createState() => _UploadCsvDialogState();
}

class _UploadCsvDialogState extends State<UploadCsvDialog> {
  final _nameController = TextEditingController();
  final _symbolController = TextEditingController();
  final _csvController = TextEditingController(
    text:
        'date,open,high,low,close,volume\n'
        '2025-04-01,100.00,102.40,99.10,101.80,14200\n'
        '2025-04-02,101.80,104.00,101.20,103.50,15800\n'
        '2025-04-03,103.50,104.20,100.90,101.40,13900\n'
        '2025-04-04,101.40,105.60,101.00,105.10,18100',
  );

  String _datasetType = 'market_ohlcv';
  String? _errorText;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picked = await pickLocalCsvFile();
    if (picked == null || !mounted) return;
    final baseName = picked.fileName.replaceAll(
      RegExp(r'\.csv$', caseSensitive: false),
      '',
    );
    final preview = widget.controller.parseCsvPreview(picked.content);
    setState(() {
      _csvController.text = picked.content;
      if (_nameController.text.trim().isEmpty) {
        _nameController.text = baseName;
      }
      if (_symbolController.text.trim().isEmpty) {
        _symbolController.text = baseName
            .toUpperCase()
            .replaceAll(RegExp(r'[^A-Z0-9\-]'), '')
            .substring(0, math.min(14, baseName.length));
      }
      _datasetType = preview.inferredType;
      _errorText = preview.error;
    });
  }

  Future<void> _submit() async {
    final preview = widget.controller.parseCsvPreview(_csvController.text);
    if (!preview.isValid) {
      setState(() => _errorText = preview.error ?? 'Invalid CSV content.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      final symbol = _symbolController.text.trim().isEmpty
          ? 'CUSTOM'
          : _symbolController.text.trim().toUpperCase();
      final name = _nameController.text.trim().isEmpty
          ? '$symbol Dataset'
          : _nameController.text.trim();

      await widget.controller.uploadCsvDataset(
        name: name,
        symbol: symbol,
        datasetType: _datasetType,
        rawCsvContent: _csvController.text,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.controller.parseCsvPreview(_csvController.text);

    return Dialog(
      backgroundColor: QuantColors.charcoal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.upload_file_rounded,
                    color: QuantColors.cyan,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Import Local CSV Dataset',
                    style: QuantTypography.panelTitle.copyWith(fontSize: 16),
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
              Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Dataset Name',
                        hintText: 'e.g. NIFTY50 2025 Daily',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _symbolController,
                      decoration: const InputDecoration(
                        labelText: 'Symbol',
                        hintText: 'NIFTY50',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _datasetType,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Type'),
                      dropdownColor: QuantColors.slate,
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem(
                          value: 'market_ohlcv',
                          child: Text(
                            'Market OHLCV',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'operational_series',
                          child: Text(
                            'Operational Series',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _datasetType = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.folder_open_rounded, size: 16),
                    label: const Text('Select Local .csv File'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      preview.isValid
                          ? 'Detected ${preview.rowCount} rows  •  ${preview.headers.join(', ')}'
                          : (preview.error ?? 'Paste or choose a CSV file'),
                      style: QuantTypography.mono(
                        fontSize: 11,
                        color: preview.isValid
                            ? QuantColors.emerald
                            : QuantColors.amber,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: TextField(
                  controller: _csvController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: QuantTypography.mono(fontSize: 12),
                  onChanged: (_) => setState(() => _errorText = null),
                  decoration: const InputDecoration(
                    hintText: 'Paste CSV rows with header line...',
                    alignLabelWithHint: true,
                  ),
                ),
              ),
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: QuantTypography.mono(
                    fontSize: 11,
                    color: QuantColors.crimson,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: _submitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: QuantColors.emerald,
                      foregroundColor: QuantColors.obsidian,
                    ),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: Text(_submitting ? 'Saving...' : 'Save Dataset'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
