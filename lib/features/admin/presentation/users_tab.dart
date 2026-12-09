import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_api.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_user.dart';
import 'package:mess_demo_apk1/features/admin/data/paged_controller.dart';
import 'package:mess_demo_apk1/features/admin/presentation/user_detail_screen.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_state_views.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';

/// The users list: a search box (name, email, phone), a paged list, and the detail
/// screen where an admin sees the memberships of one person.
class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  late PagedController<AdminUser> _controller;
  final ScrollController _scroll = ScrollController();
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  static const String _roleOwner = 'mess_owner';
  static const String _roleCustomer = 'customer';

  /// The selected chip. Every request sends it; the default is owners only.
  String _role = _roleOwner;

  @override
  void initState() {
    super.initState();
    _controller = _newController();
    _controller.refresh();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    _controller.dispose();
    super.dispose();
  }

  PagedController<AdminUser> _newController() {
    final query = _query;
    final role = _role;
    return PagedController<AdminUser>(
      fetchPage: (offset, limit) => const AdminUserApi().list(
        search: query,
        role: role,
        limit: limit,
        offset: offset,
      ),
      pageSize: adminPageSize,
    );
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 400) {
      _controller.loadMore(fromScroll: true);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applySearch);
    setState(() {}); // shows or hides the clear button
  }

  void _applySearch() {
    final text = _search.text.trim();
    if (text == _query) return;
    _query = text;
    _restart();
  }

  void _selectRole(String role) {
    if (role == _role) return;
    _role = role;
    _restart();
  }

  /// Starts a fresh list (paging reset) with the current role and search.
  void _restart() {
    final old = _controller;
    setState(() {
      _controller = _newController();
    });
    _controller.refresh();
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
    // Dispose after the frame so the list that is still on screen can finish building.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _clearSearch() {
    _search.clear();
    _debounce?.cancel();
    _applySearch();
    setState(() {});
  }

  Future<void> _openDetail(AdminUser user) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
    );
    // The detail may have blocked or unblocked the account: show the current state.
    if (mounted) {
      await _controller.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              for (final (value, label) in const <(String, String)>[
                (_roleOwner, AdminStrings.filterOwners),
                (_roleCustomer, AdminStrings.filterCustomers),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _role == value,
                    onSelected: (_) => _selectRole(value),
                    selectedColor: AppColors.primarySoft,
                    labelStyle: TextStyle(
                      color: _role == value
                          ? AppColors.primary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) {
              _debounce?.cancel();
              _applySearch();
            },
            decoration: InputDecoration(
              hintText: AdminStrings.searchUsersHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: AdminStrings.clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _clearSearch,
                    ),
            ),
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _buildList(),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    final controller = _controller;

    if (!controller.hasLoaded && controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.error != null && controller.items.isEmpty) {
      return AdminErrorView(
        message: controller.error!,
        onRetry: controller.refresh,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: controller.isEmpty
          ? ListView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                AdminEmptyView(message: AdminStrings.noUsers),
              ],
            )
          : ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: controller.items.length + 1,
              itemBuilder: (context, index) {
                if (index == controller.items.length) {
                  return AdminLoadMoreFooter(
                    isLoading: controller.isLoadingMore,
                    error: controller.loadMoreError,
                    onRetry: controller.loadMore,
                  );
                }
                final user = controller.items[index];
                return _UserRow(user: user, onTap: () => _openDetail(user));
              },
            ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.user, required this.onTap});

  final AdminUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = user.fullName.isEmpty ? user.email : user.fullName;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (user.isLocked) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: const Text(
                          AdminStrings.blockedPill,
                          style: TextStyle(
                            color: AppColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      humanize(user.role),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if ((user.phoneNumber ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.phoneNumber!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
