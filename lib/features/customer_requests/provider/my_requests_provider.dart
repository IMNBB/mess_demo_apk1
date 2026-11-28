import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/core/masters/masters.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_api.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_response.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_requests_api.dart';

/// The "My requests" list of one kind: the rows, the status chip (null = All) and the
/// paging state. [error] is kept raw; the screen turns it into text.
class MyRequestsState {
  const MyRequestsState({
    this.items = const [],
    this.status,
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<MyRequest> items;
  final String? status;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final Object? error;
}

class MyRequestsNotifier extends StateNotifier<MyRequestsState> {
  MyRequestsNotifier(this.kind) : super(const MyRequestsState()) {
    reload();
  }

  final RequestKind kind;
  final MyRequestsApiService _api = const MyRequestsApiService();

  // Changes on every reload so a late answer of an older request is dropped.
  int _generation = 0;

  /// First page again (chip change, pull to refresh, after a cancel).
  Future<void> reload() async {
    final generation = ++_generation;
    final status = state.status;
    // Rows already on screen stay visible while the first page loads again.
    final keep = state.items;
    state = MyRequestsState(
      items: keep,
      status: status,
      loading: true,
      hasMore: keep.isNotEmpty ? state.hasMore : true,
    );
    try {
      final page = await _api.fetch(kind, status: status);
      if (!mounted || generation != _generation) return;
      state = MyRequestsState(
        items: page,
        status: status,
        loading: false,
        hasMore: page.length >= MyRequestsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = MyRequestsState(
        items: keep,
        status: status,
        loading: false,
        hasMore: keep.isNotEmpty ? state.hasMore : true,
        error: error,
      );
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current.loading || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    state = MyRequestsState(
      items: current.items,
      status: current.status,
      loading: false,
      loadingMore: true,
      hasMore: current.hasMore,
    );
    try {
      final page = await _api.fetch(
        kind,
        status: current.status,
        offset: current.items.length,
      );
      if (!mounted || generation != _generation) return;
      state = MyRequestsState(
        items: [...current.items, ...page],
        status: current.status,
        loading: false,
        hasMore: page.length >= MyRequestsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = MyRequestsState(
        items: current.items,
        status: current.status,
        loading: false,
        hasMore: current.hasMore,
        error: error,
      );
    }
  }

  void selectStatus(String? status) {
    if (state.status == status) return;
    state = MyRequestsState(status: status);
    reload();
  }
}

final myRequestsProvider = StateNotifierProvider.autoDispose
    .family<MyRequestsNotifier, MyRequestsState, RequestKind>(
      (ref, kind) => MyRequestsNotifier(kind),
    );

/// Everything the customer home shows, loaded together: the first page (10) of both
/// request lists, the app-status memberships and the masters (meal names for the wallets).
class CustomerHomeData {
  const CustomerHomeData({
    required this.requests,
    required this.status,
    required this.masters,
  });

  /// Both lists merged, newest first.
  final List<MyRequest> requests;
  final AppStatusResponse status;
  final Masters masters;

  List<ActiveMembership> get memberships => status.activeMemberships;

  /// Live pending requests (the server already reads an overdue one as `expired`).
  List<MyRequest> get pending =>
      requests.where((request) => request.isPending).toList();

  /// The newest 3 rejected or expired requests.
  List<MyRequest> get recentClosed => requests
      .where(
        (request) => request.status == 'rejected' || request.status == 'expired',
      )
      .take(3)
      .toList();
}

const _homePageSize = 10;

/// Auto-disposed: every time the home opens it loads fresh data. Invalidate it after
/// something changed (a request was sent or cancelled).
final customerHomeProvider = FutureProvider.autoDispose<CustomerHomeData>((
  ref,
) async {
  const api = MyRequestsApiService();
  final masters = await ref.watch(mastersProvider.future);
  final results = await Future.wait([
    api.fetch(RequestKind.monthly, limit: _homePageSize),
    api.fetch(RequestKind.flexible, limit: _homePageSize),
    const AppStatusApiService().fetch(),
  ]);
  final merged = [
    ...(results[0] as List<MyRequest>),
    ...(results[1] as List<MyRequest>),
  ]..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
  return CustomerHomeData(
    requests: merged,
    status: results[2] as AppStatusResponse,
    masters: masters,
  );
});
