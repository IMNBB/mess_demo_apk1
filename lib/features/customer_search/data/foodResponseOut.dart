import 'package:mess_demo_apk1/features/customer_search/data/messOut.dart';

class SearchMessResponse {
  const SearchMessResponse({
    required this.count,
    required this.totalPages,
    required this.currentPage,
    required this.perPage,
    required this.items,
  });

  final int count;
  final int totalPages;
  final int currentPage;
  final int perPage;
  final List<MessOut> items;

  factory SearchMessResponse.fromJson(Map<String, dynamic> json) {
    return SearchMessResponse(
      count: json['count'] as int,
      totalPages: json['total_pages'] as int,
      currentPage: json['current_page'] as int,
      perPage: json['per_page'] as int,
      items: (json['items'] as List<dynamic>)
          .map((e) => MessOut.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
