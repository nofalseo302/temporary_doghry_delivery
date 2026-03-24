class ChatMessage {
  final String id;
  final String message;
  final String messageType;
  final String timestamp;
  final bool isMe;
  final Map<String, dynamic>? location;
  final bool canSend;
  final bool isPending;

  ChatMessage({
    required this.id,
    required this.message,
    required this.messageType,
    required this.timestamp,
    required this.isMe,
    this.location,
    required this.canSend,
    this.isPending = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      message: json['message'] ?? '',
      messageType: json['messageType'] ?? '',
      timestamp: json['timestamp'] ?? '',
      isMe: json['isMe'] ?? false,
      location: json['location'] != null && json['location'] is Map
          ? Map<String, dynamic>.from(json['location'])
          : {},
      canSend: json['canSend'] ?? false,
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'messageType': messageType,
      'timestamp': timestamp,
      'isMe': isMe,
      'location': location ?? {},
      'canSend': canSend,
      'isPending': isPending,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? message,
    String? messageType,
    String? timestamp,
    bool? isMe,
    Map<String, dynamic>? location,
    bool? canSend,
    bool? isPending,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      message: message ?? this.message,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
      isMe: isMe ?? this.isMe,
      location: location ?? this.location,
      canSend: canSend ?? this.canSend,
      isPending: isPending ?? this.isPending,
    );
  }
}
