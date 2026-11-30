class AccountOverviewModel {
  final double purchaseBalance;
  final bool purchaseEnabled;
  final bool taxEnabled;
  final bool subscriptionActive;
  final int subscriptionRemainingDays;
  final String? subscriptionPackageName;

  const AccountOverviewModel({
    required this.purchaseBalance,
    required this.purchaseEnabled,
    required this.taxEnabled,
    this.subscriptionActive = false,
    this.subscriptionRemainingDays = 0,
    this.subscriptionPackageName,
  });

  factory AccountOverviewModel.fromJson(Map<String, dynamic> json) {
    return AccountOverviewModel(
      purchaseBalance: _number(json['purchase_balance']),
      purchaseEnabled:
          json['purchase_enabled'] == true || json['purchase_enabled'] == 1,
      taxEnabled: json['tax_enabled'] == true || json['tax_enabled'] == 1,
      subscriptionActive: (json['subscription'] as Map?)?['active'] == true,
      subscriptionRemainingDays: int.tryParse('${(json['subscription'] as Map?)?['remaining_days'] ?? 0}') ?? 0,
      subscriptionPackageName: (json['subscription'] as Map?)?['package_name']?.toString(),
    );
  }

  static double _number(dynamic value) => double.tryParse('$value') ?? 0;
}
