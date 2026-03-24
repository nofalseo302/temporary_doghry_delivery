class TripAssignedModel {
  final String tripId;
  final String passengerId;
  final LocationModel pickupLocation;
  final List<LocationModel> stops;
  final LocationModel destination;
  final String avatar;
  final String name;
  final String phone;
  final double averageRating;
  final int? estimatedArrivalTime;

  TripAssignedModel({
    required this.tripId,
    required this.passengerId,
    required this.pickupLocation,
    required this.stops,
    required this.destination,
    required this.avatar,
    required this.name,
    required this.phone,
    required this.averageRating,
    this.estimatedArrivalTime,
  });

  factory TripAssignedModel.fromJson(Map<String, dynamic> json) {
    return TripAssignedModel(
      tripId: json['tripId'] ?? '',
      passengerId: json['passengerId'] ?? '',
      pickupLocation: LocationModel.fromJson(json['pickupLocation'] ?? {}),
      stops: json['stops'] != null
          ? (json['stops'] as List)
              .map((stop) => LocationModel.fromJson(stop as Map<String, dynamic>))
              .toList()
          : [],
      destination: LocationModel.fromJson(json['destination'] ?? {}),
      avatar: json['avatar'] ?? json['passengerAvatar'] ?? '',
      name: json['name'] ?? json['passengerName'] ?? '',
      phone: json['phone'] ?? json['passengerPhone'] ?? '',
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      estimatedArrivalTime: json['estimatedArrivalTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'passengerId': passengerId,
      'pickupLocation': pickupLocation.toJson(),
      'stops': stops.map((stop) => stop.toJson()).toList(),
      'destination': destination.toJson(),
      'avatar': avatar,
      'name': name,
      'phone': phone,
      'averageRating': averageRating,
      'estimatedArrivalTime': estimatedArrivalTime,
    };
  }

  /// Check if trip has stops
  bool get hasStops => stops.isNotEmpty;

  /// Get total number of stops
  int get stopsCount => stops.length;
}

class LocationModel {
  final double lat;
  final double lng;
  final String address;

  LocationModel({
    required this.lat,
    required this.lng,
    required this.address,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
      'address': address,
    };
  }
}

/// Model for stop reached response
class StopReachedModel {
  final String tripId;
  final LocationModel? nextStop;
  final int waitingTimeBeforeCalculateFees;
  final double remainingDistance;
  final int remainingTime;
  final String distanceUnit;

  StopReachedModel({
    required this.tripId,
    this.nextStop,
    required this.waitingTimeBeforeCalculateFees,
    required this.remainingDistance,
    required this.remainingTime,
    required this.distanceUnit,
  });

  factory StopReachedModel.fromJson(Map<String, dynamic> json) {
    return StopReachedModel(
      tripId: json['tripId'] ?? '',
      nextStop: json['nextStop'] != null
          ? LocationModel.fromJson(json['nextStop'] as Map<String, dynamic>)
          : null,
      waitingTimeBeforeCalculateFees: json['waitingTimeBeforeCalculateFees'] ?? 5,
      remainingDistance: (json['remainingDistance'] ?? 0).toDouble(),
      remainingTime: json['remainingTime'] ?? 0,
      distanceUnit: json['distanceUnit'] ?? 'km',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'nextStop': nextStop?.toJson(),
      'waitingTimeBeforeCalculateFees': waitingTimeBeforeCalculateFees,
      'remainingDistance': remainingDistance,
      'remainingTime': remainingTime,
      'distanceUnit': distanceUnit,
    };
  }

  /// Check if there's a next stop
  bool get hasNextStop => nextStop != null;
}
