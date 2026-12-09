import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_search/data/foodResponseOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_api.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_provider.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_state.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';

// class SearchNotifier extends Notifier<SearchState> {
//   @override
//   SearchState build() {
//     return const SearchState();
//   }

//   void updateSearchQuery(String query) {
//     state = state.copyWith(searchQuery: query);
//   }

//   // All three take a list — pass an empty list to clear the filter.
//   void updateFoodType(List<int> foodType) {
//     state = state.copyWith(foodVegNonVeg: foodType);
//   }

//   void updatePackageType(List<int> packageType) {
//     state = state.copyWith(packageType: packageType);
//   }

//   void updateServiceType(List<int> serviceType) {
//     state = state.copyWith(serviceType: serviceType);
//   }

//   void updateCity(String? city) {
//     state = state.copyWith(city: city);
//   }

//   Future<void> search() async {
//     state = state.copyWith(
//       isLoading: true,
//       isLoadingMore: false,
//       error: null,
//       currentPage: 1,
//       totalPages: 1,
//       results: [],
//     );

//     try {
//       final request = SearchMessServiceRequest(
//         searchQuery: state.searchQuery,
//         foodVegNonVeg: state.foodVegNonVeg,
//         packageType: state.packageType,
//         serviceType: state.serviceType,
//         city: state.city,
//         page: 1,
//       );

//       final api = ref.read(searchApiServiceProvider);

//       final response = await api.searchMess(request);

//       state = state.copyWith(isLoading: false, results: response.items);
//     } catch (e) {
//       state = state.copyWith(
//         isLoading: false,
//         results: [],
//         error: e.toString(),
//       );
//     }
//   }
// }
class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() {
    return const SearchState();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void updateFoodType(List<int> foodType) {
    state = state.copyWith(foodVegNonVeg: foodType);
  }

  void updatePackageType(List<int> packageType) {
    state = state.copyWith(packageType: packageType);
  }

  void updateServiceType(List<int> serviceType) {
    state = state.copyWith(serviceType: serviceType);
  }

  void updateCity(String? city) {
    state = state.copyWith(city: city);
  }

  Future<void> search() async {
    // New search/filter = start from page 1
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      error: null,
      currentPage: 1,
      totalPages: 1,
      results: [],
    );

    try {
      final request = SearchMessServiceRequest(
        searchQuery: state.searchQuery,
        foodVegNonVeg: state.foodVegNonVeg,
        packageType: state.packageType,
        serviceType: state.serviceType,
        city: state.city,

        // Add this if your request supports page
        page: 1,
      );

      final api = ref.read(searchApiServiceProvider);

      final response = await api.searchMess(request);

      state = state.copyWith(
        isLoading: false,
        results: response.items,
        currentPage: response.currentPage,
        totalPages: response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        results: [],
        error: e,
      );
    }
  }

  Future<void> loadMore() async {
    // Don't load if already loading
    if (state.isLoading || state.isLoadingMore) {
      return;
    }

    // Already reached last page
    if (state.currentPage >= state.totalPages) {
      return;
    }

    // The last search or load-more failed (for example 429, too many requests): reaching
    // the end of the list again does not retry; only the Retry button (a new search) does.
    if (state.error != null) {
      return;
    }

    final nextPage = state.currentPage + 1;

    state = state.copyWith(isLoadingMore: true, error: null);

    try {
      final request = SearchMessServiceRequest(
        searchQuery: state.searchQuery,
        foodVegNonVeg: state.foodVegNonVeg,
        packageType: state.packageType,
        serviceType: state.serviceType,
        city: state.city,

        // Request next page
        page: nextPage,
      );

      final api = ref.read(searchApiServiceProvider);

      final response = await api.searchMess(request);

      state = state.copyWith(
        isLoadingMore: false,

        // IMPORTANT: append instead of replacing
        results: [...state.results, ...response.items],

        currentPage: response.currentPage,
        totalPages: response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e);
    }
  }
}
