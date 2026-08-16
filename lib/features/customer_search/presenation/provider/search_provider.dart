import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_api.dart';
import 'package:mess_demo_apk1/features/customer_search/data/search_mess_api_request.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_notifier.dart';
import 'package:mess_demo_apk1/features/customer_search/presenation/provider/search_state.dart';

final searchApiServiceProvider = Provider<SearchMessApiService>((ref) {
  return const SearchMessApiService();
});

final searchNotifierProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);
