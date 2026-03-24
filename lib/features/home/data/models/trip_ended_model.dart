import 'trip_assigned_model.dart';

/// Model for passenger/delivery info in trip ended data
class PersonInfo {
  final String id;
  final String name;
  final String avatar;
  final double averageRating;

  PersonInfo({
    required this.id,
    required this.name,
    required this.avatar,
    required this.averageRating,
  });

  factory PersonInfo.fromJson(Map<String, dynamic> json) {
    return PersonInfo(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      avatar: (json['avatar'] ?? '').toString(),
      averageRating: (json['averageRating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar': avatar,
      'averageRating': averageRating,
    };
  }
}

/// Model for trip ended data received from socket
class TripEndedModel {
  final String tripId;
  final int counterId;
  final PersonInfo passenger;
  final PersonInfo driver;
  final LocationModel pickupLocation;
  final List<LocationModel> stops;
  final LocationModel destination;
  final bool isInEgypt;
  final double distance; // in km (can be fractional)
  final int time; // in minutes
  final double baseFare;
  final int waitingTime; // in minutes
  final double waitingTimeFee;
  final double discount;
  final double finalPrice;
  final String date;
  final String paymentMethod;
  final double diffProfit;
  final double driverProfit;

  TripEndedModel({
    required this.tripId,
    required this.counterId,
    required this.passenger,
    required this.driver,
    required this.pickupLocation,
    required this.stops,
    required this.destination,
    required this.isInEgypt,
    required this.distance,
    required this.time,
    required this.baseFare,
    required this.waitingTime,
    required this.waitingTimeFee,
    required this.discount,
    required this.finalPrice,
    required this.date,
    required this.paymentMethod,
    required this.diffProfit,
    required this.driverProfit,
  });

  factory TripEndedModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    return TripEndedModel(
      tripId: (json['tripId'] ?? '').toString(),
      counterId: parseInt(json['counterId']),
      passenger: PersonInfo.fromJson(json['passenger'] ?? {}),
      driver: PersonInfo.fromJson(json['delivery'] ?? {}),
      pickupLocation: LocationModel.fromJson(json['pickupLocation'] ?? {}),
      stops: json['stops'] != null
          ? (json['stops'] as List)
              .map((stop) => LocationModel.fromJson(stop as Map<String, dynamic>))
              .toList()
          : [],
      destination: LocationModel.fromJson(json['destination'] ?? {}),
      isInEgypt: json['isInEgypt'] ?? true,
      distance: parseDouble(json['distance']),
      time: parseInt(json['time']),
      baseFare: parseDouble(json['baseFare']),
      waitingTime: parseInt(json['waitingTime']),
      waitingTimeFee: parseDouble(json['waitingTimeFee']),
      discount: parseDouble(json['discount']),
      finalPrice: parseDouble(json['finalPrice']),
      date: (json['date'] ?? '').toString(),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      diffProfit: parseDouble(json['diffProfit']),
      driverProfit: parseDouble(json['driverProfit']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'counterId': counterId,
      'passenger': passenger.toJson(),
      'delivery': driver.toJson(),
      'pickupLocation': pickupLocation.toJson(),
      'stops': stops.map((stop) => stop.toJson()).toList(),
      'destination': destination.toJson(),
      'isInEgypt': isInEgypt,
      'distance': distance,
      'time': time,
      'baseFare': baseFare,
      'waitingTime': waitingTime,
      'waitingTimeFee': waitingTimeFee,
      'discount': discount,
      'finalPrice': finalPrice,
      'date': date,
      'paymentMethod': paymentMethod,
      'diffProfit': diffProfit,
      'driverProfit': driverProfit,
    };
  }

  // Legacy getters for backward compatibility
  String get id => tripId;
  double get price => finalPrice;

  @override
  String toString() {
    return 'TripEndedModel(tripId: $tripId, distance: ${distance}km, time: ${time}min, '
        'finalPrice: $finalPrice EGP, paymentMethod: $paymentMethod)';
  }
}

