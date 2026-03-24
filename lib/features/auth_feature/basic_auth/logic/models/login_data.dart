class LoginData {
  final String id;
  final String name;
  final String phone;
  final String nationalId;
  final String status;
  final String activationCode;
  final bool active;
  final String userType;
  final bool isNotify;
  final int notifyCount;
  final String avatar;
  final bool passWithoutActivation;
  final String language;
  final String country;
  final String state;
  final String city;
  final String token;

  LoginData({
    required this.id,
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.status,
    required this.activationCode,
    required this.active,
    required this.userType,
    required this.isNotify,
    required this.notifyCount,
    required this.avatar,
    required this.passWithoutActivation,
    required this.language,
    required this.country,
    required this.state,
    required this.city,
    required this.token,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      nationalId: json['nationalId'] ?? '',
      status: json['status'] ?? '',
      activationCode: json['activationCode'] ?? '',
      active: json['active'] ?? false,
      userType: json['userType'] ?? '',
      isNotify: json['isNotify'] ?? false,
      notifyCount: json['notifyCount'] ?? 0,
      avatar: json['avatar'] ?? '',
      passWithoutActivation: json['passWithoutActivation'] ?? false,
      language: json['language'] ?? '',
      country: json['country'] ?? '',
      state: json['state'] ?? '',
      city: json['city'] ?? '',
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'nationalId': nationalId,
      'status': status,
      'activationCode': activationCode,
      'active': active,
      'userType': userType,
      'isNotify': isNotify,
      'notifyCount': notifyCount,
      'avatar': avatar,
      'passWithoutActivation': passWithoutActivation,
      'language': language,
      'country': country,
      'state': state,
      'city': city,
      'token': token,
    };
  }
}
