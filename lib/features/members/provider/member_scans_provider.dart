import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/members/data/member_scans_api.dart';
import 'package:mess_demo_apk1/features/owner_transactions/provider/owner_transactions_provider.dart'
    show TxPage, ownerTxPageSize;

/// Which member and which day (null = all days) the history shows.
class MemberScansKey {
  const MemberScansKey({
    required this.isMonthly,
    required this.memberId,
    this.date,
  });

  final bool isMonthly;
  final String memberId;

  /// An IST day `YYYY-MM-DD`; null = every day.
  final String? date;

  @override
  bool operator ==(Object other) =>
      other is MemberScansKey &&
      other.isMonthly == isMonthly &&
      other.memberId == memberId &&
      other.date == date;

  @override
  int get hashCode => Object.hash(isMonthly, memberId, date);
}

/// Loads a member's scans page by page (20 rows, newest first). A late answer of an
/// older load is dropped.
class MemberScansNotifier
    extends AutoDisposeFamilyNotifier<TxPage<MemberScan>, MemberScansKey> {
  int _generation = 0;

  Future<List<MemberScan>> _fetch(int offset) {
    return const MemberScansApi().getScans(
      isMonthly: arg.isMonthly,
      memberId: arg.memberId,
      date: arg.date,
      limit: ownerTxPageSize,
      offset: offset,
    );
  }

  @override
  TxPage<MemberScan> build(MemberScansKey arg) {
    Future.microtask(reload);
    return const TxPage();
  }

  /// First page again (open, Retry).
  Future<void> reload() async {
    final generation = ++_generation;
    state = const TxPage<MemberScan>(loading: true);
    try {
      final page = await _fetch(0);
      if (generation != _generation) return;
      state = TxPage<MemberScan>(
        items: page,
        loading: false,
        hasMore: page.length >= ownerTxPageSize,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = TxPage<MemberScan>(loading: false, error: error);
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current.loading || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    state = current.copyWith(loadingMore: true, clearError: true);
    try {
      final page = await _fetch(current.items.length);
      if (generation != _generation) return;
      state = TxPage<MemberScan>(
        items: [...current.items, ...page],
        loading: false,
        hasMore: page.length >= ownerTxPageSize,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = current.copyWith(loadingMore: false, error: error);
    }
  }
}

final memberScansProvider = NotifierProvider.autoDispose
    .family<MemberScansNotifier, TxPage<MemberScan>, MemberScansKey>(
      MemberScansNotifier.new,
    );
