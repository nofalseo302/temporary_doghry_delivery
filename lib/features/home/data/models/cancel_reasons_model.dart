class CancelReason {
  final String id;
  final String reason;

  CancelReason({
    required this.id,
    required this.reason,
  });

  factory CancelReason.fromJson(Map<String, dynamic> json) {
    return CancelReason(
      id: json['id'] as String,
      reason: json['reason'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reason': reason,
    };
  }
}

class CancelReasonsModel {
  final List<CancelReason> data;

  CancelReasonsModel({
    required this.data,
  });

  factory CancelReasonsModel.fromJson(Map<String, dynamic> json) {
    return CancelReasonsModel(
      data: (json['data'] as List)
          .map((item) => CancelReason.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}
