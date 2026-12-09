import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/buttons/primary_button.dart';
import 'package:mess_demo_apk1/features/add_mess/presentation/widgets/mess_form_widgets.dart';
import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';

/// "Combo package" section of the owner's package step (add-mess wizard and edit-mess):
/// the combos made so far (edit / delete) and an Add button. A combo is made in a sheet
/// so a half-filled form never gets lost or sent by mistake. [combos] is the parent's list
/// (changed in place; [onChanged] asks the parent to rebuild). The parent sends the FULL
/// list with the packages, so combos are never lost or doubled.
class ComboPackagesEditor extends StatelessWidget {
  const ComboPackagesEditor({
    super.key,
    required this.l,
    required this.meals,
    required this.combos,
    required this.onChanged,
    this.note,
  });

  final AppLocalizations l;

  /// The meals the mess offers (id and name).
  final List<MasterItem> meals;
  final List<ComboConfigInput> combos;
  final VoidCallback onChanged;

  /// An extra line under the title (for example "saved with the Save button below").
  final String? note;

  String _mealNames(ComboConfigInput combo) {
    return comboMealsLabel(
      combo.sortedMealIds.map(
        (id) => meals
            .firstWhere(
              (meal) => meal.id == id,
              orElse: () => MasterItem(id: id, name: '#$id'),
            )
            .name,
      ),
    );
  }

  String _summary(ComboConfigInput combo) {
    return l
        .text('combo.line')
        .replaceAll('{coins}', '${combo.coins}')
        .replaceAll('{days}', '${combo.validityDays}');
  }

  Future<void> _add(BuildContext context) async {
    final created = await showComboEditorSheet(context, l: l, meals: meals);
    if (created != null) {
      combos.add(created);
      onChanged();
    }
  }

  Future<void> _edit(BuildContext context, int index) async {
    final changed = await showComboEditorSheet(
      context,
      l: l,
      meals: meals,
      initial: combos[index],
    );
    if (changed != null) {
      combos[index] = changed;
      onChanged();
    }
  }

  Future<void> _delete(BuildContext context, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.text('combo.deleteTitle')),
        content: Text(
          l.text('combo.deleteBody').replaceAll('{meals}', _mealNames(combos[index])),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.text('requests.cancelKeep')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.text('combo.delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      combos.removeAt(index);
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: AppColors.textMuted);
    final canAdd = meals.length >= 2;

    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('combo.title'),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(l.text('combo.subtitle'), style: muted),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(note!, style: muted),
          ],
          const SizedBox(height: 12),
          if (combos.isEmpty)
            Text(l.text('combo.none'), style: muted)
          else
            for (var i = 0; i < combos.length; i++) ...[
              _ComboRow(
                title: _mealNames(combos[i]),
                summary: _summary(combos[i]),
                extra: [
                  if (combos[i].extendable)
                    l
                        .text('combo.extraLine')
                        .replaceAll('{n}', '${combos[i].extendedDays}'),
                  if (combos[i].carryForward)
                    l
                        .text('combo.carryLine')
                        .replaceAll('{n}', '${combos[i].carryForwardPoints}'),
                ].join(' · '),
                editLabel: l.text('combo.edit'),
                deleteLabel: l.text('combo.delete'),
                onEdit: () => _edit(context, i),
                onDelete: () => _delete(context, i),
              ),
              const SizedBox(height: 8),
            ],
          if (!canAdd) ...[
            const SizedBox(height: 4),
            Text(l.text('combo.needTwoMeals'), style: muted),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: canAdd ? () => _add(context) : null,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.text('combo.add')),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComboRow extends StatelessWidget {
  const _ComboRow({
    required this.title,
    required this.summary,
    required this.extra,
    required this.editLabel,
    required this.deleteLabel,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final String summary;
  final String extra;
  final String editLabel;
  final String deleteLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(summary),
                if (extra.isNotEmpty)
                  Text(
                    extra,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: editLabel,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            tooltip: deleteLabel,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

/// Opens the combo form. Returns the saved combo (a new object), or null when closed.
Future<ComboConfigInput?> showComboEditorSheet(
  BuildContext context, {
  required AppLocalizations l,
  required List<MasterItem> meals,
  ComboConfigInput? initial,
}) {
  return showModalBottomSheet<ComboConfigInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) =>
        _ComboForm(l: l, meals: meals, initial: initial?.copy()),
  );
}

class _ComboForm extends StatefulWidget {
  const _ComboForm({required this.l, required this.meals, this.initial});

  final AppLocalizations l;
  final List<MasterItem> meals;
  final ComboConfigInput? initial;

  @override
  State<_ComboForm> createState() => _ComboFormState();
}

class _ComboFormState extends State<_ComboForm> {
  late final ComboConfigInput _combo = widget.initial ?? ComboConfigInput();
  late final TextEditingController _coins = TextEditingController(
    text: '${_combo.coins}',
  );
  late final TextEditingController _days = TextEditingController(
    text: '${_combo.validityDays}',
  );
  late final TextEditingController _carry = TextEditingController(
    text: '${_combo.carryForwardPoints}',
  );
  late final TextEditingController _extra = TextEditingController(
    text: '${_combo.extendedDays}',
  );
  String? _error;

  @override
  void dispose() {
    _coins.dispose();
    _days.dispose();
    _carry.dispose();
    _extra.dispose();
    super.dispose();
  }

  AppLocalizations get l => widget.l;

  /// A gentle hint (never blocks saving) when the coins and the days look odd.
  String? get _hint {
    if (_combo.coins < 1 ||
        _combo.validityDays < 1 ||
        _combo.mealIds.length < 2) {
      return null;
    }
    final rate = _combo.coins / _combo.validityDays;
    var rateText = rate.toStringAsFixed(2);
    if (rateText.contains('.')) {
      rateText = rateText.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    if (rate < 1) {
      return l.text('combo.hintLow').replaceAll('{rate}', rateText);
    }
    if (rate > _combo.mealIds.length) {
      return l
          .text('combo.hintHigh')
          .replaceAll('{rate}', rateText)
          .replaceAll('{n}', '${_combo.mealIds.length}');
    }
    return null;
  }

  void _save() {
    final key = comboProblemKey(_combo);
    if (key != null) {
      setState(() => _error = l.text(key));
      return;
    }
    Navigator.of(context).pop(_combo);
  }

  Widget _number(
    TextEditingController controller,
    String label,
    void Function(int value) assign,
  ) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: InputDecoration(labelText: label),
      onChanged: (value) => setState(() {
        assign(int.tryParse(value) ?? 0);
        _error = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hint;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.initial == null
                  ? l.text('combo.formTitleNew')
                  : l.text('combo.formTitleEdit'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              l.text('combo.meals'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final meal in widget.meals)
                  FilterChip(
                    label: Text(meal.name),
                    selected: _combo.mealIds.contains(meal.id),
                    onSelected: (_) => setState(() {
                      if (!_combo.mealIds.remove(meal.id)) {
                        _combo.mealIds.add(meal.id);
                      }
                      _error = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _number(_coins, l.text('combo.coins'), (v) => _combo.coins = v),
            _number(
              _days,
              l.text('combo.days'),
              (v) => _combo.validityDays = v,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.text('combo.extendable')),
              value: _combo.extendable,
              onChanged: (value) => setState(() {
                _combo.extendable = value;
                if (!value) {
                  _combo.extendedDays = 0;
                  _extra.text = '0';
                }
                _error = null;
              }),
            ),
            if (_combo.extendable)
              _number(
                _extra,
                l.text('combo.extraDays'),
                (v) => _combo.extendedDays = v,
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.text('combo.carryForward')),
              value: _combo.carryForward,
              onChanged: (value) => setState(() {
                _combo.carryForward = value;
                if (!value) {
                  _combo.carryForwardPoints = 0;
                  _carry.text = '0';
                }
                _error = null;
              }),
            ),
            if (_combo.carryForward)
              _number(
                _carry,
                l.text('combo.carryPoints'),
                (v) => _combo.carryForwardPoints = v,
              ),
            if (hint != null) ...[
              const SizedBox(height: 8),
              Text(
                hint,
                style: const TextStyle(color: AppColors.amber, fontSize: 13),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 14),
            PrimaryButton(
              label: l.text('combo.save'),
              icon: Icons.check_rounded,
              onPressed: _save,
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.text('combo.cancel')),
            ),
          ],
        ),
      ),
    );
  }
}
