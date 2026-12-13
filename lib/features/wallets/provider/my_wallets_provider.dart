import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallets_api.dart';

/// The "My wallets" list of one kind: the rows, the status chip (null = All) and the
/// paging state. [error] is kept raw; the screen turns it into text.
class MyWalletsState {
  const MyWalletsState({
    this.items = const [],
    this.status = 'active',
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<MyWallet> items;

  /// Query value of the chip; null = All. The list opens on Active.
  final String? status;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final Object? error;
}

class MyWalletsNotifier extends StateNotifier<MyWalletsState> {
  MyWalletsNotifier(this.kind) : super(const MyWalletsState()) {
    reload();
  }

  final RequestKind kind;
  final MyWalletsApiService _api = const MyWalletsApiService();

  // Changes on every reload so a late answer of an older request is dropped.
  int _generation = 0;

  /// First page again (chip change, pull to refresh).
  Future<void> reload() async {
    final generation = ++_generation;
    final status = state.status;
    final keep = state.items;
    state = MyWalletsState(
      items: keep,
      status: status,
      loading: true,
      hasMore: keep.isNotEmpty ? state.hasMore : true,
    );
    try {
      final page = await _api.fetch(kind, status: status);
      if (!mounted || generation != _generation) return;
      state = MyWalletsState(
        items: page,
        status: status,
        loading: false,
        hasMore: page.length >= MyWalletsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = MyWalletsState(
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
    state = MyWalletsState(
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
      state = MyWalletsState(
        items: [...current.items, ...page],
        status: current.status,
        loading: false,
        hasMore: page.length >= MyWalletsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = MyWalletsState(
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
    state = MyWalletsState(status: status);
    reload();
  }
}

final myWalletsProvider = StateNotifierProvider.autoDispose
    .family<MyWalletsNotifier, MyWalletsState, RequestKind>(
      (ref, kind) => MyWalletsNotifier(kind),
    );

/// The scan history of one wallet (paging, newest first). Same shape as the lists above.
class WalletScansState {
  const WalletScansState({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<WalletScan> items;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final Object? error;
}

class WalletScansNotifier extends StateNotifier<WalletScansState> {
  WalletScansNotifier(this.kind, this.walletId)
    : super(const WalletScansState()) {
    reload();
  }

  final RequestKind kind;
  final String walletId;
  final MyWalletsApiService _api = const MyWalletsApiService();
  int _generation = 0;

  Future<void> reload() async {
    final generation = ++_generation;
    final keep = state.items;
    state = WalletScansState(
      items: keep,
      loading: true,
      hasMore: keep.isNotEmpty ? state.hasMore : true,
    );
    try {
      final page = await _api.fetchScans(kind, walletId);
      if (!mounted || generation != _generation) return;
      state = WalletScansState(
        items: page,
        loading: false,
        hasMore: page.length >= MyWalletsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = WalletScansState(
        items: keep,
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
    state = WalletScansState(
      items: current.items,
      loading: false,
      loadingMore: true,
      hasMore: current.hasMore,
    );
    try {
      final page = await _api.fetchScans(
        kind,
        walletId,
        offset: current.items.length,
      );
      if (!mounted || generation != _generation) return;
      state = WalletScansState(
        items: [...current.items, ...page],
        loading: false,
        hasMore: page.length >= MyWalletsApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = WalletScansState(
        items: current.items,
        loading: false,
        hasMore: current.hasMore,
        error: error,
      );
    }
  }
}

/// Key of one wallet: its kind and its id (records compare by value).
typedef WalletKey = (RequestKind, String);

final walletScansProvider = StateNotifierProvider.autoDispose
    .family<WalletScansNotifier, WalletScansState, WalletKey>(
      (ref, key) => WalletScansNotifier(key.$1, key.$2),
    );

const _lookupPageSize = 100;
const _lookupMaxPages = 20;

/// The row of one wallet for the detail screen. The server has no single-wallet read, so
/// the list (no status filter) is read in pages of 100 until the id is found; null when
/// it is not there.
final walletRowProvider = FutureProvider.autoDispose
    .family<MyWallet?, WalletKey>((ref, key) async {
      const api = MyWalletsApiService();
      for (var page = 0; page < _lookupMaxPages; page++) {
        final rows = await api.fetch(
          key.$1,
          limit: _lookupPageSize,
          offset: page * _lookupPageSize,
        );
        for (final row in rows) {
          if (row.walletId == key.$2) return row;
        }
        if (rows.length < _lookupPageSize) break;
      }
      return null;
    });
