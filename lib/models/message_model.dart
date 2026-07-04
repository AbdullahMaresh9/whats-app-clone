/// Model representing a single chat message.
class MessageModel {
  final String text;
  final String time;
  final bool isSentByMe;
  final bool isRead;

  MessageModel({
    required this.text,
    required this.time,
    required this.isSentByMe,
    this.isRead = false,
  });
}
