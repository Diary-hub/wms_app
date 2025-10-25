class QuantityType {
  final int id;
  final String name;
  final String abbreviation;

  QuantityType({required this.id, required this.name, required this.abbreviation});

  // Mock factory for creating from a map
  factory QuantityType.fromJson(Map<String, dynamic> json) {
    return QuantityType(id: json['id'], name: json['name'], abbreviation: json['abbreviation']);
  }
}
