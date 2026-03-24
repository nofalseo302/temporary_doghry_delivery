class PrivacyItem {
  final String title;
  final String description;

  PrivacyItem({
    required this.title,
    required this.description,
  });

  factory PrivacyItem.fromJson(Map<String, dynamic> json) {
    return PrivacyItem(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
    };
  }
}
