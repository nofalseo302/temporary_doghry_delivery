class TripRequest {
  final String id;
  final int? counterId;
  final String name;
  final String passengerId;
  final String pickupLocation;
  final List<String> stops;
  final String destination;
  final List<int> segments;
  final double averageRating;
  final double distance;
  final int time;
  final String avatar;
  final String paymentMethodImage;
  final String paymentMethod;
  final String price;

  TripRequest({
    required this.id,
    this.counterId,
    required this.name,
    required this.passengerId,
    required this.pickupLocation,
    required this.stops,
    required this.destination,
    required this.segments,
    required this.averageRating,
    required this.distance,
    required this.time,
    required this.avatar,
    required this.paymentMethodImage,
    required this.paymentMethod,
    required this.price,
  });

  factory TripRequest.fromJson(Map<String, dynamic> json) {
    return TripRequest(
      id: json['id'] ?? '',
      counterId: json['counterId'],
      name: json['name'] ?? '',
      passengerId: json['passengerId'] ?? '',
      pickupLocation: json['pickupLocation'] ?? '',
      stops: json['stops'] != null 
          ? List<String>.from(json['stops']) 
          : [],
      destination: json['destination'] ?? '',
      segments: json['segments'] != null 
          ? List<int>.from(json['segments'].map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0))
          : [],
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      distance: (json['distance'] ?? 0).toDouble(),
      time: (json['time'] ?? 0).toInt(),
      avatar: json['avatar'] ?? '',
      paymentMethodImage: json['paymentMethodImage'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      price: json['price'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'counterId': counterId,
      'name': name,
      'passengerId': passengerId,
      'pickupLocation': pickupLocation,
      'stops': stops,
      'destination': destination,
      'segments': segments,
      'averageRating': averageRating,
      'distance': distance,
      'time': time,
      'avatar': avatar,
      'paymentMethodImage': paymentMethodImage,
      'paymentMethod': paymentMethod,
      'price': price,
    };
  }

  /// Check if trip has stops
  bool get hasStops => stops.isNotEmpty;

  /// Get total number of stops
  int get stopsCount => stops.length;
}
