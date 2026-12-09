import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/owner_status/data/scan_summary_api.dart';
import 'package:mess_demo_apk1/features/owner_transactions/data/owner_transactions_api.dart';

const ownerTxPageSize = 20;

/// The current time in India (UTC+05:30, no daylight saving), whatever the phone's time
/// zone is. Only its year, month, day, hour and minute are meaningful.
DateTime istNow() =>
    DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));

/// `YYYY-MM-DD` of the IST day [daysAgo] days before today (0 = today, 1 = yesterday).
String istDay({int daysAgo = 0}) {
  final now = istNow();
  return formatDay(DateTime.utc(now.year, now.month, now.day - daysAgo));
}

/// `YYYY-MM-DD` of the year, month and day of [day] (no time zone conversion).
String formatDay(DateTime day) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${day.year.toString().padLeft(4, '0')}-${two(day.month)}-${two(day.day)}';
}

/// Parses a `YYYY-MM-DD` day to a plain date (midnight); null when unreadable.
DateTime? parseDay(String day) {
  final parts = day.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

/// The chosen IST day of the Coin transactions screen (`YYYY-MM-DD`); starts at today.
final ownerTxDateProvider = StateProvider.autoDispose<String>((ref) => istDay());

/// The summary (scans per meal and in total) of one IST day.
final ownerTxSummaryProvider = FutureProvider.autoDispose
    .family<ScanSummary, String>((ref, date) {
      return const OwnerTransactionsApi().getSummary(date);
    });

/// One paged list: the rows loaded so far, whether more may exist, and the error of the
/// last load (kept as the object so the screen can word it in the user's language).
class TxPage<T> {
  const TxPage({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<T> items;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final Object? error;

  TxPage<T> copyWith({
    List<T>? items,
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    Object? error,
    bool clearError = false,
  }) {
    return TxPage<T>(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Loads a day's list page by page (20 rows). The family argument is the IST day. A late
/// answer of an older load is dropped ([_generation]).
abstract class _TxPager<T> extends AutoDisposeFamilyNotifier<TxPage<T>, String> {
  int _generation = 0;

  Future<List<T>> fetch(String date, int offset);

  @override
  TxPage<T> build(String arg) {
    Future.microtask(reload);
    return const TxPage();
  }

  /// First page again (open, pull to refresh, Retry).
  Future<void> reload() async {
    final generation = ++_generation;
    state = TxPage<T>(items: const [], loading: true);
    try {
      final page = await fetch(arg, 0);
      if (generation != _generation) return;
      state = TxPage<T>(
        items: page,
        loading: false,
        hasMore: page.length >= ownerTxPageSize,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = TxPage<T>(items: const [], loading: false, error: error);
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current.loading || current.loadingMore || !current.hasMore) return;
    final generation = _generation;
    state = current.copyWith(loadingMore: true, clearError: true);
    try {
      final page = await fetch(arg, current.items.length);
      if (generation != _generation) return;
      state = TxPage<T>(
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

class OwnerScansNotifier extends _TxPager<OwnerScan> {
  @override
  Future<List<OwnerScan>> fetch(String date, int offset) {
    return const OwnerTransactionsApi().getScans(
      date: date,
      limit: ownerTxPageSize,
      offset: offset,
    );
  }
}

class OwnerFailedScansNotifier extends _TxPager<OwnerFailedScan> {
  @override
  Future<List<OwnerFailedScan>> fetch(String date, int offset) {
    return const OwnerTransactionsApi().getFailedScans(
      date: date,
      limit: ownerTxPageSize,
      offset: offset,
    );
  }
}

final ownerScansProvider = NotifierProvider.autoDispose
    .family<OwnerScansNotifier, TxPage<OwnerScan>, String>(
      OwnerScansNotifier.new,
    );

final ownerFailedScansProvider = NotifierProvider.autoDispose
    .family<OwnerFailedScansNotifier, TxPage<OwnerFailedScan>, String>(
      OwnerFailedScansNotifier.new,
    );
