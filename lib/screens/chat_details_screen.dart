import 'package:flutter/material.dart';
import 'package:whats_app_clone/models/message_model.dart';
import 'package:whats_app_clone/widgets/message_bubble.dart';
import 'package:whats_app_clone/widgets/whatsapp_doodle_background.dart';

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({
    super.key,
    required this.name,
    required this.imagePath,
  });
  final String name;
  final String imagePath;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  /// Sample messages to display in the chat.
  final List<MessageModel> _messages = [
    MessageModel(
      text: 'الوو',
      time: '10:30 م',
      isSentByMe: true,
      isRead: true,
    ),
    MessageModel(
      text: 'اهلا',
      time: '10:32 م',
      isSentByMe: false,
      isRead: false,
    ),
    MessageModel(
      text: 'يارمرحبا كيف الحال',
      time: '10:32 م',
      isSentByMe: false,
      isRead: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      final typing = _messageController.text.trim().isNotEmpty;
      if (typing != _isTyping) {
        setState(() => _isTyping = typing);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(MessageModel(
        text: text,
        time: _getCurrentTime(),
        isSentByMe: true,
        isRead: false,
      ));
      _messageController.clear();
      _isTyping = false;
    });
    // Scroll to bottom after sending
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
    final period = now.hour >= 12 ? 'م' : 'ص';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B141A),
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            // Chat messages area
            Expanded(
              child: Stack(
                children: [
                  // Doodle background
                  const WhatsAppDoodleBackground(),
                  // Messages list
                  ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      // Date header
                      _buildDateHeader('2 سبتمبر 2023'),
                      // Encryption notice
                      _buildEncryptionNotice(),
                      // "Today" label
                      _buildDateHeader('اليوم'),
                      // Messages
                      ..._buildMessagesList(),
                    ],
                  ),
                ],
              ),
            ),
            // Bottom input bar
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF1F2C34),
      elevation: 1,
      titleSpacing: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 24),
      ),
      title: Row(
        children: [
          // Contact name
          Expanded(
            child: Text(
              widget.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          // Contact avatar
          CircleAvatar(
            radius: 20,
            foregroundImage: AssetImage(widget.imagePath),
            backgroundColor: Colors.grey[700],
            child: const Icon(Icons.person, color: Colors.white, size: 22),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.videocam, color: Colors.white, size: 24),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.call, color: Colors.white, size: 22),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.more_vert, color: Colors.white, size: 22),
        ),
      ],
    );
  }

  /// Builds the date/time header pill.
  Widget _buildDateHeader(String text) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1B2B35),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFF8696A0),
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }

  /// Builds the encryption notice banner.
  Widget _buildEncryptionNotice() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2E38),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'الرسائل والمكالمات مشفرة تماماً بين الطرفين. ولا يمكن إلا للأشخاص المشاركين في هذه الدردشة قراءتها أو الاستماع إليها أو مشاركتها. معرفة المزيد',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Color(0xFF8696A0),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(width: 6),
            Icon(
              Icons.lock,
              size: 14,
              color: Color(0xFF8696A0),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the list of message bubbles with optional "unread" divider.
  List<Widget> _buildMessagesList() {
    final widgets = <Widget>[];

    for (int i = 0; i < _messages.length; i++) {
      // Insert "unread messages" divider before first received message after sent messages
      if (i > 0 && _messages[i - 1].isSentByMe && !_messages[i].isSentByMe) {
        widgets.add(_buildUnreadDivider(
            '${_messages.where((m) => !m.isSentByMe).length} unread messages'));
      }
      widgets.add(MessageBubble(message: _messages[i]));
    }

    return widgets;
  }

  /// Builds the "X unread messages" divider.
  Widget _buildUnreadDivider(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0xFF2A3942))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2B35),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF53BDEB),
                fontSize: 12,
              ),
            ),
          ),
          const Expanded(child: Divider(color: Color(0xFF2A3942))),
        ],
      ),
    );
  }

  /// Builds the bottom message input bar.
  Widget _buildInputBar() {
    return Container(
      color: const Color(0xFF0B141A),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: SafeArea(
        child: Row(
          children: [
            // Microphone / Send button
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF00A884),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _isTyping ? _sendMessage : null,
                icon: Icon(
                  _isTyping ? Icons.send : Icons.mic,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Text input field
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2C34),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    // Camera icon
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.camera_alt,
                        color: Color(0xFF8696A0),
                        size: 22,
                      ),
                    ),
                    // Attachment icon
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.attach_file,
                        color: Color(0xFF8696A0),
                        size: 22,
                      ),
                    ),
                    // Text field
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'مراسلة',
                          hintTextDirection: TextDirection.rtl,
                          hintStyle: TextStyle(
                            color: Color(0xFF8696A0),
                            fontSize: 16,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    // Emoji icon
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: Color(0xFF8696A0),
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
