import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class _ChatMessage {
  final String role;
  final String content;

  const _ChatMessage({
    required this.role,
    required this.content,
  });
}

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  static const String _chatApiUrl =
      "https://teamethicalcyberforce.com/hacker_api/api/ai_chat.php";

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final _messages = [
    const _ChatMessage(
      role: "assistant",
      content:
      "আসসালামু আলাইকুম! Ethical Cyber Force সাপোর্ট টিম থেকে বলছি। আপনার অ্যাকাউন্ট স্ট্যাটাস, পেমেন্ট ভেরিফিকেশন বা ৫০% অফার প্যাকেজ সম্পর্কে কীভাবে সাহায্য করতে পারি?",
    ),
  ];

  final _quickPrompts = [
    "আমার অ্যাকাউন্ট ও পেমেন্ট স্ট্যাটাস কী?",
    "৫০% অফার প্যাকেজগুলোর দাম কত?",
    "কিভাবে পেমেন্ট করে অ্যাক্টিভ করবো?",
  ];

  bool _isTyping = false;
  int _userId = 0;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dynamic rawId =
          prefs.get('user_id') ?? prefs.get('id') ?? prefs.get('uid');
      if (rawId != null) {
        final parsed = int.tryParse(rawId.toString());
        if (parsed != null && parsed > 0 && mounted) {
          setState(() => _userId = parsed);
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    if (_isTyping) return;

    final String text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    if (presetText == null) {
      _messageController.clear();
    }

    if (_userId == 0) {
      await _loadCurrentUserId();
    }

    final historyPayload = _messages
        .skip(1)
        .map((m) => {
      "role": m.role,
      "content": m.content,
    })
        .toList();

    setState(() {
      _messages.add(_ChatMessage(role: "user", content: text));
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      final response = await http
          .post(
        Uri.parse(_chatApiUrl),
        headers: {"Content-Type": "text/plain; charset=UTF-8"},
        body: jsonEncode({
          "user_id": _userId,
          "message": text,
          "history": historyPayload,
        }),
      )
          .timeout(const Duration(seconds: 35));

      if (!mounted) return;

      final data = jsonDecode(response.body);

      if (data is Map && data["success"] == true && data["reply"] != null) {
        setState(() {
          _messages.add(
            _ChatMessage(
              role: "assistant",
              content: data["reply"].toString().trim(),
            ),
          );
          _isTyping = false;
        });
      } else {
        final errMsg = (data is Map && data["message"] != null)
            ? data["message"].toString()
            : "সাপোর্ট সার্ভার থেকে উত্তর পাওয়া যায়নি। আবার চেষ্টা করুন।";
        setState(() {
          _messages.add(
            _ChatMessage(role: "assistant", content: "⚠️ $errMsg"),
          );
          _isTyping = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          const _ChatMessage(
            role: "assistant",
            content:
            "⚠️ সার্ভারের সাথে সংযোগ বিচ্ছিন্ন হয়েছে। ইন্টারনেট চেক করে আবার চেষ্টা করুন।",
          ),
        );
        _isTyping = false;
      });
    }

    _scrollToBottom();
  }

  void _clearChat() {
    setState(() {
      _messages.removeRange(1, _messages.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color onlineGreen = Color(0xFF22C55E);

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kPrimaryColor.withOpacity(0.18),
                border: Border.all(color: kPrimaryColor.withOpacity(0.5)),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: kPrimaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Customer Support",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.circle, color: onlineGreen, size: 8),
                    SizedBox(width: 5),
                    Text(
                      "Online • Live Support Executive",
                      style: TextStyle(
                        color: onlineGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_messages.length > 1)
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.white70,
              ),
              tooltip: "Clear Chat",
              onPressed: _clearChat,
            ),
        ],
      ),
      body: Column(
        children: [
          // --- চ্যাট মেসেজ লিস্ট ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return _buildTypingIndicator();
                }
                final msg = _messages[index];
                final bool isUser = msg.role == "user";
                return _buildMessageBubble(
                  content: msg.content,
                  isUser: isUser,
                );
              },
            ),
          ),

          // --- কুইক সাজেশন চিপস ---
          if (_messages.length == 1 && !_isTyping)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickPrompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  return ActionChip(
                    backgroundColor: kCardColor,
                    side: BorderSide(color: kPrimaryColor.withOpacity(0.35)),
                    label: Text(
                      _quickPrompts[idx],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    onPressed: () => _sendMessage(_quickPrompts[idx]),
                  );
                },
              ),
            ),

          const SizedBox(height: 8),

          // --- মেসেজ ইনপুট বার ---
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: kCardColor,
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.07)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: "এখানে আপনার প্রশ্ন লিখুন...",
                        hintStyle: const TextStyle(
                          color: Colors.white38,
                          fontSize: 13.5,
                        ),
                        filled: true,
                        fillColor: kBackgroundColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isTyping ? null : () => _sendMessage(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        disabledBackgroundColor:
                        kPrimaryColor.withOpacity(0.45),
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        elevation: 2,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required String content,
    required bool isUser,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kPrimaryColor.withOpacity(0.18),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: kPrimaryColor,
                size: 17,
              ),
            ),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: content));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Message copied."),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isUser ? kPrimaryColor : kCardColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                  border: isUser
                      ? null
                      : Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: SelectableText(
                  content,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kPrimaryColor.withOpacity(0.18),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: kPrimaryColor,
              size: 17,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: kCardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kPrimaryColor,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  "Typing...",
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}