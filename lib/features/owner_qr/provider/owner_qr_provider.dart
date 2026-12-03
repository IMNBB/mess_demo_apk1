import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/owner_qr/data/owner_qr.dart';
import 'package:mess_demo_apk1/features/owner_qr/data/owner_qr_api.dart';

/// The active QR of the mess. The screen reads it with `GET /qr/my-mess` (never creates).
/// [qr] is null when the mess has none (first time, or after a revoke): the screen then
/// offers 'Create your QR', which calls `POST /qr/my-mess`. [error] is raw.
class OwnerQrState {
  const OwnerQrState({
    this.qr,
    this.loading = true,
    this.busy = false,
    this.error,
  });

  final OwnerQr? qr;

  /// First load or refresh in progress.
  final bool loading;

  /// A New QR or Revoke call is running.
  final bool busy;
  final Object? error;
}

class OwnerQrNotifier extends StateNotifier<OwnerQrState> {
  OwnerQrNotifier(this._onChanged) : super(const OwnerQrState()) {
    load();
  }

  final void Function() _onChanged;
  final OwnerQrApiService _api = const OwnerQrApiService();

  /// Opens the screen and pull to refresh: reads the active QR. No QR (404) is not an
  /// error: [qr] is null and the screen shows 'Create your QR'.
  Future<void> load() async {
    final keep = state.qr;
    state = OwnerQrState(qr: keep, loading: true);
    try {
      final qr = await _api.current();
      if (!mounted) return;
      state = OwnerQrState(qr: qr, loading: false);
    } catch (error) {
      if (!mounted) return;
      state = OwnerQrState(qr: keep, loading: false, error: error);
    }
  }

  /// The 'Create your QR' button: the only call that makes a QR from nothing.
  Future<bool> create() async {
    state = const OwnerQrState(loading: false, busy: true);
    try {
      final qr = await _api.create();
      if (!mounted) return true;
      state = OwnerQrState(qr: qr, loading: false);
      _onChanged();
      return true;
    } catch (error) {
      if (!mounted) return false;
      state = OwnerQrState(loading: false, error: error);
      return false;
    }
  }

  /// New QR: the old one stops working. Returns true on success.
  Future<bool> renew() async {
    state = OwnerQrState(qr: state.qr, loading: false, busy: true);
    try {
      final qr = await _api.renew();
      if (!mounted) return true;
      state = OwnerQrState(qr: qr, loading: false);
      _onChanged();
      return true;
    } catch (error) {
      if (!mounted) return false;
      state = OwnerQrState(qr: state.qr, loading: false, error: error);
      return false;
    }
  }

  /// Revokes the active QR; the mess then has none until 'Create your QR'.
  Future<bool> revoke(String? reason) async {
    final current = state.qr;
    if (current == null) return false;
    state = OwnerQrState(qr: current, loading: false, busy: true);
    try {
      await _api.revoke(current.qrId, reason: reason);
      if (!mounted) return true;
      state = const OwnerQrState(loading: false);
      _onChanged();
      return true;
    } catch (error) {
      if (!mounted) return false;
      state = OwnerQrState(qr: current, loading: false, error: error);
      return false;
    }
  }
}

final ownerQrProvider =
    StateNotifierProvider.autoDispose<OwnerQrNotifier, OwnerQrState>((ref) {
      // After any change the history list is read again.
      return OwnerQrNotifier(() => ref.invalidate(ownerQrHistoryProvider));
    });

/// The QR history (paging, newest first).
class OwnerQrHistoryState {
  const OwnerQrHistoryState({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<OwnerQrHistoryItem> items;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final Object? error;
}

class OwnerQrHistoryNotifier extends StateNotifier<OwnerQrHistoryState> {
  OwnerQrHistoryNotifier() : super(const OwnerQrHistoryState()) {
    reload();
  }

  final OwnerQrApiService _api = const OwnerQrApiService();
  int _generation = 0;

  Future<void> reload() async {
    final generation = ++_generation;
    final keep = state.items;
    state = OwnerQrHistoryState(
      items: keep,
      loading: true,
      hasMore: keep.isNotEmpty ? state.hasMore : true,
    );
    try {
      final page = await _api.history();
      if (!mounted || generation != _generation) return;
      state = OwnerQrHistoryState(
        items: page,
        loading: false,
        hasMore: page.length >= OwnerQrApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = OwnerQrHistoryState(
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
    state = OwnerQrHistoryState(
      items: current.items,
      loading: false,
      loadingMore: true,
      hasMore: current.hasMore,
    );
    try {
      final page = await _api.history(offset: current.items.length);
      if (!mounted || generation != _generation) return;
      state = OwnerQrHistoryState(
        items: [...current.items, ...page],
        loading: false,
        hasMore: page.length >= OwnerQrApiService.pageSize,
      );
    } catch (error) {
      if (!mounted || generation != _generation) return;
      state = OwnerQrHistoryState(
        items: current.items,
        loading: false,
        hasMore: current.hasMore,
        error: error,
      );
    }
  }
}

final ownerQrHistoryProvider =
    StateNotifierProvider.autoDispose<
      OwnerQrHistoryNotifier,
      OwnerQrHistoryState
    >((ref) => OwnerQrHistoryNotifier());
