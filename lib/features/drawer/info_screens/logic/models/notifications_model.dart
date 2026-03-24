class NotificationsModel {
  final String id;
  final String title;
  final String body;
  final String key;
  final String? tripId;
  final Map<String, dynamic>? data;
  final String timeAdd;

  NotificationsModel({
    required this.id,
    required this.title,
    required this.body,
    required this.key,
    this.tripId,
    this.data,
    required this.timeAdd,
  });

  factory NotificationsModel.fromJson(Map<String, dynamic> json) {
    return NotificationsModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      tripId: json['tripId']?.toString(),
      data: json['data'] != null && json['data'] is Map
          ? Map<String, dynamic>.from(json['data'])
          : null,
      timeAdd: json['timeAdd']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'key': key,
      'tripId': tripId,
      'data': data,
      'timeAdd': timeAdd,
    };
  }
}
