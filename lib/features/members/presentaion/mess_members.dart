import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/core/widgets/layout/app_scaffold.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';
import 'package:mess_demo_apk1/features/owner_grouping/customer_group_key.dart';
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';
import 'package:mess_demo_apk1/features/members/presentaion/member_detail_screen.dart';
import 'package:mess_demo_apk1/features/members/provider/member_provider.dart';
import 'package:mess_demo_apk1/features/owner_status/data/owner_mess_out.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/future_provider.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key, this.embedded = false});

  /// True when shown as the Members tab of the owner shell (no back button, no own
  /// Scaffold).
  final bool embedded;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  int _selectedTab = 0;

  /// The meal chip the owner picked (`food_type_id`; null = All meals). Until the owner
  /// picks one, the first offered meal (Breakfast, Lunch, Dinner order) is used.
  int? _mealFilter;
  bool _mealChosen = false;

  /// The last loaded lists, kept on screen while another meal chip loads.
  MembersData? _lastData;

  /// Text-only search over the loaded rows (name or phone). [_query] is the debounced
  /// text the list filters by; it survives meal chip / tab changes and dies with the screen.
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _searchOpen = false;
  String _query = '';

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _query = text);
    });
    // Rebuild now so the clear (x) button follows the text.
    setState(() {});
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  void _toggleSearch() {
    _searchDebounce?.cancel();
    setState(() {
      if (_searchOpen) {
        _searchController.clear();
        _query = '';
      }
      _searchOpen = !_searchOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations(ref.watch(selectedLanguageProvider));
    final mess = ref.watch(messDetailsFutureProvider);
    final meals = _offeredMeals(mess.valueOrNull?.foodTypes ?? const []);
    final int? filter = _mealChosen
        ? _mealFilter
        : (meals.isEmpty ? null : meals.first.id);
    // The default chip needs the mess meals: wait for them (a failure shows all meals).
    final waitingForMess = !_mealChosen && mess.isLoading;
    final membersAsync = waitingForMess
        ? null
        : ref.watch(membersFutureProvider(filter));
    String? filterName;
    for (final meal in meals) {
      if (meal.id == filter) filterName = _mealLabel(l, meal.name);
    }

    final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MembersHeader(
                l: l,
                onBack: widget.embedded
                    ? null
                    : () {
                        Navigator.pop(context);
                      },
                onSearch: _toggleSearch,
                searchOpen: _searchOpen,
              ),

              if (_searchOpen) ...[
                const SizedBox(height: 8),

                _MembersSearchField(
                  l: l,
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: _clearSearch,
                ),
              ],

              const SizedBox(height: 16),

              if (meals.isNotEmpty) ...[
                _MealFilterRow(
                  l: l,
                  meals: meals,
                  selectedId: filter,
                  onChanged: (id) {
                    setState(() {
                      _mealChosen = true;
                      _mealFilter = id;
                    });
                  },
                ),

                const SizedBox(height: 12),
              ],

              Expanded(
                child: membersAsync == null
                    ? const Center(child: CircularProgressIndicator())
                    : membersAsync.when(
                  loading: () {
                    final old = _lastData;
                    if (old == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    // Keep the old list visible while the chosen meal loads.
                    return Column(
                      children: [
                        const LinearProgressIndicator(minHeight: 3),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _MembersContent(
                            l: l,
                            monthlyMembers: old.monthly,
                            flexibleMembers: old.flexible,
                            selectedTab: _selectedTab,
                            onTabChanged: (index) {
                              setState(() {
                                _selectedTab = index;
                              });
                            },
                            onRefresh: () async {},
                            filterMealName: filterName,
                            query: _query,
                          ),
                        ),
                      ],
                    );
                  },

                  error: (error, stackTrace) {
                    return _MembersErrorState(
                      l: l,
                      message: apiErrorText(error, l),
                      onRetry: () {
                        ref.invalidate(membersFutureProvider(filter));
                      },
                    );
                  },

                  data: (data) {
                    _lastData = data;
                    return _MembersContent(
                      l: l,
                      monthlyMembers: data.monthly,
                      flexibleMembers: data.flexible,
                      selectedTab: _selectedTab,
                      onTabChanged: (index) {
                        setState(() {
                          _selectedTab = index;
                        });
                      },
                      onRefresh: () async {
                        await ref.refresh(membersFutureProvider(filter).future);
                      },
                      filterMealName: filterName,
                      query: _query,
                    );
                  },
                ),
              ),
            ],
          );

    if (widget.embedded) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: content,
        ),
      );
    }

    return AppScaffold(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: SafeArea(child: content),
      ),
    );
  }
}

// ============================================================
// MEMBERS HEADER
// ============================================================

class _MembersHeader extends StatelessWidget {
  const _MembersHeader({
    required this.l,
    required this.onBack,
    required this.onSearch,
    required this.searchOpen,
  });

  final AppLocalizations l;

  /// Opens / closes the search field (closing clears the text).
  final VoidCallback onSearch;
  final bool searchOpen;

  /// Null inside the owner shell: there is no back button on a tab.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            onPressed: onBack,
            tooltip: l.text('common.back'),
            icon: const Icon(Icons.arrow_back_rounded),
          ),

          const SizedBox(width: 4),
        ],

        Text(
          l.text('ownerNav.members'),
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),

        const Spacer(),

        IconButton(
          onPressed: onSearch,
          tooltip: l.text('nav.search'),
          icon: Icon(searchOpen ? Icons.close_rounded : Icons.search_rounded),
        ),
      ],
    );
  }
}

// ============================================================
// SEARCH FIELD AND MATCHING (text only: name or phone)
// ============================================================

class _MembersSearchField extends StatelessWidget {
  const _MembersSearchField({
    required this.l,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final AppLocalizations l;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: l.text('ownerMembers.searchHint'),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                tooltip: l.text('joinMess.clearSearch'),
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }
}

String _digitsOnly(String text) => text.replaceAll(RegExp(r'[^0-9]'), '');

/// True when [member]'s name or phone contains [query] (trimmed, case-insensitive; digits
/// also match a phone written with spaces, dashes or a +). An empty query matches all.
bool _memberMatches(OwnerMemberView member, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final name = (member.name ?? '').toLowerCase();
  if (name.contains(q)) return true;
  final phone = (member.phone ?? '').toLowerCase();
  if (phone.contains(q)) return true;
  final qDigits = _digitsOnly(q);
  return qDigits.isNotEmpty && _digitsOnly(phone).contains(qDigits);
}

// ============================================================
// MEMBERS CONTENT
// ============================================================

class _MembersContent extends StatelessWidget {
  const _MembersContent({
    required this.monthlyMembers,
    required this.flexibleMembers,
    required this.selectedTab,
    required this.onTabChanged,
    required this.onRefresh,
    required this.l,
    this.filterMealName,
    this.query = '',
  });

  final AppLocalizations l;

  /// The meal the list is filtered to; null when it shows all meals.
  final String? filterMealName;

  /// Search text (name or phone); empty = no filter.
  final String query;

  final List<MessMemberOut> monthlyMembers;
  final List<MessFlexibleMemberOut> flexibleMembers;

  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    // One list per person: the monthly and flexible rows merged by customerGroupKey.
    // Tab 0 = All, 1 = Monthly only, 2 = Flexible only.
    var monthlyViews = monthlyMembers.map(OwnerMemberView.monthly).toList();
    var flexibleViews = flexibleMembers.map(OwnerMemberView.flexible).toList();
    final searching = query.trim().isNotEmpty;
    if (searching) {
      // A person is kept (with all their meal rows) when any of their rows matches.
      final matching = <String>{};
      for (final group in groupByCustomer<OwnerMemberView>([
        ...monthlyViews,
        ...flexibleViews,
      ])) {
        if (group.rows.any((row) => _memberMatches(row, query))) {
          matching.add(group.key);
        }
      }
      monthlyViews = monthlyViews
          .where((row) => matching.contains(customerGroupKey(row)))
          .toList();
      flexibleViews = flexibleViews
          .where((row) => matching.contains(customerGroupKey(row)))
          .toList();
    }
    final people = groupByCustomer<OwnerMemberView>([
      ...monthlyViews,
      ...flexibleViews,
    ]);
    final shown = groupByCustomer<OwnerMemberView>([
      if (selectedTab != 2) ...monthlyViews,
      if (selectedTab != 1) ...flexibleViews,
    ]);
    final totalMembers = people.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ============================================================
        // SUMMARY
        // ============================================================
        _MembersSummaryCard(
          l: l,
          monthlyCount: monthlyViews.length,
          flexibleCount: flexibleViews.length,
          totalCount: totalMembers,
        ),

        const SizedBox(height: 16),

        // ============================================================
        // TOP SCROLL BAR / TAB SELECTOR
        // ============================================================
        _MemberTypeSelector(
          l: l,
          selectedIndex: selectedTab,
          allCount: totalMembers,
          monthlyCount: monthlyViews.length,
          flexibleCount: flexibleViews.length,
          onChanged: onTabChanged,
        ),

        const SizedBox(height: 14),

        // ============================================================
        // LIST
        // ============================================================
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: _MembersList(
              groups: shown,
              tab: selectedTab,
              l: l,
              filterMealName: filterMealName,
              query: query,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// MEAL FILTER (chips)
// ============================================================

/// The meals of the mess in the order Breakfast, Lunch, Dinner (a meal with another name
/// comes after them, by id).
List<OwnerMessNamedItem> _offeredMeals(List<OwnerMessNamedItem> foodTypes) {
  int rank(OwnerMessNamedItem meal) {
    return switch (meal.name.trim().toLowerCase()) {
      'breakfast' => 0,
      'lunch' => 1,
      'dinner' => 2,
      _ => 3,
    };
  }

  final sorted = [...foodTypes];
  sorted.sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.id.compareTo(b.id);
  });
  return sorted;
}

/// The meal name in the app language when it is Breakfast, Lunch or Dinner; the server
/// name otherwise.
String _mealLabel(AppLocalizations l, String name) {
  return switch (name.trim().toLowerCase()) {
    'breakfast' => l.text('meal.breakfast'),
    'lunch' => l.text('meal.lunch'),
    'dinner' => l.text('meal.dinner'),
    _ => name,
  };
}

/// One chip per offered meal, then "All meals" (selectedId null).
class _MealFilterRow extends StatelessWidget {
  const _MealFilterRow({
    required this.l,
    required this.meals,
    required this.selectedId,
    required this.onChanged,
  });

  final AppLocalizations l;
  final List<OwnerMessNamedItem> meals;
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final meal in meals) ...[
            ChoiceChip(
              label: Text(_mealLabel(l, meal.name)),
              selected: selectedId == meal.id,
              onSelected: (_) => onChanged(meal.id),
            ),
            const SizedBox(width: 8),
          ],
          ChoiceChip(
            label: Text(l.text('ownerMembers.allMeals')),
            selected: selectedId == null,
            onSelected: (_) => onChanged(null),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUMMARY CARD
// ============================================================

class _MembersSummaryCard extends StatelessWidget {
  const _MembersSummaryCard({
    required this.l,
    required this.monthlyCount,
    required this.flexibleCount,
    required this.totalCount,
  });

  final AppLocalizations l;
  final int monthlyCount;
  final int flexibleCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.people_alt_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.text('ownerMembers.totalMembers'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '$totalCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _SummaryCount(
                label: l.text('ownerMembers.kindMonthly'),
                count: monthlyCount,
              ),

              const SizedBox(height: 6),

              _SummaryCount(
                label: l.text('ownerMembers.kindFlexible'),
                count: flexibleCount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUMMARY COUNT
// ============================================================

class _SummaryCount extends StatelessWidget {
  const _SummaryCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label  $count',
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.9),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ============================================================
// MEMBER TYPE SELECTOR
// ============================================================

class _MemberTypeSelector extends StatelessWidget {
  const _MemberTypeSelector({
    required this.l,
    required this.selectedIndex,
    required this.allCount,
    required this.monthlyCount,
    required this.flexibleCount,
    required this.onChanged,
  });

  final AppLocalizations l;

  final int selectedIndex;

  final int allCount;
  final int monthlyCount;
  final int flexibleCount;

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
            child: _MemberTab(
              label: l.text('ownerGroup.all'),
              count: allCount,
              icon: Icons.people_alt_rounded,
              selected: selectedIndex == 0,
              onTap: () {
                onChanged(0);
              },
            ),
          ),

          const SizedBox(width: 4),

          Expanded(
            child: _MemberTab(
              label: l.text('ownerMembers.kindMonthly'),
              count: monthlyCount,
              icon: Icons.calendar_month_rounded,
              selected: selectedIndex == 1,
              onTap: () {
                onChanged(1);
              },
            ),
          ),

          const SizedBox(width: 4),

          Expanded(
            child: _MemberTab(
              label: l.text('ownerMembers.kindFlexible'),
              count: flexibleCount,
              icon: Icons.event_repeat_rounded,
              selected: selectedIndex == 2,
              onTap: () {
                onChanged(2);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MEMBER TAB
// ============================================================

class _MemberTab extends StatelessWidget {
  const _MemberTab({
    required this.label,
    required this.count,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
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

              const SizedBox(width: 5),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEMBERS LIST (one card per person)
// ============================================================

/// The members of the chosen tab, one card per person. A person with one membership gets
/// the same card as before; a person with several gets one card with a row per meal.
class _MembersList extends StatelessWidget {
  const _MembersList({
    required this.groups,
    required this.tab,
    required this.l,
    this.filterMealName,
    this.query = '',
  });

  final List<CustomerGroup<OwnerMemberView>> groups;

  /// Search text; when set and nothing matches, the "no match" text is shown.
  final String query;

  /// The meal the list is filtered to; null when it shows all meals.
  final String? filterMealName;

  /// 0 = All, 1 = Monthly, 2 = Flexible.
  final int tab;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty && query.trim().isNotEmpty) {
      return _EmptyMembersState(
        icon: Icons.search_off_rounded,
        title: l
            .text('ownerMembers.searchNoMatch')
            .replaceAll('{text}', query.trim()),
        message: '',
      );
    }

    if (groups.isEmpty && filterMealName != null) {
      return _EmptyMembersState(
        icon: Icons.people_outline_rounded,
        title: l
            .text('ownerMembers.emptyForMeal')
            .replaceAll('{meal}', filterMealName!),
        message: l.text('ownerGroup.noMembersMessage'),
      );
    }

    if (groups.isEmpty) {
      return switch (tab) {
        1 => _EmptyMembersState(
          icon: Icons.people_outline_rounded,
          title: l.text('ownerMembers.emptyMonthlyTitle'),
          message: l.text('ownerMembers.emptyMonthlyMessage'),
        ),
        2 => _EmptyMembersState(
          icon: Icons.event_repeat_rounded,
          title: l.text('ownerMembers.emptyFlexibleTitle'),
          message: l.text('ownerMembers.emptyFlexibleMessage'),
        ),
        _ => _EmptyMembersState(
          icon: Icons.people_outline_rounded,
          title: l.text('ownerGroup.noMembersTitle'),
          message: l.text('ownerGroup.noMembersMessage'),
        ),
      };
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: groups.length,
      separatorBuilder: (_, __) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (context, index) {
        final rows = groups[index].rows;
        if (rows.length == 1) {
          return _OwnerMemberCard(member: rows.first, l: l);
        }
        return _OwnerMemberGroupCard(members: rows, l: l);
      },
    );
  }
}

// ============================================================
// MEMBER GROUP CARD (a person with several meal memberships)
// ============================================================

/// Name and phone once, then a row per meal membership (meal, status, coins left, days
/// left). Tapping a meal row opens the member detail screen of that membership.
class _OwnerMemberGroupCard extends StatelessWidget {
  const _OwnerMemberGroupCard({required this.members, required this.l});

  final List<OwnerMemberView> members;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    // The first row that has a name / phone speaks for the person.
    OwnerMemberView first = members.first;
    for (final member in members) {
      if (member.name != null && member.name!.trim().isNotEmpty) {
        first = member;
        break;
      }
    }
    final phone = members
        .map((member) => member.phone)
        .firstWhere((value) => value != null, orElse: () => null);
    final name = first.displayName(l);
    final hasName = first.name != null && first.name!.trim().isNotEmpty;

    return _MemberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MemberAvatar(
                text: hasName ? name.trim().characters.first.toUpperCase() : '#',
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    if (phone != null) ...[
                      const SizedBox(height: 3),

                      Text(
                        phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              Text(
                l
                    .text('ownerGroup.mealsCount')
                    .replaceAll('{n}', '${members.length}'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          for (final member in members) _MealMembershipRow(member: member, l: l),
        ],
      ),
    );
  }
}

class _MealMembershipRow extends StatelessWidget {
  const _MealMembershipRow({required this.member, required this.l});

  final OwnerMemberView member;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final status = member.status;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MemberDetailScreen(member: member),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_safeText(member.mealName)} · ${member.kindLabel(l)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    if (status != null) ...[
                      const SizedBox(width: 8),

                      OwnerMemberStatusPill(status: status, l: l),
                    ],
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _MemberDetail(
                        icon: Icons.monetization_on_rounded,
                        label: l.text('ownerMembers.coinsLeft'),
                        value: _safeText(member.coinsLeft),
                      ),
                    ),

                    Expanded(
                      child: _MemberDetail(
                        icon: Icons.hourglass_bottom_rounded,
                        label: l.text('ownerMembers.daysLeft'),
                        value: _safeText(member.daysLeftText(l)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEMBER CARD (monthly and flexible)
// ============================================================

/// Name (or "Member #id"), phone, status, meal, coins left and days left. Tapping it
/// opens the member detail screen.
class _OwnerMemberCard extends StatelessWidget {
  const _OwnerMemberCard({required this.member, required this.l});

  final OwnerMemberView member;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final status = member.status;
    final name = member.displayName(l);
    final hasName = member.name != null && member.name!.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MemberDetailScreen(member: member),
            ),
          );
        },
        child: _MemberPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _MemberAvatar(
                    text: hasName
                        ? name.trim().characters.first.toUpperCase()
                        : '#',
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        if (member.phone != null) ...[
                          const SizedBox(height: 3),

                          Text(
                            member.phone!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (status != null) ...[
                    const SizedBox(width: 8),

                    OwnerMemberStatusPill(status: status, l: l),
                  ],
                ],
              ),

              const SizedBox(height: 14),

              const Divider(height: 1, color: AppColors.border),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _MemberDetail(
                      icon: Icons.fastfood_rounded,
                      label: l.text('ownerMembers.meal'),
                      value: _safeText(member.mealName),
                    ),
                  ),

                  Expanded(
                    child: _MemberDetail(
                      icon: Icons.monetization_on_rounded,
                      label: l.text('ownerMembers.coinsLeft'),
                      value: _safeText(member.coinsLeft),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _MemberDetail(
                icon: Icons.hourglass_bottom_rounded,
                label: l.text('ownerMembers.daysLeft'),
                value: _safeText(member.daysLeftText(l)),
              ),

              if (member.isCarryForward == true) ...[
                const SizedBox(height: 12),

                _CarryForwardInfo(
                  points: member.carryForwardPoints ?? 0,
                  l: l,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEMBER PANEL
// ============================================================

class _MemberPanel extends StatelessWidget {
  const _MemberPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: child,
    );
  }
}

// ============================================================
// MEMBER AVATAR
// ============================================================

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.text});

  /// The first letter of the member's name, or "#" when there is no name.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEMBER DETAIL
// ============================================================

class _MemberDetail extends StatelessWidget {
  const _MemberDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),

        const SizedBox(width: 7),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================
// CARRY FORWARD INFO
// ============================================================

class _CarryForwardInfo extends StatelessWidget {
  const _CarryForwardInfo({required this.points, required this.l});

  final int points;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.sync_alt_rounded,
            size: 18,
            color: AppColors.primary,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              l
                  .text('ownerMembers.carryForwardStrip')
                  .replaceAll('{n}', '$points'),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyMembersState extends StatelessWidget {
  const _EmptyMembersState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 70),

        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, size: 30, color: AppColors.primary),
          ),
        ),

        const SizedBox(height: 16),

        Center(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),

        const SizedBox(height: 6),

        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// ERROR STATE
// ============================================================

class _MembersErrorState extends StatelessWidget {
  const _MembersErrorState({
    required this.l,
    required this.message,
    required this.onRetry,
  });

  final AppLocalizations l;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.danger,
                size: 30,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              l.text('ownerMembers.loadError'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.text('common.retry')),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// NULL / SAFE TEXT HELPERS
// ============================================================

String _safeText(Object? value) {
  if (value == null) {
    return '-';
  }

  final text = value.toString().trim();

  if (text.isEmpty || text == 'null') {
    return '-';
  }

  return text;
}
