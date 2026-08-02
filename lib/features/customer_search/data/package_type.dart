class PackageType {
  const PackageType({
    required this.packageTypeId,
    required this.packageName,
  });

  final int packageTypeId;
  final String packageName;

  factory PackageType.fromJson(Map<String, dynamic> json) {
    return PackageType(
      packageTypeId: json['package_type_id'] as int,
      packageName: json['package_name'] as String,
    );
  }
}