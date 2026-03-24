/// Model for delivery progress data received from socket
class DriverProgressModel {
  final String onlineDuration;
  final String date;
  final String todayEarnings;
  final String completedTrips;

  DriverProgressModel({
    required this.onlineDuration,
    required this.date,
    required this.todayEarnings,
    required this.completedTrips,
  });

  factory DriverProgressModel.fromJson(Map<String, dynamic> json) {
    return DriverProgressModel(
      onlineDuration: json['onlineDuration'] ?? '0h 0m',
      date: json['date'] ?? '',
      todayEarnings: json['todayEarnings'] ?? '0 EGP',
      completedTrips: json['completedTrips'] ?? '0 trips',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'onlineDuration': onlineDuration,
      'date': date,
      'todayEarnings': todayEarnings,
      'completedTrips': completedTrips,
    };
  }

  @override
  String toString() {
    return 'DriverProgressModel(onlineDuration: $onlineDuration, date: $date, '
        'todayEarnings: $todayEarnings, completedTrips: $completedTrips)';
  }
}

