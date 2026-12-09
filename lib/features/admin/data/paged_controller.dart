import 'package:flutter/foundation.dart';
import 'package:mess_demo_apk1/core/network/api_error.dart';

/// Loads one page of rows: [offset] rows are skipped, at most [limit] are returned.
typedef PageFetcher<T> = Future<List<T>> Function(int offset, int limit);

/// Reusable paging for the admin lists: first page, load more at the end of the list,
/// refresh, and error / empty states.
///
/// It is a plain `ChangeNotifier` owned by the screen that shows the list, so it is
/// disposed together with the screen and nothing survives a sign-out.
class PagedController<T> extends ChangeNotifier {
  PagedController({required this.fetchPage, this.pageSize = 50});

  final PageFetcher<T> fetchPage;
  final int pageSize;

  List<T> _items = <T>[];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _hasLoaded = false;
  String? _error;
  String? _loadMoreError;
  bool _disposed = false;

  /// Bumped on every refresh so an answer that arrives late is ignored.
  int _generation = 0;

  List<T> get items => _items;

  /// True while the first page (or a refresh) is loading.
  bool get isLoading => _isLoading;

  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  /// True once the first page answered (successfully or not).
  bool get hasLoaded => _hasLoaded;

  /// Error of the first page / refresh; the list is then empty or stale.
  String? get error => _error;

  /// Error of loading more rows; the rows already shown stay.
  String? get loadMoreError => _loadMoreError;

  bool get isEmpty => _hasLoaded && _error == null && _items.isEmpty;

  /// Reloads from the first page. Keeps the old rows on screen while it runs.
  Future<void> refresh() async {
    final generation = ++_generation;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    _notify();

    try {
      final page = await fetchPage(0, pageSize);
      if (_isStale(generation)) return;
      _items = List<T>.of(page);
      _hasMore = page.length >= pageSize;
    } catch (error) {
      if (_isStale(generation)) return;
      _error = _text(error);
      if (!_hasLoaded) {
        _items = <T>[];
      }
      _hasMore = false;
    }
    _hasLoaded = true;
    _isLoading = false;
    _notify();
  }

  /// Loads the next page; ignored while another load runs or when there is no more.
  ///
  /// [fromScroll] is true when reaching the end of the list asked for it: that is
  /// ignored while the last load-more failed (for example 429, too many requests), so
  /// only the 'Try again' button retries.
  Future<void> loadMore({bool fromScroll = false}) async {
    if (_isLoading || _isLoadingMore || !_hasMore || _error != null) {
      return;
    }
    if (fromScroll && _loadMoreError != null) {
      return;
    }
    final generation = _generation;
    _isLoadingMore = true;
    _loadMoreError = null;
    _notify();

    try {
      final page = await fetchPage(_items.length, pageSize);
      if (_isStale(generation)) return;
      _items = [..._items, ...page];
      _hasMore = page.length >= pageSize;
    } catch (error) {
      if (_isStale(generation)) return;
      _loadMoreError = _text(error);
    }
    _isLoadingMore = false;
    _notify();
  }

  bool _isStale(int generation) => _disposed || generation != _generation;

  String _text(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
