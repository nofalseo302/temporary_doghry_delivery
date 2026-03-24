class DriverApplicationStatusModel {
  final String driverId;
  final String phone;
  final String country;
  final String status;
  final int stepCompleted;
  final int nextStep;

  DriverApplicationStatusModel({
    required this.driverId,
    required this.phone,
    required this.country,
    required this.status,
    required this.stepCompleted,
    required this.nextStep,
  });

  factory DriverApplicationStatusModel.fromJson(Map<String, dynamic> json) {
    return DriverApplicationStatusModel(
      driverId: json['driverId'] ?? '',
      phone: json['phone'] ?? '',
      country: json['country'] ?? '',
      status: json['status'] ?? '',
      stepCompleted: json['stepCompleted'] ?? 0,
      nextStep: json['nextStep'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverId': driverId,
      'phone': phone,
      'country': country,
      'status': status,
      'stepCompleted': stepCompleted,
      'nextStep': nextStep,
    };
  }
}
