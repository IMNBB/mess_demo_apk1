//here he will see the details pf tje mess he wants to request to jpin

//here we will show him the two options if monthly presesnt then show monthly, flexinble is there then how fexible and if noth then sho both
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_search/data/flexible_package.dart';
import 'package:mess_demo_apk1/features/customer_search/data/messOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/monthly_package.dart';
import 'package:mess_demo_apk1/features/customer_status/presentation/screens/customer_dashboard_screen.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/flexible_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_response.dart';

class MessDetailScreen extends ConsumerStatefulWidget {
  const MessDetailScreen({super.key, required this.mess});
  final MessOut mess;

  @override
  ConsumerState<MessDetailScreen> createState() => _MessDetailScreenState();
}

class _MessDetailScreenState extends ConsumerState<MessDetailScreen> {
  int?
  _selectedPackageTypeId; // 1 = monthly, 2 = flexible — from mess.packageTypes
  final Set<int> _selectedVegNonVegTypeIds = {};
  final Set<int> _selectedFoodTypeIds = {};
  final _daysController = TextEditingController();
  final _coinsController = TextEditingController();
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    if (widget.mess.foodVegNonVegTypes.isNotEmpty) {
      _selectedVegNonVegTypeIds.add(
        widget.mess.foodVegNonVegTypes.first.typeId,
      );
    }
  }

  @override
  void dispose() {
    _daysController.dispose();
    _coinsController.dispose();
    super.dispose();
  }

  bool get _isMonthly => _selectedPackageTypeId == 1;
  bool get _isFlexible => _selectedPackageTypeId == 2;

  List<MonthlyPackage> get _monthlyConfigs =>
      widget.mess.monthlyPackagesConfig ?? [];

  List<FlexiblePackageConfigOut> get _flexibleConfigs =>
      widget.mess.flexiblePackagesConfig ?? [];

  int get _monthlyTotalCoins {
    int total = 0;
    for (final id in _selectedFoodTypeIds) {
      final cfg = _monthlyConfigs.where((c) => c.foodTypeId == id);
      if (cfg.isNotEmpty) total += cfg.first.monthlyCoins;
    }
    return total;
  }

  void _resetSelectionForPackageChange(int packageTypeId) {
    setState(() {
      _selectedPackageTypeId = packageTypeId;
      _selectedFoodTypeIds.clear();
      _daysController.clear();
      _coinsController.clear();
      _submitError = null;
    });
  }

  // void _selectVegNonVegType(int typeId) {
  //   setState(() {
  //     _selectedVegNonVegTypeIds = typeId;
  //     _selectedFoodTypeIds.clear();
  //     _submitError = null;
  //   });
  // }
  void _toggleVegNonVegType(int typeId) {
    setState(() {
      if (_selectedVegNonVegTypeIds.contains(typeId)) {
        _selectedVegNonVegTypeIds.remove(typeId);
      } else {
        _selectedVegNonVegTypeIds.add(typeId);
      }
      _submitError = null;
    });
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);

    if (_selectedVegNonVegTypeIds.isEmpty) {
      setState(() => _submitError = 'Select Veg or Non-Veg.');
      return;
    }
    if (_selectedFoodTypeIds.isEmpty) {
      setState(() => _submitError = 'Select at least one food type.');
      return;
    }

    final serviceTypeIds = _selectedVegNonVegTypeIds.toList(); // veg / non-veg
    const serviceOfferedIds = <int>[1]; // still a placeholder
    final packageTypeIds = _selectedPackageTypeId!;
    final foodTypeIds = _selectedFoodTypeIds.toList();

    setState(() => _submitting = true);

    try {
      if (_isMonthly) {
        final request = MonthlyPackageRequest(
          foodTypeId: foodTypeIds,
          serviceTypeId: serviceTypeIds,
          serviceOfferedId: serviceOfferedIds,
          packageTypeId: packageTypeIds,
        );
        final response = await const MonthlyPackageRequestApiService()
            .createRequest(widget.mess.messId, request);
        if (!mounted) return;
        _showSuccess(response);
      } else {
        final days = int.tryParse(_daysController.text.trim());
        final coins = int.tryParse(_coinsController.text.trim());

        if (days == null || days < 1 || days > 30) {
          setState(() => _submitError = 'Days must be between 1 and 30.');
          return;
        }
        if (coins == null || coins < 1 || coins > 15) {
          setState(() => _submitError = 'Coins must be between 1 and 15.');
          return;
        }

        final request = FlexiblePackageRequest(
          foodTypeId: foodTypeIds,
          serviceTypeId: serviceTypeIds,
          serviceOfferedId: serviceOfferedIds,
          packageTypeId: packageTypeIds,
          noOfDaysRequested: days,
          noOfCoinsRequested: coins,
        );
        final response = await const FlexiblePackageRequestApiService()
            .createRequest(widget.mess.messId, request);
        if (!mounted) return;
        _showSuccess(response);
      }
    } catch (e) {
      setState(
        () => _submitError = e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSuccess(PackageRequestResponse response) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Request submitted'),
        content: Text(
          'Status: ${response.status}\n'
          'Valid till: ${response.requestValidTill}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => CustomerDashboardScreen(),
                ),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mess = widget.mess;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(mess.messName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mess.messName,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(mess.messAddress, style: textTheme.bodyMedium),
            Text(
              '${mess.messCity} - ${mess.messPincode}',
              style: textTheme.bodySmall,
            ),
            if (mess.messPhone != null) ...[
              const SizedBox(height: 4),
              Text(mess.messPhone!, style: textTheme.bodySmall),
            ],
            if (mess.foodVegNonVegTypes.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Food Types',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: mess.foodVegNonVegTypes.map((type) {
                  final selected = _selectedVegNonVegTypeIds.contains(
                    type.typeId,
                  );
                  return ChoiceChip(
                    label: Text(type.typeName),
                    selected: selected,
                    onSelected: (_) => _toggleVegNonVegType(type.typeId),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 20),

            if (mess.packageTypes.isEmpty)
              const Text('No packages available for this mess.')
            else ...[
              Text(
                'Package type',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: mess.packageTypes.map((pkg) {
                  debugPrint(
                    '[PKG] id=${pkg.packageTypeId} type=${pkg.packageTypeId.runtimeType} name=${pkg.packageName}',
                  );
                  final selected = _selectedPackageTypeId == pkg.packageTypeId;
                  return ChoiceChip(
                    label: Text(pkg.packageName),
                    selected: selected,
                    onSelected: (_) {
                      debugPrint('[PKG] tapped id=${pkg.packageTypeId}');
                      _resetSelectionForPackageChange(pkg.packageTypeId);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              if (_isMonthly) _buildMonthlyForm(textTheme),
              if (_isFlexible) _buildFlexibleForm(textTheme),

              if (_submitError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _submitError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Request'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyForm(TextTheme textTheme) {
    final eligibleFoodTypeIds = _monthlyConfigs
        .map((c) => c.foodTypeId)
        .toSet();
    final eligibleFoods = widget.mess.foodServices
        .where((f) => eligibleFoodTypeIds.contains(f.foodTypeId))
        .toList();
    debugPrint(
      '[VEG] chips = ${widget.mess.foodVegNonVegTypes.map((t) => '${t.typeId}:${t.typeName}').toList()}',
    );
    debugPrint('[VEG] selected = $_selectedVegNonVegTypeIds');
    debugPrint(
      '[FOOD] services = ${widget.mess.foodServices.map((f) => '${f.foodTypeId}:${f.foodTypeName}').toList()}',
    );
    debugPrint('[FOOD] eligible ids = $eligibleFoodTypeIds');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select food types',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (eligibleFoods.isEmpty)
          const Text(
            'No monthly food-type configuration available for this mess.',
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: eligibleFoods.map((food) {
              final cfg = _monthlyConfigs.firstWhere(
                (c) => c.foodTypeId == food.foodTypeId,
              );
              final selected = _selectedFoodTypeIds.contains(food.foodTypeId);
              return FilterChip(
                label: Text('${food.foodTypeName} (${cfg.monthlyCoins} coins)'),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    if (selected) {
                      _selectedFoodTypeIds.remove(food.foodTypeId);
                    } else {
                      _selectedFoodTypeIds.add(food.foodTypeId);
                    }
                  });
                },
              );
            }).toList(),
          ),
        const SizedBox(height: 12),
        Text(
          'Total: $_monthlyTotalCoins coins',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _buildFlexibleForm(TextTheme textTheme) {
    debugPrint('[FLEX] building form');
    debugPrint('[FLEX] raw config = ${widget.mess.flexiblePackagesConfig}');
    debugPrint('[FLEX] config count = ${_flexibleConfigs.length}');

    final eligibleFoodTypeIds = _flexibleConfigs
        .map((c) => c.foodTypeId)
        .toSet();
    debugPrint(
      '[VEG] chips = ${widget.mess.foodVegNonVegTypes.map((t) => '${t.typeId}:${t.typeName}').toList()}',
    );
    debugPrint('[VEG] selected = $_selectedVegNonVegTypeIds');
    debugPrint(
      '[FOOD] services = ${widget.mess.foodServices.map((f) => '${f.foodTypeId}:${f.foodTypeName}').toList()}',
    );
    debugPrint('[FOOD] eligible ids = $eligibleFoodTypeIds');
    debugPrint('[FLEX] eligible ids = $eligibleFoodTypeIds');
    debugPrint(
      '[FLEX] foodServices = ${widget.mess.foodServices.map((f) => '${f.foodTypeId}:${f.foodTypeName}').toList()}',
    );
    final eligibleFoods = widget.mess.foodServices
        .where((f) => eligibleFoodTypeIds.contains(f.foodTypeId))
        .toList();
    debugPrint('[FLEX] eligible foods = ${eligibleFoods.length}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select food types',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (eligibleFoods.isEmpty)
          const Text(
            'No flexible food-type configuration available for this mess.',
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: eligibleFoods.map((food) {
              final selected = _selectedFoodTypeIds.contains(food.foodTypeId);
              return FilterChip(
                label: Text(food.foodTypeName),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    if (selected) {
                      _selectedFoodTypeIds.remove(food.foodTypeId);
                    } else {
                      _selectedFoodTypeIds.add(food.foodTypeId);
                    }
                  });
                },
              );
            }).toList(),
          ),
        const SizedBox(height: 16),
        TextField(
          controller: _daysController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Days requested (1-30)'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _coinsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Coins requested (1-15)',
          ),
        ),
      ],
    );
  }
}
