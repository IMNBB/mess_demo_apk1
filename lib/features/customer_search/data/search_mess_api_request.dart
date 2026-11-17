class SearchMessServiceRequest {
  const SearchMessServiceRequest({
    this.searchQuery,
    this.foodVegNonVeg = const [],
    this.packageType = const [],
    this.serviceType = const [],
    this.city,
    this.page = 1,
  });

  final String? searchQuery;

  // All four filters are multi-select. An empty list means "no filter" and the
  // key is omitted from the body entirely — the backend treats a missing key
  // as unfiltered. Sending [] instead would also work, but omitting keeps the
  // payload minimal and matches the Optional[...] = None defaults.
  final List<int> foodVegNonVeg;
  final List<int> packageType;
  final List<int> serviceType;
  final String? city;
  /// Sent as the `page` query parameter (see SearchMessApiService), never in the body.
  final int page;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (searchQuery != null && searchQuery!.trim().isNotEmpty) {
      json['search_query'] = searchQuery!.trim();
    }

    if (foodVegNonVeg.isNotEmpty) {
      json['food_veg_non_veg'] = foodVegNonVeg;
    }

    if (packageType.isNotEmpty) {
      json['package_type'] = packageType;
    }

    if (serviceType.isNotEmpty) {
      json['service_type'] = serviceType;
    }

    if (city != null && city!.trim().isNotEmpty) {
      json['city'] = city!.trim();
    }
    // `page` is NOT part of the body: SearchMessApiService sends it as `?page=`.

    return json;
  }
}
