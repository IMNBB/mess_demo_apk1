/// English labels of the admin screens (admin is an internal staff tool: English only for
/// the first version, D-158). Keeping them in one file makes a later translation easy.
class AdminStrings {
  const AdminStrings._();

  // Shell
  static const title = 'Admin';
  static const tabDashboard = 'Dashboard';
  static const tabMesses = 'Messes';
  static const tabUsers = 'Users';
  static const tabActivity = 'Activity';
  static const signOut = 'Sign out';
  static const comingNext = 'Coming next';
  static const activityComingNext =
      'Requests, wallets and transactions are coming next.';

  // Generic states
  static const retry = 'Try again';
  static const refresh = 'Refresh';
  static const loadMoreFailed = 'Could not load more.';
  static const somethingWentWrong = 'Something went wrong. Please try again.';

  // Dashboard
  static const sectionMesses = 'Messes';
  static const sectionRequestsAndWallets = 'Requests and wallets';
  static const sectionPeople = 'People and activity';
  static const totalMesses = 'Total messes';
  static const pendingMesses = 'Pending review';
  static const verifiedMesses = 'Verified';
  static const rejectedMesses = 'Rejected';
  static const pendingMonthlyRequests = 'Pending monthly requests';
  static const pendingFlexibleRequests = 'Pending flexible requests';
  static const activeMonthlyWallets = 'Active monthly wallets';
  static const activeFlexibleWallets = 'Active flexible wallets';
  static const expiredMonthlyWallets = 'Expired monthly wallets';
  static const expiredFlexibleWallets = 'Expired flexible wallets';
  static const totalUsers = 'Total users';
  static const todayScans = "Today's scans";

  // Mess review
  static const filterPending = 'Pending';
  static const filterVerified = 'Verified';
  static const filterRejected = 'Rejected';
  static const filterAll = 'All';
  static const noMessesPending = 'No messes are waiting for review.';
  static const noMessesVerified = 'No verified messes yet.';
  static const noMessesRejected = 'No rejected messes.';
  static const noMessesAll = 'There are no messes yet.';
  static const submitted = 'Submitted';
  static const by = 'by';
  static const messDetailTitle = 'Mess details';
  static const verify = 'Verify mess';
  static const reject = 'Reject mess';
  static const cancel = 'Cancel';
  static const confirm = 'Confirm';
  static const verifyTitle = 'Verify this mess?';
  static const verifyMessage =
      'The mess becomes visible to customers and its owner can start working.';
  static const rejectTitle = 'Reject this mess';
  static const rejectHint = 'Tell the owner what is wrong (3 to 500 characters).';
  static const rejectReasonLabel = 'Reason';
  static const reasonTooShort = 'Write at least 3 characters.';
  static const reasonTooLong = 'Use at most 500 characters.';
  static const rejectConfirmMessage =
      'The owner will see this reason. Reject this mess?';

  // Mess detail
  static const sectionStatus = 'Status';
  static const sectionOwner = 'Owner';
  static const sectionContact = 'Contact';
  static const sectionDescription = 'Description';
  static const sectionFoodTypes = 'Meals served';
  static const sectionServices = 'Services offered';
  static const sectionServiceTypes = 'Food type';
  static const sectionTimings = 'Service timings';
  static const sectionOffDays = 'Off days';
  static const sectionPackages = 'Package types';
  static const sectionMonthly = 'Monthly packages';
  static const sectionFlexible = 'Flexible packages';
  static const sectionCombo = 'Combo packages';
  static const noCombos = 'No combo packages';
  static const sectionDates = 'Dates';
  static const none = 'None';
  static const rejectionReason = 'Rejection reason';
  static const verifiedAt = 'Verified';
  static const rejectedAt = 'Rejected';
  static const createdAt = 'Created';
  static const updatedAt = 'Updated';
  static const name = 'Name';
  static const email = 'Email';
  static const address = 'Address';
  static const city = 'City';
  static const pincode = 'Pincode';
  static const phone = 'Phone';
  static const couldNotRefresh = 'Could not refresh the latest details.';

  // Users
  static const searchUsersHint = 'Search by name, email or phone';
  static const clearSearch = 'Clear search';
  static const noUsers = 'No users found.';
  static const userDetailTitle = 'User';
  static const role = 'Role';
  static const emailVerified = 'Email verified';
  static const locked = 'Account locked';
  static const joined = 'Joined';
  static const yes = 'Yes';
  static const no = 'No';
  static const sectionProfile = 'Profile';
  static const sectionActivity = 'Activity';
  static const activeMonthlyWalletsShort = 'Active monthly wallets';
  static const activeFlexibleWalletsShort = 'Active flexible wallets';
  static const pendingMonthlyShort = 'Pending monthly requests';
  static const pendingFlexibleShort = 'Pending flexible requests';
  static const totalScans = 'Total scans';
  static const sectionMemberships = 'Memberships';
  static const noMemberships = 'No memberships';
  static const monthly = 'Monthly';
  static const flexible = 'Flexible';
  static const coinsLeft = 'Coins left';
  static const validTill = 'Valid till';
  static const block = 'Block';
  static const unblock = 'Unblock';
  static const unnamedUser = 'this user';

  // Users: role filter and owner account block
  static const filterOwners = 'Owners';
  static const filterCustomers = 'Customers';
  static const blockedPill = 'Blocked';
  static const sectionAccount = 'Account';
  static const accountStatus = 'Account status';
  static const accountActive = 'Active';
  static const accountBlocked = 'Blocked';
  static const blockAccount = 'Block account';
  static const unblockAccount = 'Unblock account';

  static String blockAccountTitle(bool block) =>
      block ? 'Block account?' : 'Unblock account?';

  static String blockAccountQuestion({
    required bool block,
    required String name,
  }) => block
      ? 'Block $name? They will not be able to sign in.'
      : 'Unblock $name? They will be able to sign in again.';

  static String blockTitle(bool block) => block ? 'Block member?' : 'Unblock member?';

  static String blockQuestion({
    required bool block,
    required String name,
    required String mess,
    required String meal,
  }) => '${block ? 'Block' : 'Unblock'} $name at $mess, $meal?';
}
