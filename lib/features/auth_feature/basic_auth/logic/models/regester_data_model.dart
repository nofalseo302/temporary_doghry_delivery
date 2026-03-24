class RegisterDataModel {
  final bool passWithoutActivation;
  final String driverId;
  final int nextStep;
  final String country;

  RegisterDataModel({
    required this.passWithoutActivation,
    required this.driverId,
    required this.nextStep,
    required this.country,
  });

  factory RegisterDataModel.fromJson(Map<String, dynamic> json) {
    return RegisterDataModel(
      passWithoutActivation: json['passWithoutActivation'] ?? false,
      driverId: json['driverId'] ?? '',
      nextStep: json['nextStep'] ?? 0,
      country: json['country'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'passWithoutActivation': passWithoutActivation,
      'driverId': driverId,
      'nextStep': nextStep,
      'country': country,
    };
  }
}
