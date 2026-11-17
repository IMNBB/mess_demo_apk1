import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/owner_status/data/owner_mess_out.dart';
import 'package:mess_demo_apk1/features/owner_status/presentation/provider/provider.dart';

final messDetailsFutureProvider = FutureProvider<OwnerMessOut>((ref) async {
  return ref.read(messDetailsProvider).getMessDetails();
});
