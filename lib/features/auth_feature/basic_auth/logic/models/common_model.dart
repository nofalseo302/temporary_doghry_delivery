class CommonItem {
  final String id;
  final String name;

  CommonItem({
    required this.id,
    required this.name,
  });

  factory CommonItem.fromJson(Map<String, dynamic> json) {
    return CommonItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }
}
class Brands {
  final String id;
  final String name;

  Brands({
    required this.id,
    required this.name,
  });

  factory Brands.fromJson(Map<String, dynamic> json) {
    return Brands(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }
}