// this sis the provider where we create the object so anyone can access it

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_api.dart';
import 'package:mess_demo_apk1/features/members/flexible/data/flexible_members_out.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_api.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';

final monthlyMemberProvider = Provider<MonthlyMessMembers>((ref) {
  return const MonthlyMessMembers();
});

final flexibleMemberProvider = Provider<MessFlexibleMembers>((ref) {
  return const MessFlexibleMembers();
});

//futrure provider : what is this ?
// like data will not be avalble directly we have to wait for it and then it willb efetched so for ahta reasons
//we use the future provider

// final monthlyMemberFutureProvider = FutureProvider<MessMemberOut>((ref) async {
//   final monthlyMemberApi = ref.read(monthlyMemberProvider);
//   return await monthlyMemberApi.getMessMember();
// });

// final flexibleMemberFutureProvider = FutureProvider<MessFlexibleMemberOut>((
//   ref,
// ) async {
//   final flexibleMemberApi = ref.read(flexibleMemberProvider);
//   return await flexibleMemberApi.getMessMember();
// });

class MembersData {
  const MembersData({required this.monthly, required this.flexible});

  final List<MessMemberOut> monthly;
  final List<MessFlexibleMemberOut> flexible;
}

/// The owner's monthly and flexible members. The family argument is the meal filter
/// (`food_type_id`); null = all meals. Invalidating the family itself reloads every key.
final membersFutureProvider = FutureProvider.family<MembersData, int?>((
  ref,
  foodTypeId,
) async {
  final monthlyApi = ref.read(monthlyMemberProvider);
  final flexibleApi = ref.read(flexibleMemberProvider);

  final results = await Future.wait<dynamic>([
    monthlyApi.getMessMember(foodTypeId: foodTypeId),
    flexibleApi.getMessMember(foodTypeId: foodTypeId),
  ]);

  return MembersData(
    monthly: results[0] as List<MessMemberOut>,
    flexible: results[1] as List<MessFlexibleMemberOut>,
  );
});
