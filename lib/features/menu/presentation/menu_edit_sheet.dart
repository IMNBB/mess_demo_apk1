import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/menu/data/menu_models.dart';
import 'package:mess_demo_apk1/features/menu/presentation/menu_widgets.dart';

/// Opens the edit sheet of one slot (a weekday of the weekly plan or one date). The
/// owner adds, removes and reorders items and marks each Veg or Non-veg; [onSave] sends
/// the whole list (it replaces the slot on the server). Returns true when saved.
Future<bool> showMenuEditSheet(
  BuildContext context, {
  required AppLocalizations l,
  required String title,
  required List<MenuItem> initialItems,
  required Future<void> Function(List<MenuItem> items) onSave,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _MenuEditSheet(
      l: l,
      title: title,
      initialItems: initialItems,
      onSave: onSave,
    ),
  );
  return saved == true;
}

/// Refuses an edit that makes the text longer than [max] Unicode code points (what the
/// server counts), instead of cutting a word in the middle.
class _CodePointLimitFormatter extends TextInputFormatter {
  const _CodePointLimitFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.text.runes.length > max ? oldValue : newValue;
}

class _ItemRow {
  _ItemRow(this.id, String name, this.isVeg)
    : controller = TextEditingController(text: name);

  /// Stable key while rows move.
  final int id;
  final TextEditingController controller;
  bool isVeg;
}

class _MenuEditSheet extends StatefulWidget {
  const _MenuEditSheet({
    required this.l,
    required this.title,
    required this.initialItems,
    required this.onSave,
  });

  final AppLocalizations l;
  final String title;
  final List<MenuItem> initialItems;
  final Future<void> Function(List<MenuItem> items) onSave;

  @override
  State<_MenuEditSheet> createState() => _MenuEditSheetState();
}

class _MenuEditSheetState extends State<_MenuEditSheet> {
  final List<_ItemRow> _rows = [];
  int _nextId = 0;
  bool _busy = false;

  /// The whole-sheet message (a server error or 'enter a name').
  String? _error;

  /// A message under one row, by its position (the server's `items.<n>.name` field, or
  /// an empty name found before sending).
  Map<int, String> _rowErrors = const {};

  AppLocalizations get l => widget.l;

  @override
  void initState() {
    super.initState();
    for (final item in widget.initialItems.take(menuMaxItems)) {
      _addRow(item.name, item.isVeg);
    }
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.controller.dispose();
    }
    super.dispose();
  }

  void _addRow(String name, bool isVeg) {
    final row = _ItemRow(_nextId++, name, isVeg);
    // The counter under the field follows the text.
    row.controller.addListener(() {
      if (mounted) setState(() {});
    });
    _rows.add(row);
  }

  void _add() {
    if (_rows.length >= menuMaxItems) return;
    setState(() {
      // A new item starts as Veg; the owner flips the switch for Non-veg.
      _addRow('', true);
      _rowErrors = const {};
    });
  }

  void _remove(int index) {
    setState(() {
      _rows.removeAt(index).controller.dispose();
      _rowErrors = const {};
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      _rows.insert(newIndex, _rows.removeAt(oldIndex));
      _rowErrors = const {};
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();

    final empty = <int, String>{};
    for (var i = 0; i < _rows.length; i++) {
      if (_rows[i].controller.text.trim().isEmpty) {
        empty[i] = l.text('menu.nameMissing');
      }
    }
    if (empty.isNotEmpty) {
      setState(() {
        _rowErrors = empty;
        _error = l.text('menu.nameRequired');
      });
      return;
    }

    final items = [
      for (final row in _rows)
        MenuItem(name: row.controller.text.trim(), isVeg: row.isVeg),
    ];
    setState(() {
      _busy = true;
      _error = null;
      _rowErrors = const {};
    });
    try {
      await widget.onSave(items);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = apiErrorText(error, l);
        _rowErrors = _serverRowErrors(error);
      });
    }
  }

  /// `items.<n>.name` (or `items.<n>`) field messages of a 422, by row position.
  Map<int, String> _serverRowErrors(Object error) {
    if (error is! ApiException) return const {};
    final pattern = RegExp(r'^(?:body\.)?items\.(\d+)(?:\.|$)');
    final result = <int, String>{};
    error.fieldErrors.forEach((field, message) {
      final match = pattern.firstMatch(field);
      final index = match == null ? null : int.tryParse(match.group(1)!);
      if (index != null && index < _rows.length) {
        result.putIfAbsent(index, () => message);
      }
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final full = _rows.length >= menuMaxItems;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    l
                        .text('menu.itemsCount')
                        .replaceAll('{n}', '${_rows.length}')
                        .replaceAll('{max}', '$menuMaxItems'),
                    style: TextStyle(
                      color: full ? AppColors.amber : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    l.text('menu.sheetEmpty'),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                )
              else
                Flexible(
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    buildDefaultDragHandles: false,
                    itemCount: _rows.length,
                    onReorder: _busy ? (_, _) {} : _reorder,
                    itemBuilder: (context, index) => _rowTile(index),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: full || _busy ? null : _add,
                icon: const Icon(Icons.add_rounded),
                label: Text(l.text('menu.addItem')),
              ),
              if (full)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l
                        .text('menu.maxReached')
                        .replaceAll('{max}', '$menuMaxItems'),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l.text('menu.cancel')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.text('menu.save')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowTile(int index) {
    final row = _rows[index];
    final length = row.controller.text.runes.length;
    return Container(
      key: ValueKey(row.id),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReorderableDragStartListener(
                index: index,
                enabled: !_busy,
                child: Tooltip(
                  message: l.text('menu.dragToReorder'),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(4, 12, 4, 12),
                    child: Icon(
                      Icons.drag_indicator_rounded,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: row.controller,
                  enabled: !_busy,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'[\r\n\t]')),
                    const _CodePointLimitFormatter(menuMaxNameLength),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: l.text('menu.itemName'),
                    counterText: '$length/$menuMaxNameLength',
                    errorText: _rowErrors[index],
                    errorMaxLines: 3,
                  ),
                ),
              ),
              IconButton(
                tooltip: l.text('menu.removeItem'),
                onPressed: _busy ? null : () => _remove(index),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const SizedBox(width: 36),
              VegDot(isVeg: row.isVeg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.text(row.isVeg ? 'menu.veg' : 'menu.nonVeg'),
                  style: TextStyle(
                    color: row.isVeg ? menuVegColor : menuNonVegColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Switch(
                value: row.isVeg,
                thumbColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? menuVegColor
                      : menuNonVegColor,
                ),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? menuVegColor.withValues(alpha: 0.25)
                      : menuNonVegColor.withValues(alpha: 0.2),
                ),
                onChanged: _busy
                    ? null
                    : (value) => setState(() => row.isVeg = value),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
