import 'trip_assigned_model.dart';

/// Enum for trip route update types
enum TripRouteUpdateType {
  changeDestination,
  addStop,
}

/// Model for trip route update event
///
/// Received when client changes destination or adds a stop
class TripRouteUpdatedModel {
  final String tripId;
  final TripRouteUpdateType type;
  final LocationModel location;
  final DateTime updatedAt;

  TripRouteUpdatedModel({
    required this.tripId,
    required this.type,
    required this.location,
    required this.updatedAt,
  });

  factory TripRouteUpdatedModel.fromJson(Map<String, dynamic> json) {
    return TripRouteUpdatedModel(
      tripId: json['tripId'] ?? '',
      type: _parseType(json['type']),
      location: LocationModel.fromJson(json['location'] ?? {}),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  static TripRouteUpdateType _parseType(String? type) {
    switch (type) {
      case 'changeDestination':
        return TripRouteUpdateType.changeDestination;
      case 'addStop':
        return TripRouteUpdateType.addStop;
      default:
        return TripRouteUpdateType.changeDestination;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'type': type == TripRouteUpdateType.changeDestination
          ? 'changeDestination'
          : 'addStop',
      'location': location.toJson(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Check if this is a destination change
  bool get isDestinationChange => type == TripRouteUpdateType.changeDestination;

  /// Check if this is an add stop update
  bool get isAddStop => type == TripRouteUpdateType.addStop;
}
