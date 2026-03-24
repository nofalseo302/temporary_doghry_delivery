// Helper function to safely parse double values (accessible to all classes in this file)
double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    if (value.isEmpty) return 0.0;
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

// Helper function to safely parse int values
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    if (value.isEmpty) return 0;
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

class TripsModel {
  final String id;
  final int counterId;
  final Location pickupLocation;
  final Location destination;
  final List<Location> stops; // New field: intermediate stops
  final double finalDistance;
  final String status;
  final String paymentMethod;
  final String paymentStatus;
  final double cancellationFees; // New field: cancellation fees (can be 0)
  final double tip; // New field: tip amount
  final int finalPrice;
  final String tripDate;
  final String tripTime;
  final Passenger passenger;
  final bool canRate;

  TripsModel({
    required this.id,
    required this.counterId,
    required this.pickupLocation,
    required this.destination,
    required this.stops,
    required this.finalDistance,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.cancellationFees,
    required this.tip,
    required this.finalPrice,
    required this.tripDate,
    required this.tripTime,
    required this.passenger,
    required this.canRate,
  });

  factory TripsModel.fromJson(Map<String, dynamic> json) {
    // Parse stops array
    List<Location> stopsList = [];
    if (json['stops'] != null && json['stops'] is List) {
      stopsList = (json['stops'] as List)
          .map((stop) => Location.fromJson(stop as Map<String, dynamic>))
          .toList();
    }

    return TripsModel(
      id: json['id'] ?? '',
      counterId: _parseInt(json['counterId']),
      pickupLocation: Location.fromJson(json['pickupLocation'] ?? {}),
      destination: Location.fromJson(json['destination'] ?? {}),
      stops: stopsList,
      finalDistance: _parseDouble(json['finalDistance']),
      status: json['status'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      cancellationFees: _parseDouble(json['cancellationFees']),
      tip: _parseDouble(json['tip']),
      finalPrice: _parseInt(json['finalPrice']),
      tripDate: json['tripDate'] ?? '',
      tripTime: json['tripTime'] ?? '',
      passenger: json['passenger'] != null 
          ? Passenger.fromJson(json['passenger'] as Map<String, dynamic>)
          : Passenger(id: '', name: '', avatar: '', rating: 0.0),
      canRate: json['canRate'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'counterId': counterId,
      'pickupLocation': pickupLocation.toJson(),
      'destination': destination.toJson(),
      'stops': stops.map((stop) => stop.toJson()).toList(),
      'finalDistance': finalDistance,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'cancellationFees': cancellationFees,
      'tip': tip,
      'finalPrice': finalPrice,
      'tripDate': tripDate,
      'tripTime': tripTime,
      'passenger': passenger.toJson(),
      'canRate': canRate,
    };
  }
}

class Location {
  final double lat;
  final double lng;
  final String address;

  Location({
    required this.lat,
    required this.lng,
    required this.address,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: _parseDouble(json['lat']),
      lng: _parseDouble(json['lng']),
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

class Passenger {
  final String id;
  final String name;
  final String avatar;
  final double rating;

  Passenger({
    required this.id,
    required this.name,
    required this.avatar,
    required this.rating,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) {
    return Passenger(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'] ?? '',
      rating: _parseDouble(json['rating']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'rating': rating,
    };
  }
}
