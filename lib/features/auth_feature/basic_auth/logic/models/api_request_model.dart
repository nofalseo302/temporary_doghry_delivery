class ApiRequestModel {
  final String? fullName;
  final String? email;
  final String? phone;
  final String? county;
  final String? state;
  final String? city;
  final String? nationalID;
  final String? phoneCountryCode;
  final String? password;
  final String? confirmPassword;
  final String? fcmToken;
  final String? deviceType;
  final String? otp;
  final String? token;
  final String? userType;
  final String? zipCode;
  final String? address;
  final dynamic image;

  /// Single constructor - all optional
  ApiRequestModel({
    this.fullName,
    this.email,
    this.county,
    this.state,
    this.city,
    this.nationalID,
    this.phone,
    this.phoneCountryCode,
    this.password,
    this.confirmPassword,
    this.fcmToken,
    this.otp,
    this.token,
    this.userType,
    this.zipCode,
    this.deviceType,
    this.image,
    this.address,
  });

  /// Convert to JSON (exclude null values automatically)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};

    if (fullName != null) data['name'] = fullName;
    if (email != null) data['email'] = email;
    if (image != null) data['avatar'] = image;
    if (county != null) data['countryId'] = county;
    if (state != null) data['stateId'] = state;
    if (city != null) data['cityId'] = city;
    if (nationalID != null) data['nationalId'] = nationalID;
    if (phone != null) data['phone'] = phone;
    if (phoneCountryCode != null) data['country_code'] = phoneCountryCode;
    if (password != null) data['password'] = password;
    if (confirmPassword != null) data['confirmPassword'] = confirmPassword;
    if (fcmToken != null) data['fcmToken'] = fcmToken;
    if (otp != null) data['activationCode'] = otp;
    if (userType != null) data['userType'] = userType;
    if (deviceType != null) data['deviceType'] = deviceType;
    if (token != null) data['token'] = token;
    if (zipCode != null) data['zipCode'] = zipCode;
    if (address != null) data['address'] = address;


    return data;
  }
}
