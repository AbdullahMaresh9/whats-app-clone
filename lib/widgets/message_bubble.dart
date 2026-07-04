import 'package:flutter/material.dart';
import 'package:whats_app_clone/models/message_model.dart';

/// A WhatsApp-style chat message bubble with tail, time, and read receipts.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});
  final MessageModel message;

  @override
  Widget build(BuildContext context) {
    final isSent = message.isSentByMe;

    return Align(
      alignment: isSent ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Container(
          margin: EdgeInsets.only(
            left: isSent ? 8 : 60,
            right: isSent ? 60 : 8,
            top: 2,
            bottom: 2,
          ),
          child: CustomPaint(
            painter: _BubblePainter(isSentByMe: isSent),
            child: Container(
              padding: EdgeInsets.only(
                left: isSent ? 16 : 10,
                right: isSent ? 10 : 16,
                top: 8,
                bottom: 8,
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 4,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Time
                        Text(
                          message.time,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 11,
                          ),
                        ),
                        // Read receipts (only for sent messages)
                        if (isSent) ...[
                          const SizedBox(width: 3),
                          Icon(
                            Icons.done_all,
                            size: 16,
                            color: message.isRead
                                ? const Color(0xFF53BDEB)
                                : Colors.grey[400],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Message text
                  Text(
                    message.text,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the chat bubble shape with a small tail.
class _BubblePainter extends CustomPainter {
  final bool isSentByMe;

  _BubblePainter({required this.isSentByMe});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isSentByMe
          ? const Color(0xFF005C4B) // WhatsApp green for sent
          : const Color(0xFF1F2C34) // Dark grey for received
      ..style = PaintingStyle.fill;

    const radius = 10.0;
    const tailWidth = 8.0;
    const tailHeight = 12.0;

    final path = Path();

    if (isSentByMe) {
      // Tail on the left side
      path.moveTo(tailWidth, radius);
      path.quadraticBezierTo(tailWidth, 0, tailWidth + radius, 0);
      path.lineTo(size.width - radius, 0);
      path.quadraticBezierTo(size.width, 0, size.width, radius);
      path.lineTo(size.width, size.height - radius);
      path.quadraticBezierTo(
          size.width, size.height, size.width - radius, size.height);
      path.lineTo(tailWidth + radius, size.height);
      path.quadraticBezierTo(tailWidth, size.height, tailWidth, size.height - radius);
      path.lineTo(tailWidth, tailHeight);
      // Tail
      path.lineTo(0, 0);
      path.lineTo(tailWidth, radius);
    } else {
      // Tail on the right side
      path.moveTo(radius, 0);
      path.lineTo(size.width - tailWidth - radius, 0);
      path.quadraticBezierTo(
          size.width - tailWidth, 0, size.width - tailWidth, radius);
      path.lineTo(size.width - tailWidth, tailHeight);
      // Tail
      path.lineTo(size.width, 0);
      path.lineTo(size.width - tailWidth, radius);
      path.lineTo(size.width - tailWidth, size.height - radius);
      path.quadraticBezierTo(size.width - tailWidth, size.height,
          size.width - tailWidth - radius, size.height);
      path.lineTo(radius, size.height);
      path.quadraticBezierTo(0, size.height, 0, size.height - radius);
      path.lineTo(0, radius);
      path.quadraticBezierTo(0, 0, radius, 0);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
