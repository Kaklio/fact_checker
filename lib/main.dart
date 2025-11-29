// flutter_chat_starter.dart
// A minimal, dark-mode chat UI starter for Flutter (web & mobile).
// Save this as `lib/main.dart` in a new Flutter project and run with:
//   flutter run -d chrome   (for web)
//   flutter run              (for mobile/emulator)
//
// NOTE: this updated version renders bot responses as Markdown.
// Add this to your pubspec.yaml dependencies:
//   flutter_markdown: any

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';
// import 'package:markdown/markdown.dart' as md;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FactChecker Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0D), // nearly black
        primaryColor: const Color(0xFF1F2937),
        // define input decoration and icon themes so controls look consistent
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF1F1F1F),
          hintStyle: TextStyle(color: Colors.white54),
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            borderSide: BorderSide.none,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white70),
        textTheme: ThemeData.dark().textTheme.apply(bodyColor: Colors.white),
      ),
      home: const ChatPage(),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class Message {
  final String text;
  final DateTime time;
  final bool isMe;
  final bool isMarkdown; // whether this message should be rendered as Markdown
  Message({required this.text, required this.time, this.isMe = false, this.isMarkdown = false});
}

class _ChatPageState extends State<ChatPage> {
  final List<Message> _messages = [
    Message(text: 'Welcome to FactChecker — ask me anything!', time: DateTime.now().subtract(const Duration(minutes: 2)), isMe: false),
    Message(text: 'Hey — ready to test claims and sources!', time: DateTime.now().subtract(const Duration(minutes: 1)), isMe: true),
  ];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

// Static markdown response for testing — replace this with your LLM's markdown output
//   final String _staticMarkdownResponse = '''
// # Fact Check Summary
// **Claim:** "Drinking coffee causes rapid aging."
// **Sources:**
// 1. [Study A](https://example.com/study-a)
// 2. [Meta-analysis B](https://example.com/meta-b)
// #### 5.4.1 Dutch Auction  
// * **Dutch auction** allocates shares based solely on price aggressiveness, with all successful bidders paying the same price【21】【22】.  
// * **OpenIPO** (Vickrey‑designed) is a notable version.  
// * Used by several U.S. firms (e.g., **Google** 2004, **Morningstar**, **Interactive Brokers**, **Overstock.com**, **Boston Beer**)【23】【24】.  
// * Limited adoption in the U.S. due to resistance from traditional investment banks; more common internationally.  
// ### 5.5 Quiet Periods  
// | Phase | Description |
// |-------|-------------|
// | **Pre‑registration** | After filing the S‑1 but before SEC declares it effective; issuers and insiders restricted from promoting the IPO. |
// | **Post‑pricing** | 10‑day window after the first day of trading; underwriters and insiders prohibited from issuing earnings forecasts or research reports【29】. |
// ### 5.6 Delivery of Shares  
// * Not all IPOs qualify for **DTC** (Depository Trust & Clearing) settlement; some require **physical certificates** or **delivery‑versus‑payment (DVP)** arrangements.  
// ### 5.7 Stag Profit (Flipping)  
// * **Stag profit** (UK term) – Gains earned by investors who buy in the IPO and sell immediately after listing; known as **flipping** in the U.S.  
// ---
// ## 6. Largest IPOs (by nominal proceeds)  
// | Company | Year | Nominal (USD bn) | Inflation‑adjusted (USD bn) |
// |--------|------|------------------|-----------------------------|
// | **Saudi Aramco** | 2019 | 29.4【30】 | 36.16 |
// | **Alibaba Group** | 2014 | 25【31】 | 33.21 |
// | **SoftBank Group** | 2018 | 23.5【32】 | 29.43 |
// | **Agricultural Bank of China** | 2010 | 22.1【33】 | 31.87 |
// | **Industrial & Commercial Bank of China** | 2006 | 21.9【34】 | 34.16 |
// | **AIA Group** | 2010 | 20.5【35】 | 29.56 |
// | **Visa Inc.** | 2008 | 19.7【36】 | 28.77 |
// | **General Motors** | 2010 | 18.15【37】 | 26.17 |
// | **NTT Docomo** | 1998 | 18.05【36】 | 34.82 |
// | **Enel** | 1999 | 16.59【36】 | 31.31 |
// | **Facebook (Meta Platforms)** | 2012 | 16.01【38】 | 21.93 |
// *Citation numbers refer to the reference list below.*
// ---
// > Note: This is a static example of markdown rendering. Replace with your LLM response string.
// ''';

 void _sendMessage() async {
  final text = _controller.text.trim();
  if (text.isEmpty) return;

  // Add user message
  setState(() {
    _messages.add(Message(
      text: text,
      time: DateTime.now(),
      isMe: true,
    ));
  });

  _controller.clear();

  // ---- Fetch markdown from your API ----
  try {
    final response = await http.post(
      Uri.parse('https://backend-vercel-coral-seven.vercel.app/api/getSite'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'url': text}),
    );

    final markdownReply = response.toString(); // MUST be plain text/markdown

    // Add bot reply
    setState(() {
      _messages.add(Message(
        text: markdownReply,
        time: DateTime.now(),
        isMe: false,
        isMarkdown: true,
      ));
    });

  } catch (e) {
    // Fallback error message
    setState(() {
      _messages.add(Message(
        text: "**Error:** Could not reach server.\n\n`$e`",
        time: DateTime.now(),
        isMe: false,
        isMarkdown: true,
      ));
    });
  }
}


  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Row(
          children: const [
            CircleAvatar(radius: 18, backgroundColor: Color(0xFF222222), child: Icon(Icons.check, size: 20, color: Colors.white)),
            SizedBox(width: 12),
            Text('FactChecker', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: MessageBubble(message: msg),
                    );
                  },
                ),
              ),
            ),

            // input row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.transparent,
              child: Row(
                children: [
                  // Basic buttons: attach and mic
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.attach_file),
                    tooltip: 'Attach',
                  ),

                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                        isDense: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Send button
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send),
                      tooltip: 'Send',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final alignment = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = isMe ? const Color(0xFF0B84FF) : const Color(0xFF1F2937);
    final radius = Radius.circular(16);

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: alignment,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: min(MediaQuery.of(context).size.width * 0.95, 700),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                margin: isMe ? const EdgeInsets.only(left: 20) : const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: radius,
                    topRight: radius,
                    bottomLeft: isMe ? radius : const Radius.circular(4),
                    bottomRight: isMe ? const Radius.circular(4) : radius,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Render either plain text or markdown depending on message.isMarkdown
                    if (message.isMarkdown) ...[
                      MarkdownBody(
                        data: message.text,
                        selectable: true,
                        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context).copyWith(
                          textTheme: Theme.of(context).textTheme.apply(bodyColor: Colors.white),
                        ))
                        .copyWith(
                          h1: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                          p: const TextStyle(fontSize: 14, color: Colors.white),
                          em: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white70),
                          strong: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                          a: const TextStyle(decoration: TextDecoration.underline),
                          blockquote: TextStyle(color: const Color.fromARGB(255, 0, 0, 0).withAlpha(200), fontWeight: FontWeight.bold),
                          blockquoteDecoration: BoxDecoration( color: const Color.fromARGB(255, 153, 169, 243), borderRadius: BorderRadius.circular(4)),
                          blockquotePadding: EdgeInsets.all(6),
                        ),
                        onTapLink: (text, href, title) {
                          // For now, just print links. Replace with url_launcher if you want to open links.
                          if (href != null) debugPrint('Tapped link: $href');
                        },
                      ),
                    ] else ...[
                      SelectableText(
                        message.text,              
                        style: const TextStyle(fontSize: 15, color: Color.fromARGB(255, 255, 255, 255)),

                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(message.time),
                          style: TextStyle(fontSize: 11, color: Colors.white.withAlpha(170)),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// --- End of file ---
