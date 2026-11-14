import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_provider.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/mess_details.dart';

// NOTE: replace 'your_app' above with your actual package name from pubspec.yaml

enum _FoodFilter { veg, nonVeg }

enum _PackageFilter { monthly, flexible }

const _foodTypeNames = {1: 'Breakfast', 2: 'Lunch', 3: 'Dinner'};

class JoinMessStartScreen extends ConsumerStatefulWidget {
  const JoinMessStartScreen({super.key});

  @override
  ConsumerState<JoinMessStartScreen> createState() =>
      _JoinMessStartScreenState();
}

class _JoinMessStartScreenState extends ConsumerState<JoinMessStartScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final Set<_FoodFilter> _foodFilters = {};
  final Set<_PackageFilter> _packageFilters = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        ref.read(searchNotifierProvider.notifier).loadMore();
      }
    });
    // trigger an initial search so the list isn't empty on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchNotifierProvider.notifier).search();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFoodFilter(_FoodFilter filter) {
    setState(() {
      if (_foodFilters.contains(filter)) {
        _foodFilters.remove(filter);
      } else {
        _foodFilters.add(filter);
      }
    });
    _syncFoodFilterToNotifier();
  }

  void _togglePackageFilter(_PackageFilter filter) {
    setState(() {
      if (_packageFilters.contains(filter)) {
        _packageFilters.remove(filter);
      } else {
        _packageFilters.add(filter);
      }
    });
    _syncPackageFilterToNotifier();
  }

  // The chips are multi-select and the API now accepts a list per filter,
  // so every selected chip is sent. An empty set sends an empty list, which
  // the request layer omits from the body = no filter.
  void _syncFoodFilterToNotifier() {
    final notifier = ref.read(searchNotifierProvider.notifier);
    notifier.updateFoodType(
      _foodFilters.map((f) => f == _FoodFilter.veg ? 1 : 2).toList(),
    );
    notifier.search();
  }

  void _syncPackageFilterToNotifier() {
    final notifier = ref.read(searchNotifierProvider.notifier);
    notifier.updatePackageType(
      _packageFilters.map((f) => f == _PackageFilter.monthly ? 1 : 2).toList(),
    );
    notifier.search();
  }

  void _onSearchSubmitted(String value) {
    ref.read(searchNotifierProvider.notifier).updateSearchQuery(value.trim());
    ref.read(searchNotifierProvider.notifier).search();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(selectedLanguageProvider);
    final localizations = AppLocalizations(language);
    final textTheme = Theme.of(context).textTheme;
    final searchState = ref.watch(searchNotifierProvider);
    final notifier = ref.read(searchNotifierProvider.notifier);

    return PopScope(
      canPop: false,
      child: AppScaffold(
        showSignOut: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primary,
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.text('joinMess.title'),
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          localizations.text('joinMess.subtitle'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: _onSearchSubmitted,
                decoration: InputDecoration(
                  labelText: localizations.text('joinMess.searchLabel'),
                  hintText: localizations.text('joinMess.searchHint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.trim().isEmpty
                      ? null
                      : IconButton(
                          tooltip: localizations.text('joinMess.clearSearch'),
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            _onSearchSubmitted('');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 22),
              _FilterPanel(
                title: localizations.text('joinMess.filtersTitle'),
                children: [
                  _FilterSection(
                    title: localizations.text('joinMess.foodType'),
                    children: [
                      _FilterPill(
                        label: localizations.text('food.veg'),
                        icon: Icons.eco_rounded,
                        selected: _foodFilters.contains(_FoodFilter.veg),
                        onSelected: () => _toggleFoodFilter(_FoodFilter.veg),
                      ),
                      _FilterPill(
                        label: localizations.text('food.nonVeg'),
                        icon: Icons.set_meal_rounded,
                        selected: _foodFilters.contains(_FoodFilter.nonVeg),
                        onSelected: () => _toggleFoodFilter(_FoodFilter.nonVeg),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: localizations.text('joinMess.packageType'),
                    children: [
                      _FilterPill(
                        label: localizations.text('addMess.packages.monthly'),
                        icon: Icons.calendar_month_rounded,
                        selected: _packageFilters.contains(
                          _PackageFilter.monthly,
                        ),
                        onSelected: () =>
                            _togglePackageFilter(_PackageFilter.monthly),
                      ),
                      _FilterPill(
                        label: localizations.text('addMess.packages.flexible'),
                        icon: Icons.tune_rounded,
                        selected: _packageFilters.contains(
                          _PackageFilter.flexible,
                        ),
                        onSelected: () =>
                            _togglePackageFilter(_PackageFilter.flexible),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SearchSummary(
                searchText: _searchController.text.trim(),
                activeFilterCount: _foodFilters.length + _packageFilters.length,
              ),
              const SizedBox(height: 14),
              Builder(
                builder: (context) {
                  if (searchState.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (searchState.error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Something went wrong: ${searchState.error}'),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: notifier.search,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (searchState.results.isEmpty) {
                    return const Center(child: Text('No messes found.'));
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount:
                        searchState.results.length +
                        (searchState.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == searchState.results.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final mess = searchState.results[index];
                      return MessCard(
                        name: mess.messName,
                        area: mess.messCity,
                        foodText: mess.foodServiceTypes.isNotEmpty
                            ? mess.foodServiceTypes
                                  .map((e) => e.foodServiceTypeName)
                                  .join(', ')
                            : 'Food type not listed',
                        packageText: mess.packageTypes.isNotEmpty
                            ? mess.packageTypes
                                  .map((e) => e.packageName)
                                  .join(', ')
                            : 'No packages listed',
                        // timingText: mess.serviceTimings.isNotEmpty
                        //     ? mess.serviceTimings
                        //           .map(
                        //             (e) => e.endTime != null
                        //                 ? '${e.startTime}–${e.endTime}'
                        //                 : e.startTime,
                        //           )
                        //           .join(', ')
                        //     : 'No service timings listed',
                        timingLines: mess.serviceTimings.isNotEmpty
                            ? mess.serviceTimings.map((e) {
                                final name =
                                    _foodTypeNames[e.foodTypeId] ??
                                    'Unspecified';
                                final time = e.endTime != null
                                    ? '${e.startTime}–${e.endTime}'
                                    : e.startTime;
                                return '$name: $time';
                              }).toList()
                            : ['No service timings listed'],
                        onViewDetails: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MessDetailScreen(mess: mess),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// _FilterPanel, _FilterSection, _FilterPill, _SearchSummary, _InfoChip
// unchanged from your version — no bugs in those.
class _FilterPanel extends StatelessWidget {
  const _FilterPanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: children),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 18,
        color: selected ? AppColors.primary : AppColors.textMuted,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      selectedColor: AppColors.primarySoft,
      backgroundColor: AppColors.card,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _SearchSummary extends StatelessWidget {
  const _SearchSummary({
    required this.searchText,
    required this.activeFilterCount,
  });

  final String searchText;
  final int activeFilterCount;

  @override
  Widget build(BuildContext context) {
    final hasSearch = searchText.isNotEmpty;
    final summary = hasSearch
        ? 'Showing messes for "$searchText"'
        : 'Showing nearby messes';
    final filterText = activeFilterCount == 0
        ? 'No filters selected'
        : '$activeFilterCount filters selected';

    return Row(
      children: [
        Expanded(
          child: Text(
            summary,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          filterText,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class MessCard extends StatelessWidget {
  const MessCard({
    required this.name,
    required this.area,
    required this.foodText,
    required this.packageText,
    required this.timingLines,
    required this.onViewDetails,
  });

  final String name;
  final String area;
  final String foodText;
  final String packageText;
  final List<String> timingLines;

  final VoidCallback onViewDetails;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  area,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(text: foodText),
              _InfoChip(text: packageText),
            ],
          ),
          if (timingLines.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: timingLines
                  .map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            line,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onViewDetails,
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
