import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';

// Widgets and small models shared by the add-mess wizard and the edit-mess screen.

class MealTiming {
  TimeOfDay? start;
  TimeOfDay? end;
  final Set<String> offDays = {};
}

/// True when [end] is earlier in the day than [start], i.e. the window would run past midnight.
bool endsBeforeStart(TimeOfDay start, TimeOfDay end) =>
    end.hour * 60 + end.minute < start.hour * 60 + start.minute;

class MealPackageConfig {
  bool monthly = false;
  bool flexible = false;
  int monthlyCoins = 30;
  bool carryForward = false;
  int carryForwardPoints = 0;
  bool extendable = false;
  int extendedDays = 0;
}

class TimingCard extends StatelessWidget {
  const TimingCard({
    super.key,
    required this.mealLabel,
    required this.timing,
    required this.startLabel,
    required this.endLabel,
    required this.selectLabel,
    required this.closedDaysTitle,
    required this.closedDaysSubtitle,
    required this.dayLabel,
    required this.closedLabel,
    required this.openEveryDayLabel,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onToggleOffDay,
  });

  final String mealLabel;
  final MealTiming timing;
  final String startLabel;
  final String endLabel;
  final String selectLabel;
  final String closedDaysTitle;
  final String closedDaysSubtitle;
  final String Function(String day) dayLabel;
  final String closedLabel;
  final String openEveryDayLabel;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<String> onToggleOffDay;

  @override
  Widget build(BuildContext context) {
    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(mealLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TimeButton(
                  label: startLabel,
                  value: _format(timing.start, selectLabel),
                  onTap: onPickStart,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TimeButton(
                  label: endLabel,
                  value: _format(timing.end, selectLabel),
                  onTap: onPickEnd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            closedDaysTitle,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            closedDaysSubtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          ClosedDaysPicker(
            closedDays: timing.offDays,
            dayLabel: dayLabel,
            closedLabel: closedLabel,
            noneLabel: openEveryDayLabel,
            onToggle: onToggleOffDay,
          ),
        ],
      ),
    );
  }

  static String _format(TimeOfDay? time, String selectLabel) {
    if (time == null) return selectLabel;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

/// The seven week-day chips of one meal. A chosen day means the mess is CLOSED that day: it is
/// drawn solid with white text, and a line under the chips names the closed days.
class ClosedDaysPicker extends StatelessWidget {
  const ClosedDaysPicker({
    super.key,
    required this.closedDays,
    required this.dayLabel,
    required this.closedLabel,
    required this.noneLabel,
    required this.onToggle,
  });

  final Set<String> closedDays;
  final String Function(String day) dayLabel;
  final String closedLabel;
  final String noneLabel;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final closed = kWeekDays.where(closedDays.contains).map(dayLabel).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kWeekDays.map((day) {
            final selected = closedDays.contains(day);
            return FilterChip(
              label: Text(dayLabel(day)),
              selected: selected,
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => onToggle(day),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          closed.isEmpty ? noneLabel : '$closedLabel: $closed',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class TimeButton extends StatelessWidget {
  const TimeButton({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PackageCard extends StatefulWidget {
  const PackageCard({
    super.key,
    required this.mealLabel,
    required this.config,
    required this.monthlyLabel,
    required this.flexibleLabel,
    required this.monthlyCoinsLabel,
    required this.carryForwardLabel,
    required this.carryForwardLimitLabel,
    required this.extendableLabel,
    required this.extendedDaysLabel,
    required this.onChanged,
    this.monthlyLocked,
    this.flexibleLocked,
  });

  /// Edit screen: when set, the kind switch is hidden (the mess offers the kind or not and
  /// the owner cannot change that). Null = a free switch (add-mess wizard).
  final bool? monthlyLocked;
  final bool? flexibleLocked;

  final String mealLabel;
  final MealPackageConfig config;
  final String monthlyLabel;
  final String flexibleLabel;
  final String monthlyCoinsLabel;
  final String carryForwardLabel;
  final String carryForwardLimitLabel;
  final String extendableLabel;
  final String extendedDaysLabel;
  final VoidCallback onChanged;

  @override
  State<PackageCard> createState() => PackageCardState();
}

class PackageCardState extends State<PackageCard> {
  late final TextEditingController _coinsController;
  late final TextEditingController _carryController;
  late final TextEditingController _daysController;

  @override
  void initState() {
    super.initState();
    _coinsController = TextEditingController(
      text: widget.config.monthlyCoins.toString(),
    );
    _carryController = TextEditingController(
      text: widget.config.carryForwardPoints.toString(),
    );
    _daysController = TextEditingController(
      text: widget.config.extendedDays.toString(),
    );
  }

  @override
  void dispose() {
    _coinsController.dispose();
    _carryController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    return MessPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.mealLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          if (widget.monthlyLocked == null)
            SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(widget.monthlyLabel),
            value: config.monthly,
            onChanged: (value) => _update(() => config.monthly = value),
          ),
          if (widget.flexibleLocked == null)
            SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(widget.flexibleLabel),
            value: config.flexible,
            onChanged: (value) => _update(() => config.flexible = value),
          ),
          if (config.monthly) ...[
            TextField(
              controller: _coinsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: widget.monthlyCoinsLabel),
              onChanged: (value) =>
                  config.monthlyCoins = int.tryParse(value) ?? 0,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.carryForwardLabel),
              value: config.carryForward,
              onChanged: (value) => _update(() {
                config.carryForward = value;
                if (!value) {
                  config.carryForwardPoints = 0;
                  _carryController.text = '0';
                }
              }),
            ),
            if (config.carryForward)
              TextField(
                controller: _carryController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.carryForwardLimitLabel,
                ),
                onChanged: (value) =>
                    config.carryForwardPoints = int.tryParse(value) ?? 0,
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(widget.extendableLabel),
              value: config.extendable,
              onChanged: (value) => _update(() {
                config.extendable = value;
                if (!value) {
                  config.extendedDays = 0;
                  _daysController.text = '0';
                }
              }),
            ),
            if (config.extendable)
              TextField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.extendedDaysLabel,
                ),
                onChanged: (value) =>
                    config.extendedDays = int.tryParse(value) ?? 0,
              ),
          ],
        ],
      ),
    );
  }

  void _update(VoidCallback update) {
    setState(update);
    widget.onChanged();
  }
}

class MessPanel extends StatelessWidget {
  const MessPanel({
    super.key,required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

const kWeekDays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];
