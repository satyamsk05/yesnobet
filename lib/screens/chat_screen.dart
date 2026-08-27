import 'dart:async';
import 'package:flutter/material.dart';

class Message {
  final String id;
  final String sender; // 'bot' | 'user'
  final String text;
  final String timestamp;

  Message({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = [
    Message(
      id: '1',
      sender: 'bot',
      text: 'Hello! How can I help you today?',
      timestamp: '20:25',
    ),
    Message(
      id: '2',
      sender: 'bot',
      text: 'Feel free to select a topic or type in your request.',
      timestamp: '20:25',
    ),
  ];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  final List<Map<String, String>> _quickReplies = [
    {
      'text': 'Join Binomo Legends 🌟',
      'reply': 'You can register for the Binomo Legends Tournament by checking the Events tab in the app drawer. Good luck!'
    },
    {
      'text': 'Where to begin? 🤔',
      'reply': 'We recommend starting with our demo account. You get mock balance to practice trading techniques before switching to a real account.'
    },
    {
      'text': 'Help with my payment',
      'reply': 'For payment queries, please specify whether you are facing issues with Depositing funds or Withdrawing funds.'
    },
    {
      'text': 'DRT',
      'reply': 'The Deposit Receipt Token (DRT) is generated once a transaction succeeds. Please provide your transaction details if it failed.'
    },
    {
      'text': '✨ Submit a suggestion',
      'reply': 'Thank you for your feedback! Please write your suggestion here and our development team will review it.'
    },
    {
      'text': 'Get a promocode 💰',
      'reply': 'Use promo code WELCOME50 on your first deposit to get a 50% match bonus on any amount over ₹500!'
    },
  ];

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final now = DateTime.now();
    final timestamp = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final userMsg = Message(
      id: UniqueKey().toString(),
      sender: 'user',
      text: text,
      timestamp: timestamp,
    );

    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });
    _inputController.clear();
    _scrollToBottom();

    // Trigger mock bot response with typing delay
    Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;

      final matched = _quickReplies.firstWhere(
        (q) => q['text'] == text,
        orElse: () => {'reply': 'Thank you for your message: "$text". A support agent will connect with you shortly.'},
      );

      final botMsg = Message(
        id: UniqueKey().toString(),
        sender: 'bot',
        text: matched['reply']!,
        timestamp: '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      );

      setState(() {
        _isTyping = false;
        _messages.add(botMsg);
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final showTyping = _isTyping;
    final totalItems = _messages.length + (showTyping ? 1 : 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // slate-50 light background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFEFF6FF), // light blue
              child: Icon(Icons.support_agent, color: Color(0xFF2563EB), size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Started Aug 26 at 20:25',
                  style: TextStyle(color: Color(0xFF1E293B), fontSize: 13, fontWeight: FontWeight.bold),
                ),
                Text('Support Bot', style: TextStyle(color: const Color(0xFF64748B), fontSize: 10)),
              ],
            )
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: Column(
        children: [
          // Messages area
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: totalItems,
              itemBuilder: (ctx, idx) {
                if (idx == _messages.length) {
                  // Render typing indicator
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(0xFFE2E8F0),
                          child: Icon(Icons.support_agent, color: Color(0xFF475569), size: 12),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                              bottomLeft: Radius.circular(4),
                              bottomRight: Radius.circular(16),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Support Bot is typing',
                                style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontStyle: FontStyle.italic),
                              ),
                              SizedBox(width: 8),
                              SizedBox(
                                width: 10,
                                height: 10,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF64748B)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final msg = _messages[idx];
                final isBot = msg.sender == 'bot';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (isBot) ...[
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(0xFFE2E8F0),
                          child: Icon(Icons.support_agent, color: Color(0xFF475569), size: 12),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isBot ? Colors.white : const Color(0xFF2563EB),
                            border: isBot ? Border.all(color: const Color(0xFFE2E8F0)) : null,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isBot ? 4 : 16),
                              bottomRight: Radius.circular(isBot ? 16 : 4),
                            ),
                            boxShadow: isBot ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ] : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  color: isBot ? const Color(0xFF1E293B) : Colors.white,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  msg.timestamp,
                                  style: TextStyle(
                                    color: isBot ? const Color(0xFF64748B) : Colors.white70,
                                    fontSize: 8,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Quick replies
          SizedBox(
            height: 42,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickReplies.length,
              itemBuilder: (ctx, idx) {
                final qr = _quickReplies[idx];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    label: Text(
                      qr['text']!,
                      style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _sendMessage(qr['text']!),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Input area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                const Icon(Icons.attach_file, color: Color(0xFF64748B), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9), // slate-100
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: _inputController,
                      style: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        hintStyle: TextStyle(color: Color(0xFF64748B)),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        border: InputBorder.none,
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _sendMessage(_inputController.text),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.send, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
