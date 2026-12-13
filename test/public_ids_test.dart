// Security S2: record ids are text codes, several are no longer sent, catalogue ids stay
// numbers.
import 'package:flutter_test/flutter_test.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_activity.dart';
import 'package:mess_demo_apk1/features/admin/data/admin_user.dart';
import 'package:mess_demo_apk1/features/auth/data/app_status_response.dart';
import 'package:mess_demo_apk1/features/auth/data/login_form_response.dart';
import 'package:mess_demo_apk1/features/combo/data/combo_package.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/flexible_joining_request.dart/data/get_mess_flexible_joining_response.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/monthly_joining_request.dart/data/monthly_package_request.dart';
import 'package:mess_demo_apk1/features/joining_request_mess.dart/presentation/owner_request_row.dart';
import 'package:mess_demo_apk1/features/members/monthly/data/monthly_members_out.dart';
import 'package:mess_demo_apk1/features/members/presentaion/member_detail_screen.dart';
import 'package:mess_demo_apk1/features/owner_grouping/customer_group_key.dart';
import 'package:mess_demo_apk1/features/scan/data/scan_api.dart';
import 'package:mess_demo_apk1/features/wallets/data/my_wallet.dart';
import 'package:mess_demo_apk1/features/customer_requests/data/my_request.dart';

const _customerA = 'Zq3vN8sKtY1pL0aXcD7eRf2gHjUiOmWb4n5';
const _customerB = 'Pm9xT2cVbN6qLwEr8tYuIo1pAsDfGhJk3lZ';

Map<String, dynamic> _request(String requestId, String customer) => {
  'request_id': requestId,
  'customer': customer,
  'user': {'first_name': 'Asha', 'last_name': 'K'},
  'food_type_id': 1,
  'service_type_id': 0,
  'service_offered_id': 1,
  'package_type_id': 2,
  'no_of_days_requested': 3,
  'no_of_coins_requested': 3,
  'status': 'pending',
  'requested_at': '2026-12-13T10:00:00Z',
  'expires_at': '2026-12-14T10:00:00Z',
};

Map<String, dynamic> _member(String memberId, String customer) => {
  'member_id': memberId,
  'customer': customer,
  'food_type_id': 1,
  'service_type_id': 0,
  'service_offered_id': 1,
  'package_type_id': 1,
};

Map<String, dynamic> _combo([String? id]) => {
  'monthly_config_id': ?id,
  'package_type_id': 1,
  'food_type_ids': [2, 3],
  'monthly_coins': 40,
  'validity_days': 30,
  'is_active': true,
};

void main() {
  test('login answer: no user_id or mess_id, the draft id is a code', () {
    final response = LoginResponse.fromJson({
      'access_token': 'a',
      'refresh_token': 'r',
      'token_type': 'bearer',
      'user': {
        'email': 'o@example.com',
        'first_name': 'O',
        'last_name': 'W',
        'role': 'customer',
      },
      'startup_flags': {'has_owner_draft': true, 'mess_draft_id': 'draft-code'},
    });
    expect(response.startupFlags.ownerDraftId, 'draft-code');
  });

  test('app status, wallet, scan and admin ids are read as text', () {
    final status = AppStatusResponse.fromJson({
      'user': {'role': 'customer'},
      'customer_context': {
        'active_memberships': [
          {
            'mess_id': 'mess-code',
            'member_id': 'member-code',
            'request_id': 'request-code',
            'wallet_id': 'wallet-code',
            'food_type_id': 2,
          },
        ],
      },
    });
    final membership = status.activeMemberships.single;
    expect(membership.messId, 'mess-code');
    expect(membership.walletId, 'wallet-code');
    expect(membership.foodTypeId, 2);

    final wallet = MyWallet.fromJson(RequestKind.monthly, {
      'wallet_id': 'wallet-code',
      'mess_id': 'mess-code',
    });
    expect(wallet.walletId, 'wallet-code');
    expect(wallet.messId, 'mess-code');

    final choice = ScanChoice.tryParse({
      'wallet_kind': 'flexible',
      'wallet_id': 'wallet-code',
      'food_type_id': 3,
    });
    expect(choice?.walletId, 'wallet-code');
    expect(choice?.foodTypeId, 3);

    final admin = AdminMemberAction.fromJson({
      'member_id': 'member-code',
      'wallet_id': 'wallet-code',
    });
    expect(admin.memberId, 'member-code');
    expect(admin.walletId, 'wallet-code');
    expect(AdminUser.fromJson({'user_id': 'user-code'}).userId, 'user-code');
  });

  test('owner and admin combos without an id are all kept', () {
    final combos = ComboPackage.listFrom([_combo(), _combo()]);
    expect(combos, hasLength(2));
    expect(combos.first.monthlyConfigId, isNull);

    // What the owner saves again carries every combo.
    final sent = [
      for (final combo in combos.map(ComboConfigInput.fromPackage))
        combo.toJson(1),
    ];
    expect(sent, hasLength(2));
    expect(sent.first['food_type_ids'], [2, 3]);
    expect(sent.first.containsKey('monthly_config_id'), isFalse);
  });

  test('a search combo keeps its code and the request sends it back', () {
    final combo = ComboPackage.listFrom([_combo('config-code')]).single;
    expect(combo.monthlyConfigId, 'config-code');

    final body = MonthlyPackageRequest(
      serviceTypeId: 0,
      serviceOfferedId: 1,
      packageTypeId: 1,
      monthlyConfigId: combo.monthlyConfigId,
    ).toJson();
    expect(body['monthly_config_id'], 'config-code');
  });

  test('customerGroupKey groups request and member rows by customer', () {
    OwnerRequestRow request(String id, String customer) =>
        OwnerRequestRow.flexible(
          FlexibleRequestOwnerResponse.fromJson(_request(id, customer)),
        );
    OwnerMemberView member(String id, String customer) =>
        OwnerMemberView.monthly(
          MessMemberOut.fromJson(_member(id, customer)),
        );

    final requests = groupByCustomer([
      request('r1', _customerA),
      request('r2', _customerB),
      request('r3', _customerA),
    ]);
    expect(requests.map((g) => g.rows.length), [2, 1]);

    expect(
      customerGroupKey(member('m1', _customerA)),
      customerGroupKey(request('r1', _customerA)),
    );
    expect(member('m1', _customerA).memberId, 'm1');
  });
}
