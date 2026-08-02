class SearchMessServiceRequest {
  const SearchMessServiceRequest({
    this.searchQuery,
    this.foodVegNonVeg,
    this.packageType,
    this.serviceType,
    this.city,
  });

  final String? searchQuery;
  final int? foodVegNonVeg;
  final int? packageType;
  final int? serviceType;
  final String? city;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (searchQuery != null && searchQuery!.trim().isNotEmpty) {
      json['search_query'] = searchQuery!.trim();
    }

    if (foodVegNonVeg != null) {
      json['food_veg_non_veg'] = foodVegNonVeg;
    }

    if (packageType != null) {
      json['package_type'] = packageType;
    }

    if (serviceType != null) {
      json['service_type'] = serviceType;
    }

    if (city != null && city!.trim().isNotEmpty) {
      json['city'] = city!.trim();
    }

    return json;
  }
}