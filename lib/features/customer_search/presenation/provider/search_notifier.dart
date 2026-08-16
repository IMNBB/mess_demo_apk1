import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_search/data/foodResponseOut.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_api.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_provider.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_state.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';

class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() {
    return const SearchState();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  // All three take a list — pass an empty list to clear the filter.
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
    state = state.copyWith(isLoading: true, error: null);

    try {
      final request = SearchMessServiceRequest(
        searchQuery: state.searchQuery,
        foodVegNonVeg: state.foodVegNonVeg,
        packageType: state.packageType,
        serviceType: state.serviceType,
        city: state.city,
      );

      final api = ref.read(searchApiServiceProvider);

      final response = await api.searchMess(request);

      state = state.copyWith(isLoading: false, results: response.items);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        results: [],
        error: e.toString(),
      );
    }
  }
}
