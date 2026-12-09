import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/localization/app_localizations.dart';
import 'package:mess_demo_apk1/core/localization/localization_controller.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';
import 'package:mess_demo_apk1/core/network/api_error_text.dart';
import 'package:mess_demo_apk1/core/theme/app_colors.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/PendingRequestCard.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/grouped_request_card.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/owner_request_row.dart';
import 'package:mess_demo_apk1/features/owner_grouping/customer_group_key.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/RequestUserResponse.dart';

/// One status chip: the label and the `status` query value (null = All, no filter).
const _statusFilters = <(String, String?)>[
  ('Pending', 'pending'),
  ('Approved', 'approved'),
  ('Rejected', 'rejected'),
  ('Expired', 'expired'),
  ('All', null),
];

const _pageSize = 20;

/// The paged list of one package tab: the rows, the chosen status chip and the paging
/// state. [generation] changes on every reload so a late answer of an older request is
/// dropped.
class _Pager<T> {
  _Pager(this.fetch);

  final Future<List<T>> Function(String? status, int offset) fetch;

  String? status = 'pending';
  final List<T> items = [];
  bool loading = true;
  bool loadingMore = false;
  bool hasMore = true;
  String? error;
  int generation = 0;
}

class PackageTypeSelector extends ConsumerStatefulWidget {
  /// [messId] is not needed by the list calls any more (the mess comes from the token); it
  /// stays so the existing call sites keep working.
  const PackageTypeSelector({
    super.key,
    this.messId = 0,
    this.embedded = false,
  });

  final int messId;

  /// True when shown as the Requests tab of the owner shell (own title row instead of an
  /// AppBar, no own Scaffold).
  final bool embedded;

  @override
  ConsumerState<PackageTypeSelector> createState() =>
      _PackageTypeSelectorState();
}

/// Thrown by Deny all when some meals were refused: carries the per-meal result text, which
/// the Deny dialog hands back to the screen as the message to show.
class _BulkDecisionResult implements Exception {
  const _BulkDecisionResult(this.text);

  final String text;
}

class _PackageTypeSelectorState extends ConsumerState<PackageTypeSelector> {
  int _selectedIndex = 0;

  late final _Pager<MonthlyRequestOwnerResponse> _monthly = _Pager(
    (status, offset) => const MonthlyRequestOwnerApiService().getMonthlyRequests(
      status: status,
      limit: _pageSize,
      offset: offset,
    ),
  );
  late final _Pager<FlexibleRequestOwnerResponse> _flexible = _Pager(
    (status, offset) =>
        const FlexibleRequestOwnerApiService().getFlexibleRequests(
          status: status,
          limit: _pageSize,
          offset: offset,
        ),
  );

  // Requests being approved/rejected right now (a second tap is ignored).
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _reload(_monthly);
    _reload(_flexible);
  }

  AppLocalizations get _l =>
      AppLocalizations(ref.read(selectedLanguageProvider));

  /// First page again (chip change, pull to refresh, after a decision).
  Future<void> _reload<T>(_Pager<T> pager) async {
    final generation = ++pager.generation;
    setState(() {
      pager.loading = true;
      pager.loadingMore = false;
      pager.error = null;
      pager.items.clear();
      pager.hasMore = true;
    });
    try {
      final page = await pager.fetch(pager.status, 0);
      if (!mounted || generation != pager.generation) return;
      setState(() {
        pager.items.addAll(page);
        pager.hasMore = page.length >= _pageSize;
        pager.loading = false;
      });
    } catch (error) {
      if (!mounted || generation != pager.generation) return;
      setState(() {
        pager.error = apiErrorText(error, _l);
        pager.loading = false;
      });
    }
  }

  Future<void> _loadMore<T>(_Pager<T> pager) async {
    if (pager.loading || pager.loadingMore || !pager.hasMore) return;
    final generation = pager.generation;
    setState(() {
      pager.loadingMore = true;
      pager.error = null;
    });
    try {
      final page = await pager.fetch(pager.status, pager.items.length);
      if (!mounted || generation != pager.generation) return;
      setState(() {
        pager.items.addAll(page);
        pager.hasMore = page.length >= _pageSize;
        pager.loadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != pager.generation) return;
      setState(() {
        pager.error = apiErrorText(error, _l);
        pager.loadingMore = false;
      });
    }
  }

  void _selectStatus<T>(_Pager<T> pager, String? status) {
    if (pager.status == status) return;
    pager.status = status;
    _reload(pager);
  }

  /// Sends the decision. Approve sends no reason; reject sends the reason.
  Future<void> _send({
    required bool monthly,
    required int requestId,
    required bool approve,
    String? reason,
  }) async {
    final key = '${monthly ? 'm' : 'f'}$requestId';
    if (!_busy.add(key)) {
      return;
    }
    try {
      if (monthly) {
        await const MonthlyRequestOwnerApiService().decideRequest(
          requestId,
          approve: approve,
          rejectionReason: reason,
        );
      } else {
        await const FlexibleRequestOwnerApiService().decideRequest(
          requestId,
          approve: approve,
          rejectionReason: reason,
        );
      }
    } finally {
      _busy.remove(key);
    }
  }

  void _afterDecision({required bool monthly, required String message}) {
    if (!mounted) {
      return;
    }
    // Reload either way: a 409/410 means the request is no longer pending.
    _reload(monthly ? _monthly : _flexible);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Sends one Allow and returns whether it worked with the message to show (shared by Allow
  /// and Allow all).
  Future<(bool, String)> _tryAllow({
    required bool monthly,
    required int requestId,
  }) async {
    try {
      await _send(monthly: monthly, requestId: requestId, approve: true);
      return (true, 'Request approved');
    } catch (e) {
      return (false, e is ApiException ? apiErrorText(e, _l) : e.toString());
    }
  }

  Future<void> _allow({required bool monthly, required int requestId}) async {
    final result = await _tryAllow(monthly: monthly, requestId: requestId);
    _afterDecision(monthly: monthly, message: result.$2);
  }

  // ------------------------------------------------------------
  // Grouped card (a customer with two or more pending requests)
  // ------------------------------------------------------------

  // Customers (group keys) whose Allow all / Deny all is running.
  final Set<String> _groupBusy = {};

  String _mealLabel(OwnerRequestRow row) =>
      row.mealName ?? _l.text('ownerMembers.meal');

  /// Allow all: one Allow after the other (the same call and messages as a single Allow).
  /// A failure on one meal does not stop the others; the result is shown per meal.
  Future<void> _allowAll(String groupKey, List<OwnerRequestRow> rows) async {
    if (!_groupBusy.add(groupKey)) return;
    setState(() {});
    final lines = <String>[];
    try {
      for (final row in rows) {
        final result = await _tryAllow(
          monthly: row.monthly,
          requestId: row.requestId,
        );
        lines.add(
          result.$1
              ? _l
                    .text('ownerGroup.resultApproved')
                    .replaceAll('{meal}', _mealLabel(row))
              : _l
                    .text('ownerGroup.resultFailed')
                    .replaceAll('{meal}', _mealLabel(row))
                    .replaceAll('{error}', result.$2),
        );
      }
    } finally {
      _groupBusy.remove(groupKey);
    }
    if (!mounted) return;
    // Reload either way: a failed meal may no longer be pending.
    _reload(rows.first.monthly ? _monthly : _flexible);
    await _showResult(lines);
  }

  Future<void> _showResult(List<String> lines) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l.text('ownerGroup.resultTitle')),
        content: SingleChildScrollView(child: Text(lines.join('\n'))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_l.text('ownerGroup.ok')),
          ),
        ],
      ),
    );
  }

  /// Deny all: the existing Deny dialog asks for ONE reason, which is sent for every meal of
  /// the card, one after the other. If the very first meal is refused with a 422 (bad
  /// reason) nothing was sent and the dialog shows it under the box; any other failure does
  /// not stop the rest and the result is shown per meal.
  Future<void> _denyAll(String groupKey, List<OwnerRequestRow> rows) async {
    if (_groupBusy.contains(groupKey)) return;
    final outcome = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DenyDialog(
        send: (reason) async {
          if (!_groupBusy.add(groupKey)) return;
          if (mounted) setState(() {});
          final lines = <String>[];
          var failed = false;
          try {
            for (var i = 0; i < rows.length; i++) {
              final row = rows[i];
              try {
                await _send(
                  monthly: row.monthly,
                  requestId: row.requestId,
                  approve: false,
                  reason: reason,
                );
                lines.add(
                  _l
                      .text('ownerGroup.resultDenied')
                      .replaceAll('{meal}', _mealLabel(row)),
                );
              } catch (e) {
                if (i == 0 && e is ApiException && e.statusCode == 422) {
                  rethrow;
                }
                failed = true;
                lines.add(
                  _l
                      .text('ownerGroup.resultFailed')
                      .replaceAll('{meal}', _mealLabel(row))
                      .replaceAll('{error}', apiErrorText(e, _l)),
                );
              }
            }
          } finally {
            _groupBusy.remove(groupKey);
            if (mounted) setState(() {});
          }
          if (failed) throw _BulkDecisionResult(lines.join('\n'));
        },
        errorText: (error) => error is _BulkDecisionResult
            ? error.text
            : apiErrorText(error, _l),
      ),
    );
    if (outcome == null) return;
    _afterDecision(monthly: rows.first.monthly, message: outcome);
  }

  /// The cards of one tab. Pending rows of the same customer ([customerGroupKey]) become one
  /// grouped card; a customer with one pending row, and every row that is not pending,
  /// keeps the single card shown before grouping. [toRow] makes the common row,
  /// [single] builds the single card from the original response.
  List<Widget> _cards<T>(
    List<T> items,
    OwnerRequestRow Function(T item) toRow,
    Widget Function(T item) single,
  ) {
    final rows = [for (final item in items) toRow(item)];
    final pending = groupByCustomer(
      rows.where((row) => row.status == 'pending'),
    );
    final done = <String>{};
    final cards = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final row = rows[i];
      if (row.status != 'pending') {
        cards.add(single(items[i]));
        continue;
      }
      final key = customerGroupKey(row);
      if (!done.add(key)) continue; // shown with the first row of this customer
      final group = pending.firstWhere((g) => g.key == key);
      if (group.rows.length == 1) {
        cards.add(single(items[i]));
      } else {
        cards.add(
          GroupedRequestCard(
            l: _l,
            rows: group.rows,
            expiryText: (r) => _l
                .text('ownerGroup.expires')
                .replaceAll('{time}', _formatTime(r.expiresAt)),
            isBusy: _groupBusy.contains(key),
            onAllow: (r) => _allow(monthly: r.monthly, requestId: r.requestId),
            onDeny: (r) => _deny(monthly: r.monthly, requestId: r.requestId),
            onAllowAll: () => _allowAll(key, group.rows),
            onDenyAll: () => _denyAll(key, group.rows),
          ),
        );
      }
    }
    return cards;
  }

  Future<void> _deny({required bool monthly, required int requestId}) async {
    if (_busy.contains('${monthly ? 'm' : 'f'}$requestId')) {
      return;
    }
    // null = cancelled, otherwise the message to show after the decision.
    final outcome = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DenyDialog(
        send: (reason) => _send(
          monthly: monthly,
          requestId: requestId,
          approve: false,
          reason: reason,
        ),
        errorText: (error) => apiErrorText(error, _l),
      ),
    );
    if (outcome == null) {
      return;
    }
    _afterDecision(monthly: monthly, message: outcome);
  }

  String _formatTime(DateTime time) {
    final t = time.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
  }

  List<String> _userDetails({
    required RequestUserResponse? user,
    required DateTime requestedAt,
    required DateTime expiresAt,
    required String status,
  }) {
    return [
      if (user?.phone != null) 'Phone: ${user!.phone}',
      if (user?.hometown != null) 'Hometown: ${user!.hometown}',
      'Requested: ${_formatTime(requestedAt)}',
      if (status == 'pending') 'Expires: ${_formatTime(expiresAt)}',
    ];
  }

  Widget _statusChips<T>(_Pager<T> pager) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in _statusFilters) ...[
            ChoiceChip(
              label: Text(filter.$1),
              selected: pager.status == filter.$2,
              onSelected: (_) => _selectStatus(pager, filter.$2),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  /// The list of one tab: loading, error, empty, the cards and a Load more button.
  Widget _buildList<T>(
    _Pager<T> pager,
    String emptyText,
    List<Widget> Function(List<T> items) cards,
  ) {
    final Widget content;
    if (pager.loading) {
      content = ListView(
        children: const [
          SizedBox(height: 60),
          Center(child: CircularProgressIndicator()),
        ],
      );
    } else if (pager.error != null && pager.items.isEmpty) {
      content = ListView(
        children: [
          const SizedBox(height: 40),
          Text(pager.error!, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => _reload(pager),
            child: const Text('Retry'),
          ),
        ],
      );
    } else if (pager.items.isEmpty) {
      content = ListView(
        children: [
          const SizedBox(height: 40),
          Center(child: Text(emptyText)),
        ],
      );
    } else {
      content = ListView(
        children: [
          ...cards(pager.items),
          if (pager.error != null)
            Text(pager.error!, textAlign: TextAlign.center),
          if (pager.hasMore)
            Center(
              child: pager.loadingMore
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton(
                      onPressed: () => _loadMore(pager),
                      child: const Text('Load more'),
                    ),
            ),
        ],
      );
    }
    return RefreshIndicator(onRefresh: () => _reload(pager), child: content);
  }

  @override
  Widget build(BuildContext context) {
    final monthlyTab = _selectedIndex == 0;

    final body = Padding(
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

            const SizedBox(height: 14),

            if (monthlyTab) _statusChips(_monthly) else _statusChips(_flexible),

            const SizedBox(height: 14),

            Expanded(
              child: monthlyTab
                  ? _buildList<MonthlyRequestOwnerResponse>(
                      _monthly,
                      'No monthly requests found.',
                      (items) => _cards<MonthlyRequestOwnerResponse>(
                      items,
                      OwnerRequestRow.monthly,
                      (request) => PendingRequestCard(
                        userName: request.user?.fullName ?? 'Unknown user',
                        status: request.status,
                        userDetails: _userDetails(
                          user: request.user,
                          requestedAt: request.requestedAt,
                          expiresAt: request.expiresAt,
                          status: request.status,
                        ),
                        rejectionReason: request.status == 'rejected'
                            ? request.rejectionReason
                            : null,
                        requestedServices: _monthlyRequestedServices(request),
                        onAllow: () =>
                            _allow(monthly: true, requestId: request.requestId),
                        onDeny: () =>
                            _deny(monthly: true, requestId: request.requestId),
                      ),
                      ),
                    )
                  : _buildList<FlexibleRequestOwnerResponse>(
                      _flexible,
                      'No flexible requests found.',
                      (items) => _cards<FlexibleRequestOwnerResponse>(
                      items,
                      OwnerRequestRow.flexible,
                      (request) => PendingRequestCard(
                        userName: request.user?.fullName ?? 'Unknown user',
                        status: request.status,
                        userDetails: _userDetails(
                          user: request.user,
                          requestedAt: request.requestedAt,
                          expiresAt: request.expiresAt,
                          status: request.status,
                        ),
                        rejectionReason: request.status == 'rejected'
                            ? request.rejectionReason
                            : null,
                        requestedServices: _flexibleRequestedServices(request),
                        onAllow: () => _allow(
                          monthly: false,
                          requestId: request.requestId,
                        ),
                        onDeny: () => _deny(
                          monthly: false,
                          requestId: request.requestId,
                        ),
                      ),
                      ),
                    ),
            ),
          ],
        ),
      );

    if (widget.embedded) {
      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                _l.text('ownerNav.requests'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Requests')),
      body: body,
    );
  }

  List<String> _monthlyRequestedServices(MonthlyRequestOwnerResponse request) {
    final foodTypes = request.foodTypes
        .map((item) => item.foodTypeName)
        .whereType<String>()
        .join(request.meals.isCombo ? ' + ' : ', ');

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
// DENY DIALOG
// ============================================================

/// Asks for the rejection reason (3 to 500 characters after trimming). It sends the
/// decision itself: a 422 about the reason is shown under the box, any other failure closes
/// the dialog with the message (the list then reloads).
class _DenyDialog extends StatefulWidget {
  const _DenyDialog({required this.send, required this.errorText});

  final Future<void> Function(String reason) send;
  final String Function(Object error) errorText;

  @override
  State<_DenyDialog> createState() => _DenyDialogState();
}

class _DenyDialogState extends State<_DenyDialog> {
  static const _min = 3;
  static const _max = 500;

  final _controller = TextEditingController();
  bool _sending = false;
  String? _serverError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid {
    final length = _controller.text.trim().length;
    return length >= _min && length <= _max;
  }

  Future<void> _submit() async {
    if (_sending || !_valid) return;
    setState(() {
      _sending = true;
      _serverError = null;
    });
    try {
      await widget.send(_controller.text.trim());
      if (mounted) Navigator.of(context).pop('Request rejected');
    } catch (error) {
      if (!mounted) return;
      if (error is ApiException && error.statusCode == 422) {
        // The 422 names the reason: shown under the box.
        setState(() {
          _serverError = widget.errorText(error);
          _sending = false;
        });
      } else {
        Navigator.of(context).pop(widget.errorText(error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Deny request'),
      content: TextField(
        controller: _controller,
        enabled: !_sending,
        maxLines: 4,
        minLines: 3,
        maxLength: _max,
        onChanged: (_) => setState(() => _serverError = null),
        decoration: InputDecoration(
          labelText: 'Reason ($_min-$_max characters)',
          errorText: _serverError,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: (_valid && !_sending) ? _submit : null,
          child: _sending
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Deny'),
        ),
      ],
    );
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
