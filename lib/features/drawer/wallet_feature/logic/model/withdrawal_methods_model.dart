class WithdrawalMethodModel {
  final String id;
  final String title;
  final String type;
  final String image;

  WithdrawalMethodModel({
    required this.id,
    required this.title,
    required this.type,
    required this.image,
  });

  factory WithdrawalMethodModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalMethodModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'image': image,
    };
  }
}
