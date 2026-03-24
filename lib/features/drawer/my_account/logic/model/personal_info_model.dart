class PersonalInfo {
  final String name;
  final String phone;
  final String nationalId;
  final String avatar;

  PersonalInfo({
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.avatar,
  });

  factory PersonalInfo.fromJson(Map<String, dynamic> json) {
    return PersonalInfo(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      nationalId: json['nationalId'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'nationalId': nationalId,
      'avatar': avatar,
    };
  }
}
