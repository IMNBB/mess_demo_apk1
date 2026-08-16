import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/owner_status/data/get_mess_api.dart';

final messDetailsProvider = Provider<MessDetails>((ref) {
  return const MessDetails();
});
