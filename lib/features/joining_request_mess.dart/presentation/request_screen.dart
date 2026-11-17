import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/PendingRequestCard.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/provider/package_request_provider.dart';

class PackageTypeSelector extends ConsumerStatefulWidget {
  const PackageTypeSelector({super.key, required this.messId});

  final int messId;

  @override
  ConsumerState<PackageTypeSelector> createState() =>
      _PackageTypeSelectorState();
}

class _PackageTypeSelectorState extends ConsumerState<PackageTypeSelector> {
  int _selectedIndex = 0;

  // Requests being approved/rejected right now (a second tap is ignored).
  final Set<String> _busy = {};

  Future<void> _decide({
    required bool monthly,
    required int requestId,
    required bool approve,
  }) async {
    final key = '${monthly ? 'm' : 'f'}$requestId';
    if (!_busy.add(key)) {
      return;
    }

    String message;
    try {
      if (monthly) {
        await const MonthlyRequestOwnerApiService().decideRequest(
          requestId,
          approve: approve,
        );
      } else {
        await const FlexibleRequestOwnerApiService().decideRequest(
          requestId,
          approve: approve,
        );
      }
      message = approve ? 'Request approved' : 'Request rejected';
    } catch (e) {
      message = e.toString();
    } finally {
      _busy.remove(key);
    }

    if (!mounted) {
      return;
    }
    // Reload either way: a 409/410 means the request is no longer pending.
    ref.invalidate(
      monthly
          ? monthlyRequestsProvider(widget.messId)
          : flexibleRequestsProvider(widget.messId),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final monthlyRequests = ref.watch(monthlyRequestsProvider(widget.messId));

    final flexibleRequests = ref.watch(flexibleRequestsProvider(widget.messId));

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Requests')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PackageTypeTabs(
              selectedIndex: _selectedIndex,
              onChanged: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),

            const SizedBox(height: 20),

            if (_selectedIndex == 0)
              monthlyRequests.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(error.toString()),
                data: (requests) {
                  if (requests.isEmpty) {
                    return const Text('No monthly requests found.');
                  }

                  return Expanded(
                    child: ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];

                        return PendingRequestCard(
                          userName: request.user?.fullName ?? 'Unknown user',
                          status: request.status,
                          requestedServices: _monthlyRequestedServices(request),
                          onAllow: () => _decide(
                            monthly: true,
                            requestId: request.requestId,
                            approve: true,
                          ),
                          onDeny: () => _decide(
                            monthly: true,
                            requestId: request.requestId,
                            approve: false,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

            if (_selectedIndex == 1)
              flexibleRequests.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(error.toString()),
                data: (requests) {
                  if (requests.isEmpty) {
                    return const Text('No flexible requests found.');
                  }

                  return Expanded(
                    child: ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final request = requests[index];

                        return PendingRequestCard(
                          userName: request.user?.fullName ?? 'Unknown user',
                          status: request.status,
                          requestedServices: _flexibleRequestedServices(
                            request,
                          ),
                          onAllow: () => _decide(
                            monthly: false,
                            requestId: request.requestId,
                            approve: true,
                          ),
                          onDeny: () => _decide(
                            monthly: false,
                            requestId: request.requestId,
                            approve: false,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  List<String> _monthlyRequestedServices(MonthlyRequestOwnerResponse request) {
    final foodTypes = request.foodTypes
        .map((item) => item.foodTypeName)
        .whereType<String>()
        .join(', ');

    final serviceTypes = request.serviceTypes
        .map((item) => item.typeName)
        .whereType<String>()
        .join(', ');

    final servicesOffered = request.servicesOffered
        .map((item) => item.foodServiceTypeName)
        .whereType<String>()
        .join(', ');

    final packageType = request.packageType?.packageTypeName ?? 'N/A';

    return [
      'Meal Preferences:\n${foodTypes.isNotEmpty ? foodTypes : 'N/A'}',
      'Food Preferences:\n${serviceTypes.isNotEmpty ? serviceTypes : 'N/A'}',
      'Additional Services:\n${servicesOffered.isNotEmpty ? servicesOffered : 'N/A'}',
      'Selected Package:\n$packageType',
    ];
  }

  List<String> _flexibleRequestedServices(
    FlexibleRequestOwnerResponse request,
  ) {
    final foodTypes = request.foodTypes
        .map((item) => item.foodTypeName)
        .whereType<String>()
        .join(', ');

    final serviceTypes = request.serviceTypes
        .map((item) => item.typeName)
        .whereType<String>()
        .join(', ');

    final servicesOffered = request.servicesOffered
        .map((item) => item.foodServiceTypeName)
        .whereType<String>()
        .join(', ');

    final packageType = request.packageType?.packageTypeName ?? 'N/A';

    return [
      'Meal Preferences:\n${foodTypes.isNotEmpty ? foodTypes : 'N/A'}',
      'Food Preferences:\n${serviceTypes.isNotEmpty ? serviceTypes : 'N/A'}',
      'Additional Services:\n${servicesOffered.isNotEmpty ? servicesOffered : 'N/A'}',
      'Selected Package:\n$packageType',
      'Requested Days:\n${request.noOfDaysRequested}',
      'Requested Coins:\n${request.noOfCoinsRequested}',
    ];
  }
}

// ============================================================
// PACKAGE TYPE TABS
// ============================================================

class _PackageTypeTabs extends StatelessWidget {
  const _PackageTypeTabs({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PackageTab(
              label: 'Monthly',
              icon: Icons.calendar_month_rounded,
              selected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),

          const SizedBox(width: 4),

          Expanded(
            child: _PackageTab(
              label: 'Flexible',
              icon: Icons.event_repeat_rounded,
              selected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PACKAGE TAB
// ============================================================

class _PackageTab extends StatelessWidget {
  const _PackageTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : AppColors.textMuted,
              ),

              const SizedBox(width: 6),

              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textMuted,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
