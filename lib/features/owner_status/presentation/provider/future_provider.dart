import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/customer_search/data/MessOut.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/provider.dart';

final messDetailsFutureProvider = FutureProvider<MessOut>((ref) async {
  return ref.read(messDetailsProvider).getMessDetails();
});
