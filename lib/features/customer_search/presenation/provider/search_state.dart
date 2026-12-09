import 'package:mess_demo_apk1/features/customer_search/data/messOut.dart';

// class SearchState {
//   const SearchState({
//     this.searchQuery,
//     this.foodVegNonVeg = const [],
//     this.packageType = const [],
//     this.serviceType = const [],
//     this.city,
//     this.isLoading = false,
//     this.results = const [],
//     this.error,
//   });

//   final String? searchQuery;

//   // Multi-select filters. Empty list = no filter applied.
//   // Using a non-nullable list with an empty default (rather than List<int>?)
//   // means copyWith's `??` fallback can still clear a filter — passing `[]`
//   // is a real value, whereas passing `null` would have been ignored.
//   final List<int> foodVegNonVeg;
//   final List<int> packageType;
//   final List<int> serviceType;
//   final String? city;

//   final bool isLoading;
//   final List<MessOut> results;
//   final String? error;

//   SearchState copyWith({
//     String? searchQuery,
//     List<int>? foodVegNonVeg,
//     List<int>? packageType,
//     List<int>? serviceType,
//     String? city,
//     bool? isLoading,
//     List<MessOut>? results,
//     String? error,
//   }) {
//     return SearchState(
//       searchQuery: searchQuery ?? this.searchQuery,
//       foodVegNonVeg: foodVegNonVeg ?? this.foodVegNonVeg,
//       packageType: packageType ?? this.packageType,
//       serviceType: serviceType ?? this.serviceType,
//       city: city ?? this.city,
//       isLoading: isLoading ?? this.isLoading,
//       results: results ?? this.results,
//       error: error,
//     );
//   }
// }

class SearchState {
  const SearchState({
    this.searchQuery,
    this.foodVegNonVeg = const [],
    this.packageType = const [],
    this.serviceType = const [],
    this.city,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.results = const [],
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
  });

  final String? searchQuery;

  final List<int> foodVegNonVeg;
  final List<int> packageType;
  final List<int> serviceType;
  final String? city;

  final bool isLoading;
  final bool isLoadingMore;

  final List<MessOut> results;

  /// The error of the last search or load-more (shown with `apiErrorText`).
  final Object? error;

  // Pagination
  final int currentPage;
  final int totalPages;

  SearchState copyWith({
    String? searchQuery,
    List<int>? foodVegNonVeg,
    List<int>? packageType,
    List<int>? serviceType,
    String? city,
    bool? isLoading,
    bool? isLoadingMore,
    List<MessOut>? results,
    Object? error,
    int? currentPage,
    int? totalPages,
  }) {
    return SearchState(
      searchQuery: searchQuery ?? this.searchQuery,
      foodVegNonVeg: foodVegNonVeg ?? this.foodVegNonVeg,
      packageType: packageType ?? this.packageType,
      serviceType: serviceType ?? this.serviceType,
      city: city ?? this.city,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      results: results ?? this.results,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}
