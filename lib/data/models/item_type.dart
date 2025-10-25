class ItemType {
  final int id;
  final String name;

  ItemType({required this.id, required this.name});

  // Mock factory for creating from a map (like JSON)
  factory ItemType.fromJson(Map<String, dynamic> json) {
    return ItemType(id: json['id'], name: json['name']);
  }
}
