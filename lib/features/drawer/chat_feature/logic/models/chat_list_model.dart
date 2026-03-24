class ChatList {
  final String chatRoomId;
  final String tripId;
  final String participantId;
  final String participantName;
  final String participantAvatar;
  final String lastMessage;
  final String lastMessageAt;
  final bool isRead;
  final String tripStatus;

  ChatList({
    required this.chatRoomId,
    required this.tripId,
    required this.participantId,
    required this.participantName,
    required this.participantAvatar,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.isRead,
    required this.tripStatus,
  });

  factory ChatList.fromJson(Map<String, dynamic> json) {
    return ChatList(
      chatRoomId: json['chatRoomId'] ?? '',
      tripId: json['tripId'] ?? '',
      participantId: json['participantId'] ?? '',
      participantName: json['participantName'] ?? '',
      participantAvatar: json['participantAvatar'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      lastMessageAt: json['lastMessageAt'] ?? '',
      isRead: json['isRead'] ?? false,
      tripStatus: json['tripStatus'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chatRoomId': chatRoomId,
      'tripId': tripId,
      'participantId': participantId,
      'participantName': participantName,
      'participantAvatar': participantAvatar,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt,
      'isRead': isRead,
      'tripStatus': tripStatus,
    };
  }
}
