import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/owner_request_row.dart';
import 'package:mess_demo_apk1/features/members/presentaion/member_detail_screen.dart'
    show OwnerMemberView;

/// THE ONE PLACE that says which rows belong to the same customer, for the owner Requests
/// tab and the owner Members tab (spec owner-grouping-transactions, rules 1 and 2).
///
/// Today the key is the row's `user_id`. The security change (S2) will remove `user_id`
/// from the owner lists and add a stable per-customer code: when that happens, change ONLY
/// the two lines below (and the model that reads the code), nothing else groups by itself.
String customerGroupKey(Object row) {
  return switch (row) {
    OwnerRequestRow r => 'u${r.userId}',
    OwnerMemberView m => 'u${m.userId}',
    _ => throw ArgumentError('Unsupported row for customerGroupKey: $row'),
  };
}

/// The rows of one customer, in the order the server sent them.
class CustomerGroup<T extends Object> {
  CustomerGroup(this.key);

  final String key;
  final List<T> rows = [];
}

/// Groups [rows] by [customerGroupKey]. Groups come in the order of their first row, so a
/// newest-first list stays newest-first.
List<CustomerGroup<T>> groupByCustomer<T extends Object>(Iterable<T> rows) {
  final groups = <String, CustomerGroup<T>>{};
  for (final row in rows) {
    final key = customerGroupKey(row);
    groups.putIfAbsent(key, () => CustomerGroup<T>(key)).rows.add(row);
  }
  return groups.values.toList();
}
