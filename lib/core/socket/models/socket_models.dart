// Trip-related data models for Seda Taxi application
//
// These models ensure type-safe data handling for Socket.IO events

/// Location model
class LocationData {
  final double lat;
  final double lng;
  final String? address;

  LocationData({
    required this.lat,
    required this.lng,
    this.address,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'lat': lat,
      'lng': lng,
    };
    if (address != null) {
      map['address'] = address!;
    }
    return map;
  }

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      address: json['address'] as String?,
    );
  }

  @override
  String toString() => 'Location(lat: $lat, lng: $lng${address != null ? ", address: $address" : ""})';
}

/// Driver location update payload
class DriverLocationUpdate {
  final LocationData location;

  DriverLocationUpdate({required this.location});

  Map<String, dynamic> toJson() {
    return {
      'location': location.toJson(),
    };
  }
}

/// Accept trip payload
class AcceptTripPayload {
  final String tripId;

  AcceptTripPayload({required this.tripId});

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
    };
  }
}

/// Arrival location update payload
class ArrivalUpdatePayload {
  final String tripId;
  final LocationData location;

  ArrivalUpdatePayload({
    required this.tripId,
    required this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'location': location.toJson(),
    };
  }
}

/// Join room payload
class JoinRoomPayload {
  final String tripId;

  JoinRoomPayload({required this.tripId});

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
    };
  }
}

/// Start trip payload
class StartTripPayload {
  final String tripId;

  StartTripPayload({required this.tripId});

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
    };
  }
}

/// Trip location update payload
class TripLocationUpdate {
  final String tripId;
  final LocationData location;

  TripLocationUpdate({
    required this.tripId,
    required this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'location': location.toJson(),
    };
  }
}

/// End trip payload
class EndTripPayload {
  final String tripId;
  // final int time; // in minutes
  final num distance; // in KM

  EndTripPayload({
    required this.tripId,
    // required this.time,
    required this.distance,
  });

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      // 'time': time,
      'distance': distance,
    };
  }
}

/// Message types enum
enum MessageType {
  text,
  location;

  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.location:
        return 'location';
    }
  }

  static MessageType fromString(String value) {
    switch (value) {
      case 'text':
        return MessageType.text;
      case 'location':
        return MessageType.location;
      default:
        return MessageType.text;
    }
  }
}

/// Send message payload
class SendMessagePayload {
  final String message;
  final MessageType messageType;
  final String tripId;
  final LocationData? location; // Only if messageType is location

  SendMessagePayload({
    required this.message,
    required this.messageType,
    required this.tripId,
    this.location,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'message': message,
      'messageType': messageType.value,
      'tripId': tripId,
    };

    if (messageType == MessageType.location && location != null) {
      map['location'] = location!.toJson();
    }

    return map;
  }

  factory SendMessagePayload.fromJson(Map<String, dynamic> json) {
    return SendMessagePayload(
      message: json['message'] as String,
      messageType: MessageType.fromString(json['messageType'] as String),
      tripId: json['tripId'] as String,
      location: json['location'] != null
          ? LocationData.fromJson(json['location'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Received message model
class ReceivedMessage {
  final String id;
  final String message;
  final MessageType messageType;
  final String tripId;
  final String senderId;
  final String senderName;
  final LocationData? location;
  final DateTime timestamp;

  ReceivedMessage({
    required this.id,
    required this.message,
    required this.messageType,
    required this.tripId,
    required this.senderId,
    required this.senderName,
    this.location,
    required this.timestamp,
  });

  factory ReceivedMessage.fromJson(Map<String, dynamic> json) {
    return ReceivedMessage(
      id: json['id'] as String? ?? json['_id'] as String,
      message: json['message'] as String,
      messageType: MessageType.fromString(json['messageType'] as String? ?? 'text'),
      tripId: json['tripId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String? ?? 'Unknown',
      location: json['location'] != null
          ? LocationData.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int)
          : DateTime.now(),
    );
  }
}

/// Trip status enum
enum TripStatus {
  pending,
  accepted,
  driverArrived,
  started,
  completed,
  cancelled;

  String get value => name;

  static TripStatus fromString(String value) {
    return TripStatus.values.firstWhere(
          (status) => status.name == value,
      orElse: () => TripStatus.pending,
    );
  }
}

/// Trip data model
class TripData {
  final String tripId;
  final TripStatus status;
  final String? driverId;
  final String? driverName;
  final String? passengerId;
  final String? passengerName;
  final LocationData? pickupLocation;
  final LocationData? dropoffLocation;
  final LocationData? currentLocation;
  final DateTime? estimatedArrival;
  final double? distance;
  final int? duration;

  TripData({
    required this.tripId,
    required this.status,
    this.driverId,
    this.driverName,
    this.passengerId,
    this.passengerName,
    this.pickupLocation,
    this.dropoffLocation,
    this.currentLocation,
    this.estimatedArrival,
    this.distance,
    this.duration,
  });

  factory TripData.fromJson(Map<String, dynamic> json) {
    return TripData(
      tripId: json['tripId'] as String? ?? json['_id'] as String,
      status: TripStatus.fromString(json['status'] as String? ?? 'pending'),
      driverId: json['driverId'] as String?,
      driverName: json['driverName'] as String?,
      passengerId: json['passengerId'] as String?,
      passengerName: json['passengerName'] as String?,
      pickupLocation: json['pickupLocation'] != null
          ? LocationData.fromJson(json['pickupLocation'] as Map<String, dynamic>)
          : null,
      dropoffLocation: json['dropoffLocation'] != null
          ? LocationData.fromJson(json['dropoffLocation'] as Map<String, dynamic>)
          : null,
      currentLocation: json['currentLocation'] != null
          ? LocationData.fromJson(json['currentLocation'] as Map<String, dynamic>)
          : null,
      estimatedArrival: json['estimatedArrival'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['estimatedArrival'] as int)
          : null,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
      duration: json['duration'] as int?,
    );
  }

  TripData copyWith({
    String? tripId,
    TripStatus? status,
    String? driverId,
    String? driverName,
    String? passengerId,
    String? passengerName,
    LocationData? pickupLocation,
    LocationData? dropoffLocation,
    LocationData? currentLocation,
    DateTime? estimatedArrival,
    double? distance,
    int? duration,
  }) {
    return TripData(
      tripId: tripId ?? this.tripId,
      status: status ?? this.status,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      passengerId: passengerId ?? this.passengerId,
      passengerName: passengerName ?? this.passengerName,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      currentLocation: currentLocation ?? this.currentLocation,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
    );
  }
}
