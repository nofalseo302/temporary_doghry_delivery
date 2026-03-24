class ProblemType {
  final String id;
  final String title;

  ProblemType({
    required this.id,
    required this.title,
  });

  factory ProblemType.fromJson(Map<String, dynamic> json) {
    return ProblemType(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
    };
  }
}
