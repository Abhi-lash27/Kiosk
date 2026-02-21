import 'package:flutter/material.dart';
import 'package:drivepass_kiosk/theme/app_theme.dart';

class ChatbotWidget extends StatefulWidget {
  const ChatbotWidget({super.key});

  @override
  State<ChatbotWidget> createState() => _ChatbotWidgetState();
}

class _ChatbotWidgetState extends State<ChatbotWidget>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  final _messages = <_ChatMessage>[
    _ChatMessage(
      text: "Hi! I'm your DrivePass assistant. How can I help you today?",
      isBot: true,
    ),
  ];
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) _animCtrl.forward();
    else _animCtrl.reverse();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(text: text, isBot: false));
    });
    _textController.clear();
    _scrollToBottom();

    // Simulate bot response
    Future.delayed(const Duration(milliseconds: 700), () {
      setState(() {
        _messages.add(_ChatMessage(text: _getResponse(text), isBot: true));
      });
      _scrollToBottom();
    });
  }

  String _getResponse(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('light') || lower.contains('car')) {
      return 'A Light Vehicle license (Category B) covers standard cars and SUVs up to 3,500kg.';
    }
    if (lower.contains('heavy') || lower.contains('truck')) {
      return 'Heavy Vehicle license requires a valid Light Vehicle license held for at least 2 years.';
    }
    if (lower.contains('id') || lower.contains('document')) {
      return 'Accepted documents: National ID Card, Passport, or existing driving license.';
    }
    if (lower.contains('face') || lower.contains('photo')) {
      return 'Ensure you are in a well-lit area, remove glasses, and look directly at the camera.';
    }
    if (lower.contains('ocr') || lower.contains('scan')) {
      return 'After ID scan, the system auto-extracts your name, DOB, and ID number. You can edit if needed.';
    }
    return 'I can help with license types, document requirements, or capture instructions. What would you like to know?';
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
    return Positioned(
      right: 24, bottom: 90,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Panel
          ScaleTransition(
            scale: _scaleAnim,
            alignment: Alignment.bottomRight,
            child: _isOpen ? _buildPanel() : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          // FAB
          GestureDetector(
            onTap: _toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54, height: 54,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentGlow.withOpacity(0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Icon(
                _isOpen ? Icons.close : Icons.chat_bubble_outline,
                color: Colors.black, size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel() {
    return Container(
      width: 300, height: 340,
      decoration: BoxDecoration(
        color: const Color(0xFA080D1A),
        border: Border.all(color: AppTheme.borderMid),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentGlow.withOpacity(0.2), blurRadius: 40),
          const BoxShadow(color: Colors.black54, blurRadius: 20),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x3300D4FF), Color(0x0500D4FF)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
            ),
            child: Row(
              children: [
                Container(
                  width: 6, height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accentSuccess,
                    boxShadow: [BoxShadow(color: AppTheme.accentSuccess, blurRadius: 6)],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'DRIVEPASS ASSISTANT',
                  style: TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 12, letterSpacing: 2,
                    color: AppTheme.accentPrime, fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) => _buildBubble(_messages[i]),
            ),
          ),
          // Input
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: const TextStyle(color: AppTheme.textBright, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Ask a question...',
                      hintStyle: const TextStyle(color: AppTheme.textDim, fontSize: 13),
                      filled: true,
                      fillColor: AppTheme.bgCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppTheme.borderSubtle),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppTheme.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppTheme.accentPrime, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: AppTheme.accentPrime,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.send, size: 16, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(_ChatMessage msg) {
    return Align(
      alignment: msg.isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: const BoxConstraints(maxWidth: 230),
        decoration: BoxDecoration(
          color: msg.isBot
              ? AppTheme.accentGlow.withOpacity(0.12)
              : AppTheme.accentPrime.withOpacity(0.15),
          border: Border.all(color: AppTheme.borderSubtle),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          msg.text,
          style: const TextStyle(
            fontSize: 13, color: AppTheme.textBright, height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isBot;
  _ChatMessage({required this.text, required this.isBot});
}
