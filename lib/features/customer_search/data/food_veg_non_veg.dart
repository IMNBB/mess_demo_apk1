class VegNonVegType {
  const VegNonVegType({
    required this.typeId,
    required this.typeName,
  });

  final int typeId;
  final String typeName;

  factory VegNonVegType.fromJson(Map<String, dynamic> json) {
    return VegNonVegType(
      typeId: json['type_id'] as int,
      typeName: json['type_name'] as String,
    );
  }
}