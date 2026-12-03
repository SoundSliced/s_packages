import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class SSpreadsheetExampleScreen extends StatefulWidget {
  const SSpreadsheetExampleScreen({super.key});

  @override
  State<SSpreadsheetExampleScreen> createState() =>
      _SSpreadsheetExampleScreenState();
}

class _SSpreadsheetExampleScreenState extends State<SSpreadsheetExampleScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final IndexedScrollController _advancedVerticalIndexedController;

  /// Drives both the toolbar-style control and the sheet in the Advanced tab.
  final SSpreadsheetZoomController _zoomController =
      SSpreadsheetZoomController();

  /// Drives row/column selection & dimming in the Advanced tab.
  final SSpreadsheetSelectionController _selectionController =
      SSpreadsheetSelectionController();

  bool _showHeader = true;
  bool _rowRepaintBoundary = true;
  bool _addAutomaticKeepAlives = false;
  bool _animateRowExtent = true;
  bool _enableKeystrokes = true;

  double _horizontalOffset = 0;
  double _horizontalMaxExtent = 0;
  String _selectedInfo = 'Tap a cell or header';
  String _lastKeystroke = 'None';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _advancedVerticalIndexedController = IndexedScrollController();
  }

  @override
  void dispose() {
    _advancedVerticalIndexedController.dispose();
    _zoomController.dispose();
    _selectionController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  SSpreadsheet _buildAdvancedSpreadsheet(BuildContext context) {
    return SSpreadsheet(
      rowCount: 120,
      columnCount: 26,
      rowHeaderWidth: 86,
      headerHeight: 48,
      showColumnHeader: _showHeader,
      padding: const EdgeInsets.all(8),
      rowPadding: const EdgeInsets.symmetric(vertical: 1),
      // Zoom applies to the painted sheet only: the export path and the
      // cell builders keep working in natural dimensions.
      zoomController: _zoomController,
      enableZoomGestures: true,
      verticalIndexedController: _advancedVerticalIndexedController,
      verticalPhysics: const BouncingScrollPhysics(),
      horizontalPhysics: const ClampingScrollPhysics(),
      backgroundColor: Theme.of(context).colorScheme.surface,
      repaintBoundaryPerRow: _rowRepaintBoundary,
      addAutomaticKeepAlives: _addAutomaticKeepAlives,
      rowExtentAnimationDuration:
          _animateRowExtent ? const Duration(milliseconds: 220) : Duration.zero,
      selectionController: _selectionController,
      dimUnselectedOpacity: 0.35,
      enableTapToSelectRowHeader: true,
      enableTapToSelectColumnHeader: true,
      onRowHeaderSelected: (rowIndex, key) {
        if (!mounted) return;
        setState(() {
          _selectedInfo = key == null
              ? 'Selection cleared'
              : 'Selected Row ${rowIndex + 1}';
        });
      },
      onColumnHeaderSelected: (columnIndex, key) {
        if (!mounted) return;
        setState(() {
          _selectedInfo = key == null
              ? 'Selection cleared'
              : 'Selected Field ${columnIndex + 1}';
        });
      },
      onSelectionCleared: () {
        if (!mounted) return;
        setState(() => _selectedInfo = 'Selection cleared');
      },
      onCellTap: (rowIndex, columnIndex) {
        if (!mounted) return;
        setState(() {
          _selectedInfo =
              'Cell R${rowIndex + 1} · C${columnIndex + 1} (val ${(rowIndex + 1) * (columnIndex + 1)})';
        });
      },
      enableKeystrokes: _enableKeystrokes,
      onKeystrokeEvent: (event) {
        if (!mounted) return;
        setState(() {
          _lastKeystroke = event.logicalKey.keyLabel;
        });
      },
      rowHeightBuilder: (rowIndex) => rowIndex % 5 == 0 ? 56 : 44,
      columnWidthBuilder: (columnIndex) {
        if (columnIndex == 0) return 180;
        if (columnIndex % 4 == 0) return 140;
        return 110;
      },
      onHorizontalMetricsChanged: (offset, maxExtent, _) {
        if (!mounted) return;
        if ((offset - _horizontalOffset).abs() < 0.5 &&
            (maxExtent - _horizontalMaxExtent).abs() < 0.5) {
          return;
        }
        setState(() {
          _horizontalOffset = offset;
          _horizontalMaxExtent = maxExtent;
        });
      },
      rowHeaderBuilder: (context, rowIndex) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: rowIndex % 2 == 0
              ? Colors.indigo.shade50
              : Colors.indigo.shade100,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('Item ${rowIndex + 1}'),
      ),
      columnHeaderBuilder: (context, columnIndex) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.shade200,
              Colors.deepPurple.shade300,
            ],
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'Field ${columnIndex + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cornerBuilder: (context) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade400,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Icon(Icons.table_chart, color: Colors.white, size: 18),
      ),
      cellBuilder: (context, rowIndex, columnIndex) {
        final colorBand = (rowIndex + columnIndex) % 3;
        final bgColor = switch (colorBand) {
          0 => Colors.white,
          1 => Colors.teal.shade50,
          _ => Colors.amber.shade50,
        };

        return Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            'r${rowIndex + 1} c${columnIndex + 1} · ${(rowIndex + 1) * (columnIndex + 1)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  void _showExportPreview(BuildContext context, SSpreadsheet sheet) {
    const sampleRows = <int>[0, 1, 2, 3];
    final size = sheet.exportSize(context, rowIndices: sampleRows);
    final exportWidget = sheet.buildExport(context, rowIndices: sampleRows);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Export Preview (100% Scale)'),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rows 1–4 natural exportSize: ${size.width.round()} × ${size.height.round()} px (unaffected by zoom).',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(dialogContext).colorScheme.outlineVariant,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: SizedBox(
                        width: size.width,
                        height: size.height,
                        child: exportWidget,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SSpreadsheet Example'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Basic Uses'),
            Tab(text: 'Advanced Uses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBasicExample(context),
          _buildAdvancedExample(context),
        ],
      ),
    );
  }

  Widget _buildBasicExample(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Text(
            'Basic table display: fixed top column header + fixed left row header + synchronized horizontal rows.',
          ),
        ),
        Expanded(
          child: SSpreadsheet(
            rowCount: 30,
            columnCount: 14,
            rowHeaderWidth: 72,
            headerHeight: 44,
            showColumnHeader: true,
            backgroundColor: Theme.of(context).colorScheme.surface,
            rowHeaderBuilder: (context, rowIndex) {
              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade50,
                  border: Border.all(color: Colors.blueGrey.shade100),
                ),
                child: Text('${rowIndex + 1}'),
              );
            },
            columnHeaderBuilder: (context, columnIndex) {
              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.blueGrey.shade100,
                  border: Border.all(color: Colors.blueGrey.shade200),
                ),
                child: Text('Col ${columnIndex + 1}'),
              );
            },
            cornerBuilder: (context) => Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade200,
                border: Border.all(color: Colors.blueGrey.shade300),
              ),
              child: const Text('↕'),
            ),
            cellBuilder: (context, rowIndex, columnIndex) {
              final isEven = (rowIndex + columnIndex).isEven;
              return Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isEven ? Colors.white : Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text('R${rowIndex + 1} · C${columnIndex + 1}'),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedExample(BuildContext context) {
    final infoTextStyle = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final sheet = _buildAdvancedSpreadsheet(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              FilterChip(
                label: const Text('Header'),
                selected: _showHeader,
                onSelected: (v) => setState(() => _showHeader = v),
              ),
              FilterChip(
                label: const Text('enableKeystrokes'),
                selected: _enableKeystrokes,
                onSelected: (v) => setState(() => _enableKeystrokes = v),
              ),
              FilterChip(
                label: const Text('RepaintBoundary'),
                selected: _rowRepaintBoundary,
                onSelected: (v) => setState(() => _rowRepaintBoundary = v),
              ),
              FilterChip(
                label: const Text('Keep Alive'),
                selected: _addAutomaticKeepAlives,
                onSelected: (v) => setState(() => _addAutomaticKeepAlives = v),
              ),
              FilterChip(
                label: const Text('Animate Extent'),
                selected: _animateRowExtent,
                onSelected: (v) => setState(() => _animateRowExtent = v),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SSpreadsheetZoomControls(controller: _zoomController),
              TextButton.icon(
                onPressed: () {
                  _advancedVerticalIndexedController.controller.animateTo(
                    0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                  );
                },
                icon: const Icon(Icons.vertical_align_top, size: 16),
                label: const Text('Top'),
              ),
              TextButton.icon(
                onPressed: () => _showExportPreview(context, sheet),
                icon: const Icon(Icons.file_download_outlined, size: 16),
                label: const Text('Export'),
              ),
              if (_selectionController.hasSelection)
                TextButton(
                  onPressed: () {
                    _selectionController.clear();
                    setState(() => _selectedInfo = 'Selection cleared');
                  },
                  child: const Text('Clear Selection'),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '$_selectedInfo  ·  Key: $_lastKeystroke  ·  H-scroll: ${_horizontalOffset.toStringAsFixed(0)}/${_horizontalMaxExtent.toStringAsFixed(0)}',
              style: infoTextStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Expanded(child: sheet),
      ],
    );
  }
}
