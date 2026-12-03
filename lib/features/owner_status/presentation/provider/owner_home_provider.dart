import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_request_api.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/get_monthly_mess_joining_request_api.dart';
import 'package:mess_demo_apk1/features/owner_status/data/scan_summary_api.dart';

/// Today's per-meal scans and active members of the owner's mess (owner Home).
final ownerScanSummaryProvider = FutureProvider<ScanSummary>((ref) {
  return const ScanSummaryApi().getTodaySummary();
});

// The largest page the owner request lists accept (limit 1 to 100).
const _requestPageSize = 100;

/// Loads every page of one request list (pages of [_requestPageSize] until a page has
/// fewer rows) and counts the rows whose status is `pending`.
Future<int> _countPending<T>(
  Future<List<T>> Function(int offset) fetchPage,
  String Function(T row) statusOf,
) async {
  var count = 0;
  var offset = 0;
  while (true) {
    final page = await fetchPage(offset);
    count += page
        .where((row) => statusOf(row).toLowerCase() == 'pending')
        .length;
    if (page.length < _requestPageSize) {
      return count;
    }
    offset += page.length;
  }
}

/// Number of live pending joining requests (monthly + flexible) of the owner's mess, from
/// the same owner request lists the Requests tab uses (`status=pending`; a pending request
/// past its expiry is already left out by the server).
final ownerPendingRequestCountProvider = FutureProvider<int>((ref) async {
  const monthlyApi = MonthlyRequestOwnerApiService();
  const flexibleApi = FlexibleRequestOwnerApiService();

  final counts = await Future.wait([
    _countPending(
      (offset) => monthlyApi.getMonthlyRequests(
        status: 'pending',
        limit: _requestPageSize,
        offset: offset,
      ),
      (row) => row.status,
    ),
    _countPending(
      (offset) => flexibleApi.getFlexibleRequests(
        status: 'pending',
        limit: _requestPageSize,
        offset: offset,
      ),
      (row) => row.status,
    ),
  ]);
  return counts[0] + counts[1];
});
