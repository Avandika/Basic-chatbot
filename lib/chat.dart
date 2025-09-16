import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  TextEditingController messagecontroller = TextEditingController();
  List<Map<String, String>> messagelist = [];

  Future<void> sendMessage(String userMessage) async {
    setState(() {
      messagelist.add({'role': 'user', 'text': userMessage});
    });

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=AIzaSyBEODnHqGxd_Qs5TkDT4DK9TAk1N595mP8',
    );

    final headers = {'Content-Type': 'application/json'};

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': userMessage},
          ],
        },
      ],
    });

    try {
      final response = await http.post(uri, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final botReply = data['candidates'][0]['content']['parts'][0]['text'];

        setState(() {
          messagelist.add({'role': 'bot', 'text': botReply});
        });
      } else {
        setState(() {
          messagelist.add({
            'role': 'bot',
            'text': 'Something went wrong. Please try again later.',
          });
        });
      }
    } catch (e) {
      setState(() {
        messagelist.add({'role': 'bot', 'text': 'Error: $e'});
      });
    } finally {
      setState(() {
        messagecontroller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Chat Assistant"),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(8),
              itemCount: messagelist.length,
              itemBuilder: (context, index) =>
                  _buildMessage(messagelist.reversed.toList()[index]),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: messagecontroller,
                  decoration: const InputDecoration(
                    hintText: "Type your message...",
                  ),
                ),
              ),
              IconButton(
                onPressed: messagecontroller.text.trim().isNotEmpty
                    ? () => sendMessage(messagecontroller.text.trim())
                    : null,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(Map<String, String> message) {
    bool isUser = message['role'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(8),
        color: Colors.transparent, // no design
        child: Text(
          message['text'] ?? '',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
