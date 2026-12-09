import 'package:flutter/material.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/admin/admin_strings.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_api.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_json.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_mess.dart';
import 'package:mess_demo_apk1/features/admin/data/paged_controller.dart';
import 'package:mess_demo_apk1/features/admin/presentation/mess_detail_screen.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_state_views.dart';
import 'package:mess_demo_apk1/features/admin/presentation/widgets/admin_status_pill.dart';

/// The mess review queue: status chips, a paged list, and the detail screen where an
/// admin verifies or rejects a mess.
class MessesTab extends StatefulWidget {
  const MessesTab({required this.filter, super.key});

  static const String filterPending = 'pending';
  static const String filterVerified = 'verified';
  static const String filterRejected = 'rejected';
  static const String filterAll = 'all';

  /// The selected status chip. The dashboard changes it to open a filtered list.
  final ValueNotifier<String> filter;

  @override
  State<MessesTab> createState() => _MessesTabState();
}

class _MessesTabState extends State<MessesTab> {
  late PagedController<AdminMess> _controller;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = _newController();
    _controller.refresh();
    widget.filter.addListener(_onFilterChanged);
    _scroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(MessesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter) {
      oldWidget.filter.removeListener(_onFilterChanged);
      widget.filter.addListener(_onFilterChanged);
    }
  }

  @override
  void dispose() {
    widget.filter.removeListener(_onFilterChanged);
    _scroll.dispose();
    _controller.dispose();
    super.dispose();
  }

  PagedController<AdminMess> _newController() {
    final status = widget.filter.value;
    return PagedController<AdminMess>(
      fetchPage: (offset, limit) => const AdminMessApi().list(
        status: status == MessesTab.filterAll ? null : status,
        limit: limit,
        offset: offset,
      ),
      pageSize: adminPageSize,
    );
  }

  /// A different chip means a different list: start a fresh one.
  void _onFilterChanged() {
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

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 400) {
      _controller.loadMore(fromScroll: true);
    }
  }

  Future<void> _openDetail(AdminMess mess) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => MessDetailScreen(mess: mess)),
    );
    if (changed == true && mounted) {
      await _controller.refresh();
    }
  }

  String _emptyText(String filter) => switch (filter) {
    MessesTab.filterPending => AdminStrings.noMessesPending,
    MessesTab.filterVerified => AdminStrings.noMessesVerified,
    MessesTab.filterRejected => AdminStrings.noMessesRejected,
    _ => AdminStrings.noMessesAll,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<String>(
          valueListenable: widget.filter,
          builder: (context, selected, _) => _FilterChips(
            selected: selected,
            onSelected: (value) => widget.filter.value = value,
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _buildList(widget.filter.value),
          ),
        ),
      ],
    );
  }

  Widget _buildList(String filter) {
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
              children: [
                const SizedBox(height: 120),
                AdminEmptyView(message: _emptyText(filter)),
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
                final mess = controller.items[index];
                return _MessRow(mess: mess, onTap: () => _openDetail(mess));
              },
            ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    const options = <(String, String)>[
      (MessesTab.filterPending, AdminStrings.filterPending),
      (MessesTab.filterVerified, AdminStrings.filterVerified),
      (MessesTab.filterRejected, AdminStrings.filterRejected),
      (MessesTab.filterAll, AdminStrings.filterAll),
    ];
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          for (final (value, label) in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == value,
                onSelected: (_) => onSelected(value),
                selectedColor: AppColors.primarySoft,
                labelStyle: TextStyle(
                  color: selected == value
                      ? AppColors.primary
                      : AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MessRow extends StatelessWidget {
  const _MessRow({required this.mess, required this.onTap});

  final AdminMess mess;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final owner = [
      if (mess.ownerName != null && mess.ownerName!.trim().isNotEmpty)
        mess.ownerName!.trim(),
      if (mess.ownerEmail != null && mess.ownerEmail!.trim().isNotEmpty)
        '(${mess.ownerEmail!.trim()})',
    ].join(' ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: onTap,
          child: Container(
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
                        mess.name,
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
                    AdminStatusPill(mess.verificationStatus),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  mess.city,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if (owner.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${AdminStrings.by} $owner',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  '${AdminStrings.submitted} ${formatDateTime(mess.createdAt)}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
