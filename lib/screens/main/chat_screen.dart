import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Data model for a chat message
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isThinking; // To identify the thinking indicator

  ChatMessage({required this.text, required this.isUser, this.isThinking = false});
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // --- STATE VARIABLES ---
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  // Speech-to-text removed for compatibility
  final FlutterTts _flutterTts = FlutterTts();
  
  // _isListening removed - speech-to-text disabled
  bool _isTtsEnabled = false; 
  final List<ChatMessage> _messages = [];

  final String _apiUrl = "https://noventrix.onrender.com/chat";

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
    _addMessage("Hello! I'm Lynx, your personal AI friend. How can I help you today?", false);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    // Speech-to-text removed
    _flutterTts.stop();
    super.dispose();
  }

  void _initSpeech() async {
    // Speech-to-text removed for compatibility
  }
  
  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      _addMessage(text, true);
      _sendToApi(text);
      _textController.clear();
    }
  }

  // Speech-to-text methods removed for compatibility

  Future<void> _sendToApi(String prompt) async {
    _addMessage("...", false, isThinking: true);

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': prompt}),
      );

      setState(() {
        _messages.removeWhere((msg) => msg.isThinking);
      });

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final reply = responseBody['reply'] ?? responseBody['message'] ?? "I received your message but couldn't generate a proper response.";
        _addMessage(reply, false);
        _speak(reply);
      } else {
        _addMessage("Sorry, I'm having trouble connecting right now. Status: ${response.statusCode}", false);
      }
    } catch (e) {
      setState(() {
         _messages.removeWhere((msg) => msg.isThinking);
      });
      _addMessage("Sorry, I can't reach my brain at the moment. Please check the server.", false);
    }
  }
  
  Future<void> _speak(String text) async {
    if (text.isNotEmpty && _isTtsEnabled) {
      await _flutterTts.speak(text);
    }
  }
  
  void _addMessage(String text, bool isUser, {bool isThinking = false}) {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: isUser, isThinking: isThinking));
    });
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Lynx AI Friend", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isTtsEnabled ? Icons.volume_up : Icons.volume_off, color: Colors.white),
            tooltip: "Toggle AI Voice",
            onPressed: () {
              setState(() {
                _isTtsEnabled = !_isTtsEnabled;
                if (!_isTtsEnabled) {
                  _flutterTts.stop();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return message.isThinking 
                  ? const TypingIndicator() 
                  : _buildChatBubble(message);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }
  
  // --- UI ENHANCEMENT: Refined chat bubble with custom radius ---
  Widget _buildChatBubble(ChatMessage message) {
    final isUser = message.isUser;
    final borderRadius = isUser
        ? const BorderRadius.only(
            topLeft: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          )
        : const BorderRadius.only(
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isUser ? Colors.orange : Colors.grey[900],
          borderRadius: borderRadius,
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isUser ? Colors.black : Colors.white,
            fontSize: 16,
            fontWeight: isUser ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
  
  // --- UI ENHANCEMENT & RESPONSIVE FIX: Refined input area ---
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.grey[900]!)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                style: const TextStyle(color: Colors.white),
                 decoration: InputDecoration(
                   hintText: "Type your message...",
                   fillColor: Colors.grey[900],
                 ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
             // Microphone button (speech-to-text disabled)
             GestureDetector(
               onTap: () {
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('Speech-to-text feature is currently disabled.')),
                 );
               },
               child: CircleAvatar(
                 radius: 24,
                 backgroundColor: Colors.grey[600],
                 child: const Icon(Icons.mic_off, color: Colors.white),
               ),
             ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.orange,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.black),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- UI ENHANCEMENT: New animated typing indicator widget ---
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  _TypingIndicatorState createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return FadeTransition(
              opacity: Tween(begin: 0.3, end: 1.0).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: Interval(index * 0.2, 1.0, curve: Curves.easeInOut),
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.0),
                child: CircleAvatar(radius: 4, backgroundColor: Colors.white),
              ),
            );
          }),
        ),
      ),
    );
  }
}

